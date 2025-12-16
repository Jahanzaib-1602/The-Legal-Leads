public with sharing class LeadPhotoIDFileUploader {
    @AuraEnabled
    public static String testDownloadFromDrive(String driveUrl) {

    if (String.isBlank(driveUrl)) {
        return 'Drive URL is blank or null.';
    }

    Map<String, String> info = extractDriveFileId(driveUrl);
    String provider = info.get('provider');
    String fileId = info.get('fileId');

    if (String.isBlank(fileId)) {
        return 'Could not extract file ID from URL.';
    }

    if (provider != 'google') {
        return 'This test method only supports Google Drive URLs.';
    }

    String downloadUrl = 'https://drive.google.com/uc?export=view&id=' + fileId;

    Http http = new Http();
    HttpRequest req = new HttpRequest();
    req.setEndpoint(downloadUrl);
    req.setMethod('GET');

    try {
        HttpResponse res = http.send(req);

        if (res.getStatusCode() == 200) {
            Integer bodyLength = res.getBodyAsBlob().size();
            return 'Success! Downloaded file size: ' + bodyLength + ' bytes.';
        }

        if (res.getStatusCode() >= 300 && res.getStatusCode() < 400) {
            String redirectUrl = res.getHeader('Location');

            if (redirectUrl != null) {
                HttpRequest req2 = new HttpRequest();
                req2.setEndpoint(redirectUrl);
                req2.setMethod('GET');

                HttpResponse res2 = http.send(req2);

                if (res2.getStatusCode() == 200) {
                    Integer size2 = res2.getBodyAsBlob().size();
                    return 'Success after redirect! Downloaded size: ' + size2 + ' bytes.';
                }
            }

            return 'Redirect failed or missing location.';
        }

        return 'Failed: HTTP ' + res.getStatusCode() + ' — ' + res.getBody();

    } catch (Exception ex) {
        return 'Exception: ' + ex.getMessage();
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

        try{
            Map<String, String> info = extractDriveFileId(driveUrl);
            String provider = info.get('provider');
            String fileId = info.get('fileId');
            System.debug('leadId: ' + leadId);
            System.debug('provider: ' + provider);
            System.debug('fileId: ' + fileId);

            return GoogleDriveFileService.downloadAndUploadDriveImage(leadId, fileId, provider);
        }
         catch (Exception ex) {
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


    private static Map<String, String> extractDriveFileId(String url) {
    Map<String, String> info = new Map<String, String>();
    if (String.isBlank(url)) {
        return info;
    }
    String u = url.toLowerCase();

    if (u.contains('drive.google.com')) {
        Pattern p1 = Pattern.compile('/d/([a-zA-Z0-9-_]+)');
        Matcher m1 = p1.matcher(url);
        if (m1.find()) {
            info.put('provider', 'google');
            info.put('fileId', m1.group(1));
            return info;
        }
    }

     if (u.contains('dropbox.com')) {
        info.put('provider', 'dropbox');
        info.put('fileId', url);
        return info;
    }

    if (u.contains('onedrive.live.com') || u.contains('1drv.ms') || u.contains('sharepoint.com')) {
        info.put('provider', 'onedrive');
        info.put('fileId', url);
        return info;
    }

    info.put('provider', 'direct');
    info.put('fileId', url);
    return info;
}

}