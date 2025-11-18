@RestResource(urlMapping='/attachPandadoc')
global with sharing class AttachPandadocDocumentsv2 {

    @future(callout=true)
    public static void attachDocumentsAsync(Id recordId, String signedDocumentsJSON) {
        Lead currentLead = [SELECT Name FROM Lead WHERE Id = :recordId LIMIT 1];
        String leadName = currentLead.Name.replace(' ', '_');
        System.debug('Lead name is' + leadName);
        List<Object> documentList = (List<Object>) JSON.deserializeUntyped(signedDocumentsJSON);
        System.debug('Document List is' + documentList);
        List<ContentVersion> contentVersions = new List<ContentVersion>();

        for (Object docObj : documentList) {
            Map<String, Object> docMap = (Map<String, Object>) docObj;
            String documentId = (String) docMap.get('ID');
            String subject = (String) docMap.get('subject');
            String filePrefix = 'Document';
            if (subject != null) {
                List<String> parts = subject.split(' - ');
                if (parts.size() > 1) {
                    filePrefix = parts[1].trim();
                }
            }
            String fileName = filePrefix + '_' + leadName + '.pdf';
            System.debug('File Name is' + fileName);
            
            //Temporary Check against ghost file - START OF NEW CHECK
            
			// Skip if the file is a known ghost file - Disclaimer_TestJohn_C._Test.pdf
            if (fileName == 'Disclaimer_TestJohn_C._Test.pdf') {
                System.debug('Skipping ghost file: ' + fileName);
                continue;
            }
            //END OF NEW CHECK
            
            
            ContentVersion content = savePdfAsContentVersion(documentId, fileName, recordId);
            if (content != null && content.VersionData != null) {
                contentVersions.add(content);
            }
        }

        if (!contentVersions.isEmpty()) {
            try {
                insert contentVersions;
                System.debug('Content Versions are' + contentVersions);
            } catch (Exception e) {
                System.debug('Error inserting ContentVersion in future method: ' + e.getMessage());
                // Consider adding error handling logic here, like logging to a custom object
            }
        }
    }

    @HttpPost
    global static String attachDocuments() {
        RestRequest req = RestContext.request;
        RestResponse res = RestContext.response;

        try {
            Map<String, Object> body = (Map<String, Object>) JSON.deserializeUntyped(req.requestBody.toString());
            String recordId = (String) body.get('id');
            System.debug('Record ID is' + recordId);
            
            if (String.isBlank(recordId)) {
                res.statusCode = 400;
                return 'Missing ID in request body.';
            }

            Lead currentLead = [
                SELECT Name, PLM_Signed_Documents__c
                FROM Lead
                WHERE Id = :recordId
                LIMIT 1
            ];

            if (String.isBlank(currentLead.PLM_Signed_Documents__c)) {
                return 'No signed documents found.';
            }

            // Call the future method to handle the callouts and insertion
            attachDocumentsAsync(recordId, currentLead.PLM_Signed_Documents__c);
            return 'Processing documents in the background...'; // Return a message indicating background processing

        } catch (Exception e) {
            res.statusCode = 500;
            return 'Error: ' + e.getMessage();
        }
    }

    private static ContentVersion savePdfAsContentVersion(String documentId, String fileName, Id parentId) {
        Http http = new Http();
        HttpRequest request = new HttpRequest();
        request.setEndpoint('https://api.pandadoc.com/public/v1/documents/' + documentId + '/download');
        request.setMethod('GET');
        request.setHeader('Authorization', 'API-Key 0e884b62f6436213bbd6972c39666baa5d108769');

        try {
            HttpResponse response = http.send(request);
            if (response.getStatusCode() == 200) {
                ContentVersion content = new ContentVersion();
                content.Title = fileName;
                content.PathOnClient = fileName;
                content.VersionData = response.getBodyAsBlob();
                content.FirstPublishLocationId = parentId;
                return content;
            } else {
                System.debug('Failed to download: ' + response.getStatusCode() + ', ' + response.getBody());
                return null;
            }
        } catch (Exception e) {
            System.debug('HTTP callout error: ' + e.getMessage());
            return null;
        }
    }
}