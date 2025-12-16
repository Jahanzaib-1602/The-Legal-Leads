public class LeadPhotoIdFutureService {

    @future(callout=true)
    public static void autoUploadPhotoIds(List<Id> leadIds) {
        if (leadIds == null || leadIds.isEmpty()) {
            return;
        }

        for (Id leadId : leadIds) {
            try {
                               String cvId = LeadPhotoIDFileUploader.downloadAndUploadPhotoIdFile(leadId);
                System.debug('Auto-upload success for Lead ' + leadId + '. ContentVersionId = ' + cvId);

            } catch (Exception ex) {
                System.debug('Error auto-uploading Photo ID for Lead ' + leadId +
                             ': ' + ex.getMessage());
            }
        }
    }
}