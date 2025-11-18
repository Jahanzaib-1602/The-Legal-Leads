public class LeadOrder_Delivered_TriggerHelper {
    
    public static void handleClosedClients(List<Client__c> newClients, List<Client__c> oldClients) {
        Set<Id> ordersToUpdate = new Set<Id>();

        // Identify orders to update due to new or updated clients
        for (Client__c newClient : newClients) {
            if (isClosedClient(newClient)) {
                if(newClient.Lead_Order__c!=null){
                    ordersToUpdate.add(newClient.Lead_Order__c);
                }
            }
        }
        
        for (Client__c oldClient : oldClients) {
            if (isClosedClient(oldClient)) {
                if(oldClient.Lead_Order__c!=null){
                    ordersToUpdate.add(oldClient.Lead_Order__c);
                }
            }
        }

        System.debug('ordersToUpdate: ' + ordersToUpdate);
        if(ordersToUpdate.size()!=0){
            // Update orders using batch processing
        	Database.executeBatch(new LeadOrder_Delivered_Batch(ordersToUpdate), 200); 
        }

    }

    private static Boolean isClosedClient(Client__c client) {
        return client != null && (client.Lead_Status__c == 'Approved' || client.Lead_Status__c == 'Flipped Firm');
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

        return (newClient.Lead_Status__c != oldClient.Lead_Status__c || newClient.Lead_Order__c != oldClient.Lead_Order__c);
    }


}