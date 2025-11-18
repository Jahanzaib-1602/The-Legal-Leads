public with sharing class ManualReportSender {

    @AuraEnabled
    public static void sendLatestReport(Id recordId, String reportType) {
        performSendAsync(recordId, reportType);
    }

    @future(callout=true)
    private static void performSendAsync(Id recordId, String reportType) {
        Client__c client = [SELECT Id, Salesforce_Response__c FROM Client__c WHERE Id = :recordId LIMIT 1];
        
        if (String.isEmpty(client.Salesforce_Response__c)) {
            System.debug('ManualReportSender ERROR: Client ' + recordId + ' is missing the Salesforce_Response__c (bpId).');
            return;
        }
        String bpId = client.Salesforce_Response__c;

        String fileNamePattern = '';
        if (reportType == 'Medical') {
            fileNamePattern = 'Medical Report%';
        } else if (reportType == 'Background') {
            fileNamePattern = 'Background Verification Report%';
        } else {
            System.debug('ManualReportSender ERROR: Invalid report type specified: ' + reportType);
            return;
        }

        ContentVersion latestFile;
        Attachment latestAttachment;

        Set<Id> contentDocumentIds = new Set<Id>();
        for (ContentDocumentLink link : [SELECT ContentDocumentId FROM ContentDocumentLink WHERE LinkedEntityId = :recordId]) {
            contentDocumentIds.add(link.ContentDocumentId);
        }

        List<ContentVersion> files = new List<ContentVersion>();
        if (!contentDocumentIds.isEmpty()) {
            files = [
                SELECT Id, Title, VersionData, CreatedDate
                FROM ContentVersion
                WHERE ContentDocumentId IN :contentDocumentIds
                  AND Title LIKE :fileNamePattern
                  AND IsLatest = true
                ORDER BY CreatedDate DESC
                LIMIT 1
            ];
        }

        if (!files.isEmpty()) {
            latestFile = files[0];
        }

        List<Attachment> attachments = [
            SELECT Id, Name, Body, CreatedDate
            FROM Attachment
            WHERE ParentId = :recordId AND Name LIKE :fileNamePattern
            ORDER BY CreatedDate DESC
            LIMIT 1
        ];
        if (!attachments.isEmpty()) {
            latestAttachment = attachments[0];
        }

        String fileName;
        Blob fileBody;

        if (latestFile != null && latestAttachment != null) {
            if (latestFile.CreatedDate >= latestAttachment.CreatedDate) {
                fileName = latestFile.Title + '.pdf';
                fileBody = latestFile.VersionData;
            } else {
                fileName = latestAttachment.Name;
                fileBody = latestAttachment.Body;
            }
        } else if (latestFile != null) {
            fileName = latestFile.Title + '.pdf';
            fileBody = latestFile.VersionData;
        } else if (latestAttachment != null) {
            fileName = latestAttachment.Name;
            fileBody = latestAttachment.Body;
        } else {
            System.debug('ManualReportSender INFO: No file matching "' + fileNamePattern + '" found for Client ' + recordId);
            return;
        }
        
        String endpoint = 'https://bp-contentversion-b37vel.8z2nrm.usa-e2.cloudhub.io/contentAttachment';
        String token = 'bTE4sx8bkQzeYLUVEYBNiYWG';
        //String endpoint = 'https://bp-contentversion-7jnuct.5sc6y6-4.usa-e2.cloudhub.io/contentAttachment';
        //String token = 'HmRcm9htaYzcco5HTPTL2S2DQUzYm5hn';

        Http http = new Http();
        HttpRequest request = new HttpRequest();
        request.setEndpoint(endpoint);
        request.setMethod('POST');
        request.setHeader('Content-Type', 'application/pdf');
        request.setHeader('bpId', bpId);
        request.setHeader('token', token);
        request.setHeader('fileName', fileName);
        request.setBodyAsBlob(fileBody);
        request.setTimeout(60000);

        List<Api_Log__c> apiLogs = new List<Api_Log__c>();
        try {
            HttpResponse response = http.send(request);
            
            Api_Log__c apiLog = new Api_Log__c();
            apiLog.Endpoint__c = endpoint;
            apiLog.Method_Type__c = 'POST';
            apiLog.Response_Code__c = String.valueOf(response.getStatusCode());
            apiLog.Response_Body__c = response.getBody();
            apiLogs.add(apiLog);

            System.debug('ManualReportSender: API Response Code: ' + response.getStatusCode());
        } catch (Exception e) {
            System.debug('ManualReportSender EXCEPTION: ' + e.getMessage());
            Api_Log__c apiLogException = new Api_Log__c();
            apiLogException.Endpoint__c = endpoint;
            apiLogException.Method_Type__c = 'POST';
            apiLogException.Response_Body__c = e.getMessage();
            apiLogs.add(apiLogException);
        }

        if (!apiLogs.isEmpty()) {
            insert apiLogs;
        }
    }
}