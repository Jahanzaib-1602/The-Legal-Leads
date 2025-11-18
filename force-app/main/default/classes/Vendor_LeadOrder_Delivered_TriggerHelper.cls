/**
* @File Name : Vendor_LeadOrder_Delivered_TriggerHelper.cls
* @Description : Vendor Lead Order Delivered Trigger helper class
* @Author : Shrey Patel
* @Last Modified By : Shrey Patel
* @Last Modified On : September 5, 2024
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | September 5, 2024 |   | Initial Version
**/

public class Vendor_LeadOrder_Delivered_TriggerHelper {

    public static void handleClosedClients(List<Client__c> newClients, List<Client__c> oldClients) {
        Set<Id> ordersToUpdate = new Set<Id>();

        // Identify orders to update due to new or updated clients
        for (Client__c newClient : newClients) {
            if (isClosedClient(newClient)) {
                if(newClient.Vendor_Lead_Order__c!=null){
                    ordersToUpdate.add(newClient.Vendor_Lead_Order__c);
                }
            }
        }
        
        for (Client__c oldClient : oldClients) {
            if (isClosedClient(oldClient)) {
                if(oldClient.Vendor_Lead_Order__c!=null){
                    ordersToUpdate.add(oldClient.Vendor_Lead_Order__c);
                }
            }
        }

        System.debug('ordersToUpdate: ' + ordersToUpdate);
        if(ordersToUpdate.size()!=0){
            // Update orders using batch processing
        	Database.executeBatch(new Vendor_LeadOrder_Delivered_Batch(ordersToUpdate), 200); 
        }

    }

    private static Boolean isClosedClient(Client__c client) {
        return client != null && (client.Vendor_Lead_Status__c != null);
    }

	public static void processChangedClients(List<Client__c> newClients, List<Client__c> oldClients) {
        List<Client__c> changedNewClients = new List<Client__c>();
        List<Client__c> changedOldClients = new List<Client__c>();
    
        // Identify clients with changes in Lead_Status__c or Lead_Order__c fields
        if(oldClients.size()==newClients.size()){
            for (Integer i = 0; i < newClients.size(); i++) {
                Client__c newClient = newClients[i];
                Client__c oldClient = (i < oldClients.size()) ? oldClients[i] : null;
        
                if (hasStatusOrOrderChanged(newClient, oldClient)) {
                    changedNewClients.add(newClient);
                    changedOldClients.add(oldClient);
                }
        	}
        }else if(oldClients.size()!=0){
            changedOldClients = oldClients;
        }else{
            changedNewClients = newClients;
        }
    
        // Call handleClosedClients function with the modified lists
        if (!changedNewClients.isEmpty()||!changedOldClients.isEmpty()) {
            handleClosedClients(changedNewClients, changedOldClients);
        }
    }

    private static Boolean hasStatusOrOrderChanged(Client__c newClient, Client__c oldClient) {
        return (newClient.Vendor_Lead_Status__c != oldClient.Vendor_Lead_Status__c || newClient.Vendor_Lead_Order__c != oldClient.Vendor_Lead_Order__c);
    }
}