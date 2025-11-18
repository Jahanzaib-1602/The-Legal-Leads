/**
 * @description: Processes client records to identify approved refunds and update related fields.
 * It also initiates the recalculation of total refund amounts on the related Order.
 * This handler is now dependent on OrderRefundRollupService, but has no other dependencies.
 */
public with sharing class ClientRefundHandler {

    private static Boolean isProcessing = false;

    public static void processClientRefunds(Map<Id, Client__c> oldClients, Map<Id, Client__c> newClients) {
        if (isProcessing) {
            return;
        }
        isProcessing = true;

        List<Client__c> clientsToUpdate = new List<Client__c>();
        Set<Id> ordersToUpdateForReversals = new Set<Id>();

        for (Client__c newClient : newClients.values()) {
            Client__c oldClient = (oldClients != null ? oldClients.get(newClient.Id) : null);
            Boolean clientNeedsUpdate = false;
            Client__c clientToUpdate = new Client__c(Id = newClient.Id);

            // STAGE 1: NEW REFUND APPROVAL
            Boolean isApproved = newClient.Replacement_Status__c == 'Approved';
            Boolean payoutDateExists = newClient.Vendor_Payout_Date__c != null;
            Boolean isNotInFinalState = newClient.Vendor_Lead_Status__c != 'Pending Refund' && newClient.Vendor_Lead_Status__c != 'Refunded';

            if (isApproved && payoutDateExists && String.isNotBlank(newClient.Price_Per_lead__c) && isNotInFinalState) {
                Boolean isNewlyApproved = (oldClient == null || oldClient.Replacement_Status__c != 'Approved');
                Boolean isPayoutDateNewlyAdded = (oldClient != null && oldClient.Vendor_Payout_Date__c == null && payoutDateExists);

                if (isNewlyApproved || isPayoutDateNewlyAdded) {
                    System.debug('DEBUG: ClientRefundHandler: Client ' + newClient.Id + ' refund approval conditions met. Processing initial refund setup.');
                    
                    Decimal pricePerLead = Decimal.valueOf(newClient.Price_Per_lead__c.trim());
                    
                    // --- Date Calculation: Find Payout Friday of the period ---
                    /*
                    Date vendorPayoutDate = newClient.Vendor_Payout_Date__c;
                    DateTime dtPayoutDate = DateTime.newInstance(vendorPayoutDate, Time.newInstance(0, 0, 0, 0));
                    Integer isoDayOfWeek = Integer.valueOf(dtPayoutDate.format('u')); // 1=Mon, 4=Thu, 7=Sun
                    Integer targetDayThursday = 4;

                    Integer daysToSubtract = Math.mod(isoDayOfWeek - targetDayThursday + 7, 7);

                    Date periodStartThursday = vendorPayoutDate.addDays(-daysToSubtract);
                    Date refundDeductionEffectiveDate = periodStartThursday.addDays(8); // Payout Friday is 8 days after period start
					*/
                    
                    // Always set refund deduction date to next payout Friday from TODAY
                    Date today = System.today();
                    
					Integer targetDayThursday = 4;
                    Integer isoDay = Integer.valueOf(DateTime.newInstance(today.year(), today.month(), today.day()).format('u')); // ISO: Mon=1 ... Sun=7
                    Integer daysUntilThursday = Math.mod(isoDay - targetDayThursday + 7, 7); // 4 = Thursday
                    Date startThursday = today.addDays(-daysUntilThursday);
                    Date refundDeductionEffectiveDate = startThursday.addDays(8); // Next Friday after period start

                    
					
                    // Set values for the 'pending refund' state
                    clientToUpdate.Refund_Amount_Due__c = pricePerLead;
                    clientToUpdate.Vendor_Lead_Status__c = 'pending refund';
                    clientToUpdate.Refund_Deduction_Effective_Date__c = refundDeductionEffectiveDate;
                    clientToUpdate.Refund_Applied_to_Payout__c = false;
                    clientToUpdate.Refund_Date__c = null; // Cleared until batch runs
                    clientNeedsUpdate = true;
                }
            }
            // STAGE 2: REFUND REVERSAL
            else if (oldClient != null && oldClient.Replacement_Status__c == 'Approved' && newClient.Replacement_Status__c != 'Approved') {
                System.debug('DEBUG: ClientRefundHandler: Client ' + newClient.Id + ' status changed FROM Approved. Reversing refund.');
                clientToUpdate.Refund_Amount_Due__c = 0;
                clientToUpdate.Refund_Date__c = null;
                clientToUpdate.Refund_Deduction_Effective_Date__c = null;
                clientToUpdate.Refund_Applied_to_Payout__c = false;
                clientToUpdate.Vendor_Lead_Status__c = 'pending'; // Or another appropriate default status
                clientNeedsUpdate = true;

                // If a refund is reversed, its order's total must be recalculated.
                if (newClient.Lead_Order__c != null) {
                    ordersToUpdateForReversals.add(newClient.Lead_Order__c);
                }
            }
            
            if (clientNeedsUpdate) {
                clientsToUpdate.add(clientToUpdate);
            }
        }

        if (!clientsToUpdate.isEmpty()) {
            update clientsToUpdate;
            System.debug('DEBUG: ClientRefundHandler: Successfully updated ' + clientsToUpdate.size() + ' Client records.');
        }

        // Call the independent service to update order totals ONLY for reversals.
        // Rollups for new refunds are handled by the batch job after processing.
        if (!ordersToUpdateForReversals.isEmpty()) {
            OrderRefundRollupService.updateOrderRefundTotals(ordersToUpdateForReversals);
        }

        isProcessing = false;
    }
}