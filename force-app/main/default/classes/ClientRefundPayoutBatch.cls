/**
 * @description: A stateful batch job that processes 'pending refund' clients on a given payout date.
 * It updates the clients to a 'Refunded' state and then calls the OrderRefundRollupService
 * in the finish method to update the aggregate totals on all affected parent Orders.
 */
global class ClientRefundPayoutBatch implements Database.Batchable<sObject>, Database.Stateful {

    global final Date payoutDateToProcess;
    global Set<Id> ordersToRecalculate = new Set<Id>(); // Stateful variable to collect all Order IDs

    global ClientRefundPayoutBatch(Date payoutDate) {
        this.payoutDateToProcess = payoutDate;
    }

    global Database.QueryLocator start(Database.BatchableContext bc) {
        System.debug('DEBUG: ClientRefundPayoutBatch: Start method for payout date: ' + payoutDateToProcess);
        String query = 'SELECT Id, Lead_Order__c FROM Client__c ' +
                       'WHERE Refund_Deduction_Effective_Date__c = :payoutDateToProcess ' +
                       'AND Refund_Applied_to_Payout__c = FALSE ' +
                       'AND Vendor_Lead_Status__c = \'pending refund\'';
        return Database.getQueryLocator(query);
    }

    global void execute(Database.BatchableContext bc, List<Client__c> scope) {
        System.debug('DEBUG: ClientRefundPayoutBatch: Execute method processing ' + scope.size() + ' clients.');
        List<Client__c> clientsToUpdate = new List<Client__c>();

        for (Client__c client : scope) {
            client.Refund_Date__c = payoutDateToProcess;
            client.Vendor_Lead_Status__c = 'Refunded';
            client.Refund_Applied_to_Payout__c = true;
            clientsToUpdate.add(client);

            if (client.Lead_Order__c != null) {
                ordersToRecalculate.add(client.Lead_Order__c);
            }
        }

        if (!clientsToUpdate.isEmpty()) {
            update clientsToUpdate; // This update will fire the ClientTrigger, but the handler will ignore this specific state change.
            System.debug('DEBUG: ClientRefundPayoutBatch: Successfully updated ' + clientsToUpdate.size() + ' client records.');
        }
    }

    global void finish(Database.BatchableContext bc) {
        System.debug('DEBUG: ClientRefundPayoutBatch: Finish method executing.');
        
        // After all client records have been marked as 'Refunded',
        // call the service to perform the final rollup calculation on all affected orders.
        if (!ordersToRecalculate.isEmpty()) {
            System.debug('DEBUG: ClientRefundPayoutBatch: Triggering updateOrderRefundTotals for ' + ordersToRecalculate.size() + ' Orders.');
            OrderRefundRollupService.updateOrderRefundTotals(ordersToRecalculate);
        }

        // Optional: Add post-job logic like sending a confirmation email.
        AsyncApexJob job = [SELECT Id, Status, NumberOfErrors, JobItemsProcessed, TotalJobItems FROM AsyncApexJob WHERE Id = :bc.getJobId()];
        System.debug('DEBUG: ClientRefundPayoutBatch: Batch Job Finished. Status: ' + job.Status + ', Processed: ' + job.JobItemsProcessed + ', Errors: ' + job.NumberOfErrors);
    }
}