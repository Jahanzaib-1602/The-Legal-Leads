public with sharing class BroughtonPartnersPushPDF implements Queueable, Database.AllowsCallouts {
    // public class BroughtonPushParams {
    //     @InvocableVariable
    //     public Id clientId;
        
    //     @InvocableVariable
    //     public String bpId;
    // }
    
    private final Id recordId;
    private final String resId;
    public BroughtonPartnersPushPDF(Id recordId, String resId) {
        this.recordId = recordId;
        this.resId = resId;
    }

    public void execute(QueueableContext context) {
        pushPDF(recordId, resId);
    }

    // @InvocableMethod(Label='Broughton_Push_ID_PDF' description='This method will push the PDF to BP servers.')
    // public static void broughtonPushFile(List<BroughtonPushParams> paramsList) {
    //     for (BroughtonPushParams params : paramsList) {
    //         if (System.IsBatch() == false && System.isFuture() == false) {
    //             pushPDF(params.clientId, params.bpId);
    //         }
    //     }
    // }
   /**
    * This method will push the PDF to the Broughton Partners API
    * It required the record ID and the bpId to associate the PDF with the correct record
    * 
    * @param recordId - the record ID from salesforce record
    * @param bpId - the Broughton Partners ID generated during intake
    */
   public static void pushPDF(Id recordId, String bpId) {
        // PROD
        String endpoint = 'https://bp-contentversion-b37vel.8z2nrm.usa-e2.cloudhub.io/contentAttachment';
        //QA Link - testing
        // String endpoint = 'https://bp-contentversion-7jnuct.5sc6y6-4.usa-e2.cloudhub.io/contentAttachment';
        // QA Testing Token
        // String token = 'HmRcm9htaYzcco5HTPTL2S2DQUzYm5hn';
        String token = 'bTE4sx8bkQzeYLUVEYBNiYWG'; // INtake token
        String fileName;
        Blob pdfBlob;
    

        if(recordId == null || String.isEmpty(bpId)) {
            System.debug('Missing Client Record ID: ' + recordId + ' or Missing BP ID: ' + bpId);
            return;
        }
        // pull records from salesforce
        List<Client__c> clientRecords = [SELECT Id, PDF_Delivered__c FROM Client__c WHERE Id = :recordId];

        // Get files from ContentDocumentLink
        ContentDocument latestContentDocument = checkForDocumentLink(clientRecords[0].Id);
        Attachment latestAttachment = checkForAttachment(clientRecords[0].Id);
        // Flags to check if we have files and upload correct one
        Boolean hasAttachment = false;
        Boolean hasContentDocument = false;

        if(latestContentDocument == null && latestAttachment == null) {
            hasAttachment = false;
            hasContentDocument = false;
            System.debug('No files found for Client__c record with Id: ' + clientRecords[0].Id);
        } else if (latestContentDocument != null && latestAttachment != null) {
            hasAttachment = true;
            hasContentDocument = true;
            System.debug('Both files found for Client__c record with Id: ' + clientRecords[0].Id);
        } else if(latestContentDocument!= null && latestAttachment == null) {
            hasAttachment = false;
            hasContentDocument = true;
            System.debug('Latest ContentDocument found for Client__c record with Id: ' + clientRecords[0].Id);
            System.debug('Latest ContentDocument found: ' + latestContentDocument);
        } else if (latestContentDocument == null && latestAttachment != null) {
            hasAttachment = true;
            hasContentDocument = false;
            System.debug('Latest Attachment found for Client__c record with Id: ' + clientRecords[0].Id);
            System.debug('Latest Attachment found: ' + latestAttachment);
        }

        // check for true conditions
        if(hasAttachment) {
            // Build file and attach pdf and make resquest to send
            // update record to show that PDF has been delivered
            fileName = latestAttachment.Name;
            pdfBlob = latestAttachment.Body;
            System.debug('Name of File(Attachment): ' + fileName);
            System.debug('Blob(Attachment): ' + pdfBlob);
            makePostToBroughtonAPI(endpoint, bpId, token, fileName, pdfBlob);
            clientRecords[0].PDF_Delivered__c = true;
            update clientRecords;

        } else if (hasContentDocument) {
            // Build file and attach pdf and make resquest to send
            // update record to show that PDF has been delivered
            fileName = latestContentDocument.Title + '_' + String.valueOf(System.currentTimeMillis()) + '.pdf';
            pdfBlob = [SELECT VersionData FROM ContentVersion WHERE Id = :latestContentDocument.LatestPublishedVersionId].VersionData;
            System.debug('Name of File(ContentDocument): ' + fileName);
            System.debug('Blob(ContentDocument): ' + pdfBlob);
            makePostToBroughtonAPI(endpoint, bpId, token, fileName, pdfBlob);
            clientRecords[0].PDF_Delivered__c = true;
            update clientRecords;

        } else {
            // Need to add the logic for this
            // Assumption as of now is all new clients will come in with IDV and at least id file on their related docs
            System.debug('NO PDF - Generate id pdf');
        }
   }

   /**
    * Makes a a post request to our relay to generate a pdf from IDV
    * 
    * @param plaidID - the unique plaid id generated during intake
    * @return - the pdf blob
    */
   public static Blob generatePDF(String plaidID) {
       if(String.isEmpty(plaidID)) {
           return null;
       }

       String endpoint = 'https://api.expressmarketinginc.com/pdf_demo_plaid/?ID=' + EncodingUtil.urlEncode(plaidId, 'UTF-8');
       Http http = new Http();
       HttpRequest request = new HttpRequest();
       request.setEndpoint(endpoint);
       request.setMethod('GET');
       request.setHeader('Authorization', 'tll%testAlejandroMichael');

       try {
           HttpResponse response = http.send(request);
           if(response.getStatusCode() == 200) {
               Blob pdfBlob = response.getBodyAsBlob();
               return pdfBlob;
           } else {
               System.debug('Error: While generating PDF: ' + response.getBody());
               return null;
           }
       } catch(Exception e) {
           System.debug('Exception: While generating PDF: ' + e.getMessage());
           return null;
       }
   }

   /**
    * Makes the HTTP request
    * 
    */
//    @future(callout=true)
   public static void makePostToBroughtonAPI(String endpoint, String bpId, String token, String fileName, Blob pdfBlob) {
        // set headers and make the request
        Http http = new Http();
        HttpRequest request = new HttpRequest();
        request.setEndpoint(endpoint);
        request.setMethod('POST');
        request.setHeader('Content-Type', 'application/pdf');
        request.setHeader('bpId', bpId);
        request.setHeader('token', token);
        request.setHeader('fileName', fileName);
        request.setBodyAsBlob(pdfBlob);

        List<Api_Log__c> apiLogs = new List<Api_Log__c>();

        try {
            HttpResponse response = http.send(request);

            if(response.getStatusCode() == 200) {
                // Create api logs
                Api_Log__c apiLogSuccess = new Api_Log__c();
                //apiLogSuccess.Body__c = EncodingUtil.base64Encode(request.getBodyAsBlob());
                apiLogSuccess.Endpoint__c = endpoint;
                apiLogSuccess.Method_Type__c = 'POST';
                apiLogSuccess.Response_Code__c = String.valueOf(response.getStatusCode());
                apiLogSuccess.Response_Body__c = response.getBody();
                apiLogs.add(apiLogSuccess);

                System.debug('PDF successfully sent to BP: ' + response.getBody());
            } else {
                // Error Logging
                Api_Log__c apiLogError = new Api_Log__c();
                //apiLogError.Body__c = EncodingUtil.base64Encode(request.getBodyAsBlob());
                apiLogError.Endpoint__c = endpoint;
                apiLogError.Method_Type__c = 'POST';
                apiLogError.Response_Code__c = String.valueOf(response.getStatusCode());
                apiLogError.Response_Body__c = response.getBody();
                apiLogs.add(apiLogError);

                System.debug('Error: While sending PDF to BP: ' + response.getBody());
            }
        } catch(Exception e) {
            System.debug('Exception: While sending PDF to BP: ' + e.getMessage());
        }

        if (!apiLogs.isEmpty()) {
            insert apiLogs;
        }
   }

    /**
     * Helper functions to get either latest DocumentLink Or Attachment Link
     * 
     */
    public static ContentDocument checkForDocumentLink(Id clientId) {
        ContentDocument latestContentDocument;
        List<ContentDocumentLink> contentDocumentLinks = [SELECT ContentDocumentId FROM ContentDocumentLink WHERE LinkedEntityId=:clientId];

        if (!contentDocumentLinks.isEmpty()) {
            Set<Id> contentDocumentIds = new Set<Id>();
            for (ContentDocumentLink link : contentDocumentLinks) {
                contentDocumentIds.add(link.ContentDocumentId);
            }
            List<ContentDocument> contentDocuments = [SELECT Id, Title, LatestPublishedVersionId FROM ContentDocument WHERE Id IN :contentDocumentIds AND Title LIKE 'idv_%' ORDER BY CreatedDate DESC LIMIT 1];
            if (!contentDocuments.isEmpty()) {
                latestContentDocument = contentDocuments[0];
            }
        }

        return latestContentDocument;
    }

    public static Attachment checkForAttachment(Id clientId) {
        Attachment latestAttachment;
        
        List<Attachment> attachments = [SELECT Id, Name, Body FROM Attachment WHERE ParentId=:clientId AND Name LIKE 'idv_%' ORDER BY CreatedDate DESC LIMIT 1];
        
        if(!attachments.isEmpty()) {
            latestAttachment = attachments[0];
        }
        
        return latestAttachment;
    }
}