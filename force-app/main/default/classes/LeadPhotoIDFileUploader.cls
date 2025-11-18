public with sharing class LeadPhotoIDFileUploader {
    @AuraEnabled
    public static String testDownloadFromDrive(String driveUrl) {
        if (String.isBlank(driveUrl)) {
            System.debug('Drive URL is blank or null.');
            return 'Drive URL is blank or null.';
        }

        String fileId = extractDriveFileId(driveUrl);
        if (String.isBlank(fileId)) {
            System.debug('Could not extract file ID from URL: ' + driveUrl);
            return 'Could not extract file ID from URL.';
        }
        System.debug('Extracted File ID: ' + fileId);

        String downloadUrl = 'https://drive.google.com/uc?export=view&id=' + fileId;
        System.debug('Constructed Download URL: ' + downloadUrl);

        Http http = new Http();
        HttpRequest req = new HttpRequest();
        req.setEndpoint(downloadUrl);
        req.setMethod('GET');

        try {
            HttpResponse res = http.send(req);
            System.debug('HTTP Status: ' + res.getStatus());
            System.debug('HTTP Status Code: ' + res.getStatusCode());

            // Handling redirect
            if (res.getStatusCode() >= 300 && res.getStatusCode() < 400) {
                String redirectUrl = res.getHeader('Location');
                System.debug('Redirect URL: ' + redirectUrl);

                if (redirectUrl != null) {
                    HttpRequest redirectReq = new HttpRequest();
                    redirectReq.setEndpoint(redirectUrl);
                    redirectReq.setMethod('GET');

                    HttpResponse redirectRes = http.send(redirectReq);
                    System.debug('Redirect HTTP Status: ' + redirectRes.getStatus());
                    System.debug('Redirect HTTP Status Code: ' + redirectRes.getStatusCode());

                    if (redirectRes.getStatusCode() == 200) {
                        Integer bodyLength = redirectRes.getBodyAsBlob().size();
                        System.debug('Downloaded file size after redirect: ' + bodyLength);
                        return 'Success after redirect! Downloaded file size: ' + bodyLength + ' bytes.';
                    } else {
                        System.debug('Failed to download after redirect. Status code: ' + redirectRes.getStatusCode() + ' Body: ' + redirectRes.getBody());
                        return 'Failed after redirect. HTTP Status: ' + redirectRes.getStatus() + ' Body: ' + redirectRes.getBody();
                    }
                } else {
                    return 'Redirect location header is missing.';
                }
            } else if (res.getStatusCode() == 200) {
                Integer bodyLength = res.getBodyAsBlob().size();
                System.debug('Response Body Size (bytes): ' + bodyLength);
                return 'Success! Downloaded file size: ' + bodyLength + ' bytes.';
            } else {
                System.debug('Failed to download file. Status code: ' + res.getStatusCode() + ' Body: ' + res.getBody());
                return 'Failed to download file. HTTP Status: ' + res.getStatus() + ' Body: ' + res.getBody();
            }
        } catch (Exception ex) {
            System.debug('Exception during HTTP callout (testDownloadFromDrive): ' + ex.getMessage());
            System.debug('Stack Trace (testDownloadFromDrive): ' + ex.getStackTraceString());
            return 'Exception during HTTP callout (testDownloadFromDrive): ' + ex.getMessage();
        }
    }

    @AuraEnabled
    public static String downloadAndUploadPhotoIdFile(Id leadId) {
        if (leadId == null) {
            System.debug('Lead Id is required.');
            throw new AuraHandledException('Lead Id is required.');
        }

        Lead leadRecord = [SELECT Id, Photo_ID_URL__c FROM Lead WHERE Id = :leadId LIMIT 1];

        if (String.isBlank(leadRecord.Photo_ID_URL__c)) {
            System.debug('No Photo ID URL found on the Lead record.');
            throw new AuraHandledException('No Photo ID URL found on the Lead record.');
        }

        String driveUrl = leadRecord.Photo_ID_URL__c;
        System.debug('Photo_ID_URL__c from Lead: ' + driveUrl); // Logging the source URL

        String driveFileId = extractDriveFileId(driveUrl);
        if (String.isBlank(driveFileId)) {
            System.debug('Could not extract Google Drive File ID from URL: ' + driveUrl);
            throw new AuraHandledException('Could not extract Google Drive File ID from URL.');
        }
        System.debug('Extracted Drive File ID: ' + driveFileId);

        // Helper method to download and upload file, and linking to Lead
        try {
            return GoogleDriveFileService.downloadAndUploadDriveImage(leadId, driveFileId);
        } catch (Exception ex) {
            System.debug('Exception in downloadAndUploadPhotoIdFile during call to GoogleDriveFileService: ' + ex.getMessage());
            System.debug('Stack Trace (downloadAndUploadPhotoIdFile): ' + ex.getStackTraceString());
            //throw new AuraHandledException('Error processing Google Drive file: ' + ex.getMessage());
            if (ex instanceof AuraHandledException) {
                throw ex; // Re-throw the original AuraHandledException
            } else {
                // For any other unexpected exception types, wrap them in a generic AuraHandledException.
                throw new AuraHandledException('An unexpected error occurred during file processing: ' + ex.getMessage());
            }   
            
        }
    }

    private static String extractDriveFileId(String url) {
        if (url == null) return null;

        Pattern p = Pattern.compile('/d/([a-zA-Z0-9_-]+)');
        Matcher m = p.matcher(url);
        if (m.find()) {
            return m.group(1);
        }
        return null;
    }
}