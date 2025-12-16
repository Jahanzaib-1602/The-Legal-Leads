public class LeadPhotoIdQueueable implements Queueable, Database.AllowsCallouts {

    private Id leadId;

    public LeadPhotoIdQueueable(Id leadId) {
        this.leadId = leadId;
    }

    public void execute(QueueableContext qc) {
        System.debug(' Queueable running for Lead: ' + leadId);

        try {
            String result = LeadPhotoIDFileUploader.downloadAndUploadPhotoIdFile(leadId);
            System.debug(' Queueable result: ' + result);
        } 
        catch (Exception ex) {
            System.debug(' Queueable Error: ' + ex.getMessage());
        }
    }
}