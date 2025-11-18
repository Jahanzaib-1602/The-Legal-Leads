public class ClientTriggerHandler {
    private static Boolean hasRunAfterInsert = false;
    private static Boolean hasRunAfterUpdate = false;

    public static void beforeInsertHandler(List<Client__c> newClients) {
        ClientTriggerUtility.checkDuplicates(newClients);
    }

    public static void afterInsertHandler(List<Client__c> newClients) {
        if (hasRunAfterInsert) {
            System.debug('afterInsertHandler already executed, skipping');
            return;
        }
        hasRunAfterInsert = true;
        try {
            ClientTriggerUtility.notifyForRecordings(newClients);
            System.enqueueJob(new DocumentVersionLinkUpdater(newClients, 5));
        } finally {
            hasRunAfterInsert = false;
        }
    }

    public static void afterUpdateHandler(List<Client__c> newClients, Map<Id, Client__c> oldMap) {
        if (hasRunAfterUpdate) {
            System.debug('afterUpdateHandler already executed, skipping');
            return;
        }
        hasRunAfterUpdate = true;
        try {
            Client__c client = newClients[0];
            Client__c clientOld = oldMap.get(client.Id);
            List<Account> firms = [SELECT Id, Name FROM Account WHERE Name IN ('Broughton Partners')];
            if (client.Salesforce_Response__c != null && client.Salesforce_Response__c != clientOld.Salesforce_Response__c) {
                for (Account acc : firms) {
                    if (client.Firm2__c == acc.Id) {
                        System.enqueueJob(new BroughtonPartnersPushPDF(client.Id, client.Salesforce_Response__c));
                    }
                }
            }
        } finally {
            hasRunAfterUpdate = false;
        }
    }
}