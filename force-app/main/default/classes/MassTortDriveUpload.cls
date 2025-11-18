public class MassTortDriveUpload {
    @invocableMethod(label='Upload_files_MTS_Drive' description='Upload files to MTS Drive')
    public static void mtsFileUpload(List<Id> clientIds) {
        if(System.IsBatch() == false && System.IsFuture() == false) {
            uploadFiles(clientIds);
        }
    }

    @future(callout=true)
    public static void uploadFiles(List<Id> clientIds) {
        Id clientId = clientIds[0];
        Client__c client = [SELECT Id, Name, Salesforce_Response__c, Qualifier_Recording__c FROM Client__c WHERE Id = :clientId];
        // get the last part of the Salesforce_Response__c field success - ZHGU6X5O - Lead Accepted - https://drive.google.com/drive/folders
        String[] responseParts = client.Salesforce_Response__c.split(' - ');
        String drive_folder_id = responseParts[responseParts.size() - 1];
        System.debug('drive folder id: '+ drive_folder_id);
        String pingUrl = 'https://balto2sf.expressmarketinginc.com/MTS/upload';
        Map<String, String> headers = new Map<String, String>();
        headers.put('Content-Type', 'application/json');
        headers.put('Authorization', 'Bearer NkZLZmpla1FjTEJUVkpyYWozMDY6Y1lXdFlCbWk2b251ekNyb00wUnRNZTFTeE04Z0xS');
        String body = '{"client_id": "' + client.Id + '", "audio_file_url": "' + client.Qualifier_Recording__c + '", "client_folder_id": "' + drive_folder_id + '"}';
        List<Api_Log__c> apiLogs = new List<Api_Log__c>();
        ApiCaller.ApiResponse pingApiCall=ApiCaller.apiCall(pingUrl,'POST', body, headers);
        apiLogs.add(pingApiCall.apiLog);
        String response = pingApiCall.responseBody;
        Map<String, Object> responseMap = (Map<String, Object>) JSON.deserializeUntyped(response);
        String message = (String) responseMap.get('message');
        String error = (String) responseMap.get('error');
        insert apiLogs;
    }
}