public class PatientFileDownloader {
    public class FileRequest {
        @InvocableVariable(label='Lead Record ID' required=true)
        public Id leadId;
        @InvocableVariable(label='External Patient ID' required=true)
        public String externalPatientId;
    }
    
    @InvocableMethod(label='Download and Attach Patient Files' description='Enqueues a job to download files from the API and attach them to the Lead record.')
    public static void downloadAndAttachFiles(List<FileRequest> requests) {
        if (requests == null || requests.isEmpty()) {
            return;
        }
        
        Id leadId = requests[0].leadId;
        String patientId = requests[0].externalPatientId;
        
        System.enqueueJob(new PatientFileDownloaderQueueable(leadId, patientId));
    }
    
    public class PatientFileDownloaderQueueable implements Queueable, Database.AllowsCallouts {
        private Id leadId;
        private String patientId;
        
        public PatientFileDownloaderQueueable(Id leadId, String patientId) {
            this.leadId = leadId;
            this.patientId = patientId;
        }
        
        public void execute(QueueableContext context) {
            try {
                String jsonResponse = ExternalPatientAPIService.getPatientByIdNoLog(patientId);
                Map<String, Object> responseMap = (Map<String, Object>) JSON.deserializeUntyped(jsonResponse);
                Map<String, Object> dataMap = (Map<String, Object>) responseMap.get('data');
                Map<String, Object> patientDataMap = (Map<String, Object>) dataMap.get('data');
                Map<String, Object> filesMap = (Map<String, Object>) patientDataMap.get('files');
                
                if (filesMap == null) {
                    return;
                }
                
                List<FileDownloadRequest> allFiles = new List<FileDownloadRequest>();
                
                List<Object> medicalHistoryUrls = (List<Object>) filesMap.get('full-medical-history');
                if (medicalHistoryUrls != null && !medicalHistoryUrls.isEmpty()) {
                    Integer count = 1;
                    for (Object urlObj : medicalHistoryUrls) {
                        allFiles.add(new FileDownloadRequest((String)urlObj, 'MRC3 Med History', count));
                        count++;
                    }
                }
                
                List<Object> summaryDocUrls = (List<Object>) filesMap.get('summary-doc');
                if (summaryDocUrls != null && !summaryDocUrls.isEmpty()) {
                    Integer count = 1;
                    for (Object urlObj : summaryDocUrls) {
                        allFiles.add(new FileDownloadRequest((String)urlObj, 'MRC3 Summary', count));
                        count++;
                    }
                }
                
                // STEP 1: Download ALL files first (all callouts complete)
                List<FileToCreate> filesToInsert = new List<FileToCreate>();
                for (FileDownloadRequest fileReq : allFiles) {
                    HttpRequest req = new HttpRequest();
                    req.setEndpoint(fileReq.url);
                    req.setMethod('GET');
                    req.setTimeout(120000);
                    
                    HttpResponse res = new Http().send(req);
                    
                    if (res.getStatusCode() == 200) {
                        FileToCreate f = new FileToCreate();
                        f.data = res.getBodyAsBlob();
                        f.title = fileReq.prefix + ' - ' + fileReq.count;
                        f.pathOnClient = fileReq.prefix.replace(' ', '_') + '_' + fileReq.count + '.pdf';
                        filesToInsert.add(f);
                    } else {
                        System.debug('Failed to download file from ' + fileReq.url + '. Status: ' + res.getStatusCode());
                    }
                }
                
                // STEP 2: After ALL callouts are done, perform DML
                if (!filesToInsert.isEmpty()) {
                    List<ContentVersion> cvList = new List<ContentVersion>();
                    for (FileToCreate f : filesToInsert) {
                        ContentVersion cv = new ContentVersion();
                        cv.VersionData = f.data;
                        cv.Title = f.title;
                        cv.PathOnClient = f.pathOnClient;
                        //cv.Is_Sensitive_Document__c = true;
                        cvList.add(cv);
                    }
                    insert cvList;
                    
                    Set<Id> cvIds = new Set<Id>();
                    for (ContentVersion cv : cvList) {
                        cvIds.add(cv.Id);
                    }
                    
                    List<ContentVersion> insertedCVs = [
                        SELECT Id, ContentDocumentId 
                        FROM ContentVersion 
                        WHERE Id IN :cvIds
                    ];
                    
                    List<ContentDocumentLink> cdlList = new List<ContentDocumentLink>();
                    for (ContentVersion cv : insertedCVs) {
                        ContentDocumentLink cdl = new ContentDocumentLink();
                        cdl.ContentDocumentId = cv.ContentDocumentId;
                        cdl.LinkedEntityId = leadId;
                        cdl.ShareType = 'V';
                        cdl.Visibility = 'InternalUsers';
                        cdlList.add(cdl);
                    }
                    insert cdlList;
                    
                    System.debug('Successfully attached ' + cdlList.size() + ' file(s) to Lead ' + leadId);
                }
                
            } catch (Exception e) {
                System.debug('PatientFileDownloader failed for Lead ID ' + leadId + '. Error: ' + e.getMessage());
                System.debug('Stack trace: ' + e.getStackTraceString());
            }
        }
    }
    
    private class FileDownloadRequest {
        public String url;
        public String prefix;
        public Integer count;
        
        public FileDownloadRequest(String url, String prefix, Integer count) {
            this.url = url;
            this.prefix = prefix;
            this.count = count;
        }
    }

    private class FileToCreate {
        public Blob data;
        public String title;
        public String pathOnClient;
    }
}