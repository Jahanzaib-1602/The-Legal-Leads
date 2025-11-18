public class DocumentVersionLinkUpdater implements Queueable, Database.AllowsCallouts {
    private List<Id> clientRecordIds;
    private Integer retryCount;
    
    public DocumentVersionLinkUpdater(List<Client__c> clientRecords, Integer retryCount) {
        this.clientRecordIds = new List<Id>();
        for (Client__c client : clientRecords) {
            this.clientRecordIds.add(client.Id);
        }
        this.retryCount = retryCount;
    }
    
    public void execute(QueueableContext context) {
        if (retryCount <= 0) {
            System.debug('Max retries reached. Aborting execution.');
            return;
        }
        
        try {
            List<Client__c> clientRecords = [SELECT Id, ContentVersionId__c, Plaid_ID__c FROM Client__c WHERE Id IN :clientRecordIds];
            Boolean success = ClientTriggerUtility.updateDocumentVersionLink(clientRecords);
            
            if (!success && retryCount > 1) {  // Ensure it stops retrying after the last attempt
                System.debug('Retrying updateDocumentVersionLink. Remaining retries: ' + (retryCount - 1));
                System.enqueueJob(new DocumentVersionLinkUpdater(clientRecords, retryCount - 1));
            }
        } catch (Exception ex) {
            System.debug('Exception in DocumentVersionLinkUpdater: ' + ex.getMessage());
        }
    }
}