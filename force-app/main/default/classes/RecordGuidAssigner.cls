public with sharing class RecordGuidAssigner {

    public class Request {
        @InvocableVariable(label='Record ID' description='The ID of the record to update.' required=true)
        public String recordId;

        @InvocableVariable(label='Field API Name' description='The API name of the text field to populate with the GUID.' required=true)
        public String fieldName;
    }

    @InvocableMethod(label='Assign GUID to Record Field' description='Generates a new GUID and updates it on the specified field of the provided record.')
    public static void assignGuid(List<Request> requests) {
        
        List<sObject> recordsToUpdate = new List<sObject>();

        for (Request req : requests) {
            if (String.isNotBlank(req.recordId) && String.isNotBlank(req.fieldName)) {
                
                String newGuid = generateUUID();

                SObjectType objectType = Id.valueOf(req.recordId).getSObjectType();

                sObject recordToUpdate = objectType.newSObject(req.recordId);

                recordToUpdate.put(req.fieldName, newGuid);

                recordsToUpdate.add(recordToUpdate);
            }
        }

        if (!recordsToUpdate.isEmpty()) {
            try {
                update recordsToUpdate;
            } catch (Exception e) {
                System.debug(LoggingLevel.ERROR, 'Failed to update records with GUID. Error: ' + e.getMessage());
                throw e;
            }
        }
    }

    private static String generateUUID() {
        Blob b = Crypto.GenerateAESKey(128);
        String h = EncodingUtil.ConvertTohex(b);
        return h.substring(0,8) + '-' + 
               h.substring(8,12) + '-' + 
               h.substring(12,16) + '-' + 
               h.substring(16,20) + '-' + 
               h.substring(20);
    }
}