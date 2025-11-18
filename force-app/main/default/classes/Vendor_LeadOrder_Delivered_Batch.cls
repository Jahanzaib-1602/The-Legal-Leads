/**
* @File Name : Vendor_LeadOrder_Delivered_Batch.cls
* @Description : Vendor lead order delivered batch class
* @Author : Shrey Patel
* @Last Modified By : Shrey Patel
* @Last Modified On : September 5, 2024
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | September 5, 2024 |   | Initial Version
**/

public class Vendor_LeadOrder_Delivered_Batch implements Database.Batchable<sObject>, Database.Stateful {
	private Map<Id, Integer> orderDeliveredCountMap;
    private Set<Id> ordersToUpdate;

    // Constructor to initialize the set of orders
    public Vendor_LeadOrder_Delivered_Batch(Set<Id> ordersToUpdate) {
        this.ordersToUpdate = ordersToUpdate;
        this.orderDeliveredCountMap = new Map<Id, Integer>();
    }

    // Start method to query for the relevant clients
    public Database.QueryLocator start(Database.BatchableContext bc) {
        System.debug('ordersToUpdate: ' + ordersToUpdate);
        return Database.getQueryLocator([
            SELECT Id, Vendor_Lead_Order__c, Vendor_Lead_Status__c
            FROM Client__c
            WHERE Vendor_Lead_Order__c IN :ordersToUpdate]);
    }

    // Execute method to process the queried clients and update orders
    public void execute(Database.BatchableContext bc, List<Client__c> scope) {
        System.debug('Clients: '+ scope);
        // Count closed clients per order
        for (Client__c client : scope) {
            Id orderId = client.Vendor_Lead_Order__c;
            if (!orderDeliveredCountMap.containsKey(orderId)) {
                orderDeliveredCountMap.put(orderId, 0);
            }            

            if (client.Vendor_Lead_Status__c != null) {
                orderDeliveredCountMap.put(orderId, orderDeliveredCountMap.get(orderId) + 1);
            }/* else {
                orderDeliveredCountMap.put(orderId, orderDeliveredCountMap.get(orderId) - 1);
            }*/
        }
    }

    // Finish method to update orders based on the counts
    public void finish(Database.BatchableContext bc) {
        List<Order> ordersToUpdateList = new List<Order>();
    
        // Query for orders without associated clients
        Set<Id> ordersWithoutClients = ordersToUpdate.clone();
        ordersWithoutClients.removeAll(orderDeliveredCountMap.keySet());
        
        System.debug('ordersWithClients: '+ orderDeliveredCountMap);
        System.debug('ordersWithoutClients: '+ ordersWithoutClients);
    
        for (Id orderId : ordersWithoutClients) {
            // Set Order_Delivered__c to 0 for orders without clients
            ordersToUpdateList.add(new Order(Id = orderId, Order_Delivered__c = 0));
        }
    
        for (Id orderId : orderDeliveredCountMap.keySet()) {
            Integer updatedOrderDelivered = orderDeliveredCountMap.get(orderId);
            ordersToUpdateList.add(new Order(Id = orderId, Order_Delivered__c = updatedOrderDelivered));
        }
    
        if (!ordersToUpdateList.isEmpty()) {
            update ordersToUpdateList;
        }
    }
}