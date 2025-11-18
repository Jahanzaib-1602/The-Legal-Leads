/**
 * @description: A dedicated service class to handle the rollup(OVERLAP) calculation of refund amounts to parent Lead Order records.
 * This class is created to break the circular dependency between ClientRefundHandler and ClientRefundPayoutBatch.
 * It contains the shared logic that both the trigger and the batch job need to access.
 * By centralizing this logic here, other classes can call this method without depending on each other.
 */
public with sharing class OrderRefundRollupService {

    /**
     * @description: Sums Client.Refund_Amount_Due__c for related Clients and updates Order.Total_Refund_Amounts__c.
     * This method is called from the ClientRefundHandler (for reversals) AND from ClientRefundPayoutBatch (for applying refunds).
     * @param relatedOrderIds A Set of Order IDs that need their total refund amounts recalculated.
     */
    public static void updateOrderRefundTotals(Set<Id> relatedOrderIds) {
        if (relatedOrderIds == null || relatedOrderIds.isEmpty()) {
            return;
        }

        System.debug('DEBUG: OrderRefundRollupService: START for Order IDs: ' + relatedOrderIds);
        List<Order> ordersToUpdate = new List<Order>();

        // Use an AggregateResult query for better performance and to avoid iterating over clients.
        // This query sums up the refund amounts for all finalized, applied refunds per Order.
        Map<Id, Decimal> orderRefundSums = new Map<Id, Decimal>();
        for (AggregateResult ar : [
            SELECT Lead_Order__c, SUM(Refund_Amount_Due__c) totalRefunds
            FROM Client__c
            WHERE Lead_Order__c IN :relatedOrderIds
            AND Vendor_Lead_Status__c = 'Refunded'       // Only sum clients marked as 'Refunded'
            AND Refund_Applied_to_Payout__c = TRUE       // And confirmed applied by the batch job
            GROUP BY Lead_Order__c
            // WITH SECURITY_ENFORCED // Consider adding if FLS/sharing on these fields is a concern. For future reference, need to add security enforcementin future.
        ]) {
            orderRefundSums.put((Id)ar.get('Lead_Order__c'), (Decimal)ar.get('totalRefunds'));
        }

        // Prepare Order records for update. For any order in the set that had no valid refunds,
        // we must explicitly set its total to 0.
        for (Id orderId : relatedOrderIds) {
            Decimal totalAmount = orderRefundSums.get(orderId);
            if (totalAmount == null) {
                totalAmount = 0; // Default to 0 if no applied refunds were found
            }
            ordersToUpdate.add(new Order(Id = orderId, Total_Refund_Amounts__c = totalAmount));
            System.debug('DEBUG: OrderRefundRollupService: Order ' + orderId + ' Total_Refund_Amounts__c set to: ' + totalAmount);
        }

        if (!ordersToUpdate.isEmpty()) {
            try {
                update ordersToUpdate;
                System.debug('DEBUG: OrderRefundRollupService: Successfully updated ' + ordersToUpdate.size() + ' Order records.');
            } catch (DmlException e) {
                System.debug('ERROR: OrderRefundRollupService: Could not update orders. ' + e.getMessage());
            }
        }
        System.debug('DEBUG: OrderRefundRollupService: END');
    }
}