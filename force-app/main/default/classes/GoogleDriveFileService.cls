public with sharing class GoogleDriveFileService {

    @AuraEnabled(cacheable=true)
public static String getLatestPhotoIdFile(Id leadId) {
    try {
        // Query ContentDocumentLinks for the lead, but only ContentDocuments whose Title contains 'idv_'
        List<ContentDocumentLink> links = [
            SELECT ContentDocumentId, ContentDocument.Title, ContentDocument.CreatedDate
            FROM ContentDocumentLink
            WHERE LinkedEntityId = :leadId
              AND ContentDocument.Title LIKE '%idv_%'
            ORDER BY ContentDocument.CreatedDate DESC
            LIMIT 1
        ];

        if (links.isEmpty()) {
            System.debug('No IDV ContentDocumentLink found for Lead ID: ' + leadId);
            return null;
        }

        // Get latest ContentVersion for that ContentDocument
        List<ContentVersion> cvs = [
            SELECT Id
            FROM ContentVersion
            WHERE ContentDocumentId = :links[0].ContentDocumentId
              AND IsLatest = TRUE
            ORDER BY VersionNumber DESC
            LIMIT 1
        ];

        if (cvs.isEmpty()) {
            System.debug('No ContentVersion found for ContentDocumentId: ' + links[0].ContentDocumentId);
            return null;
        }

        System.debug('Found IDV ContentVersion Id: ' + cvs[0].Id + ' for Lead: ' + leadId);
        return '/sfc/servlet.shepherd/version/renditionDownload?rendition=THUMB720BY480&versionId=' + cvs[0].Id;

    } catch (Exception e) {
        System.debug('Error in getLatestPhotoIdFile: ' + e.getMessage());
        System.debug('Stack Trace (getLatestPhotoIdFile): ' + e.getStackTraceString());
        return null;
    }
}


    public static String downloadAndUploadDriveImage(Id leadId, String driveFileId) {
        // Construct direct download URL for Google Drive file
        String driveDownloadUrl = 'https://drive.google.com/uc?export=download&id=' + driveFileId;
        System.debug('Attempting to download from URL: ' + driveDownloadUrl);

        Http http = new Http();
        HttpRequest request = new HttpRequest();
        request.setEndpoint(driveDownloadUrl);
        request.setMethod('GET');
        request.setTimeout(60000); //timeout (60 seconds) for the callout

        try {
            HttpResponse response = http.send(request);
            System.debug('Google Drive Callout Status Code: ' + response.getStatusCode());
            System.debug('Google Drive Callout Status: ' + response.getStatus());
            // Logging the full body for non-200 responses to see Google's error message
			// REDIRECT HANDLING
            if (response.getStatusCode() >= 300 && response.getStatusCode() < 400) {
                String redirectUrl = response.getHeader('Location');
                System.debug('Redirect URL found: ' + redirectUrl);

                if (String.isNotBlank(redirectUrl)) {
                    HttpRequest redirectReq = new HttpRequest();
                    redirectReq.setEndpoint(redirectUrl);
                    redirectReq.setMethod('GET'); // GET for the redirect
                    redirectReq.setTimeout(60000); //timeout to redirect request
                    
                    response = http.send(redirectReq);
                    System.debug('Redirected Google Drive Callout Status Code: ' + response.getStatusCode());
                    System.debug('Redirected Google Drive Callout Status: ' + response.getStatus());
                } else {
                    throw new AuraHandledException('Redirect occurred but no Location header found.');
                }
            }
            // END OF REDIRECT HANDLING

            if (response.getStatusCode() != 200) {
                System.debug('Google Drive Callout Failed Body: ' + response.getBody());
                String errorMessage = 'Failed to download image from Google Drive. Status: ' + response.getStatusCode() + ' ' + response.getStatus();
                // Append body if it's short enough and contains a meaningful error
                if (response.getBody() != null && response.getBody().length() < 255) {
                    errorMessage += '. Response: ' + response.getBody();
                }
                throw new AuraHandledException(errorMessage);
            }

            Blob fileBody = response.getBodyAsBlob();
            System.debug('Downloaded file body size: ' + fileBody.size() + ' bytes.');

            // Checking Heap size before creating ContentVersion, useful for very large files
            if (Limits.getHeapSize() + fileBody.size() > Limits.getLimitHeapSize()) {
                 String limitExceededMsg = 'Potential Heap Size Limit Exceeded. Downloaded file size: ' + fileBody.size() + ' bytes. Current Heap: ' + Limits.getHeapSize() + ' Limit: ' + Limits.getLimitHeapSize();
                 System.debug(limitExceededMsg);
                 //throw new AuraHandledException('File too large to process in Salesforce. Downloaded size: ' + fileBody.size() + ' bytes.');
                 throw new AuraHandledException('File size too big (' + (Decimal.valueOf(fileBody.size()) / (1024 * 1024)).setScale(2) + ' MB). Please download manually and upload directly to Salesforce Files.');
            }


            ContentVersion cv = new ContentVersion();
            
            //cv.Title = 'Photo_ID_' + leadId;
            cv.Title = 'idv_Photo_ID_' + leadId;
            cv.PathOnClient = 'Photo_ID.jpg';
            cv.VersionData = fileBody;
            cv.FirstPublishLocationId = leadId;
            System.debug('Attempting to insert ContentVersion.');
            insert cv;
            System.debug('ContentVersion inserted successfully with Id: ' + cv.Id);

            return cv.Id;
            
        } catch (System.CalloutException ce) {
            System.debug('CalloutException in downloadAndUploadDriveImage: ' + ce.getMessage());
            System.debug('Stack Trace (CalloutException): ' + ce.getStackTraceString());
            
            if (ce.getMessage().contains('Exceeded max size limit')) {
                throw new AuraHandledException('File size too big. Please download manually and verify ID. Upload directly to Salesforce Files if needed.');
            } else {
                // For other types of CalloutExceptions (e.g., network issues)
                throw new AuraHandledException('Network or Google Drive connection error: ' + ce.getMessage());
            }
          
            //throw new AuraHandledException('Network or Google Drive connection error: ' + ce.getMessage());
        } catch (System.LimitException le) {
            System.debug('LimitException in downloadAndUploadDriveImage: ' + le.getMessage());
            System.debug('Stack Trace (LimitException): ' + le.getStackTraceString());
            throw new AuraHandledException('File size too big. Please download manually and upload directly to Salesforce Files. (Error: ' + le.getMessage() + ')');
            //throw new AuraHandledException('Salesforce limit exceeded during file processing: ' + le.getMessage() + '. This often means the file is too large.');
        } catch (Exception ex) {
            System.debug('Generic Exception in downloadAndUploadDriveImage: ' + ex.getTypeName() + ': ' + ex.getMessage());
            System.debug('Stack Trace (Generic Exception): ' + ex.getStackTraceString());
            throw new AuraHandledException('An unexpected error occurred during file operation: ' + ex.getMessage());
        }
    }
}