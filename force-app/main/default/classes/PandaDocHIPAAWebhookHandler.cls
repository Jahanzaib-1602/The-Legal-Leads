@RestResource(urlMapping='/PandaDocHIPAAWebhook')
global with sharing class PandaDocHIPAAWebhookHandler {

    @HttpPost
    global static void handleWebhook() {
        RestRequest req = RestContext.request;
        String body = req.requestBody.toString();
        System.debug('Webhook Payload: ' + body);

        try {
            List<Object> payloadList = (List<Object>) JSON.deserializeUntyped(body);
            if (payloadList.isEmpty()) {
                System.debug('Payload list is empty');
                logWebhook('PandaDoc HIPAA Webhook', null, body, 'FAILED', 'Empty payload');
                return;
            }

            Map<String, Object> payload = (Map<String, Object>) payloadList[0];
            String eventType = (String) payload.get('event');
            Map<String, Object> data = (Map<String, Object>) payload.get('data');
            String docId = (String) data.get('id');
            String docName = (String) data.get('name');

            System.debug('Event: ' + eventType);
            System.debug('Doc ID: ' + docId);
            System.debug('Doc Name: ' + docName);

            // Check completion
            if (((String) data.get('status') == 'document.completed') || eventType == 'document.completed' || eventType == 'recipient_completed') {
                Http http = new Http();

                // Download main PDF
                HttpRequest initialReq = new HttpRequest();
                initialReq.setEndpoint('https://api.pandadoc.com/public/v1/documents/' + docId + '/download');
                initialReq.setMethod('GET');
                initialReq.setHeader('Authorization', 'API-Key 0e884b62f6436213bbd6972c39666baa5d108769');

                HttpResponse initialRes;
                try {
                    initialRes = http.send(initialReq);
                } catch (Exception ex) {
                    System.debug('Initial request failed: ' + ex.getMessage());
                    logWebhook('PandaDoc HIPAA Webhook', eventType, body, 'FAILED', 'Initial request failed: ' + ex.getMessage());
                    return;
                }

                if (initialRes.getStatusCode() == 302) {
                    String redirectUrl = initialRes.getHeader('Location');
                    if (redirectUrl != null) {
                        HttpRequest finalReq = new HttpRequest();
                        finalReq.setEndpoint(redirectUrl);
                        finalReq.setMethod('GET');

                        try {
                            HttpResponse finalRes = http.send(finalReq);
                            if (finalRes.getStatusCode() == 200) {
                                System.debug('Download content type: ' + finalRes.getHeader('Content-Type'));
                                
                                Blob pdfBlob = finalRes.getBodyAsBlob();
                                System.enqueueJob(new PandaDocAttachPdfQueueable(docId, null, pdfBlob, 0, false));
                                logWebhook('PandaDoc HIPAA Webhook', eventType, body, 'SUCCESS', 'PDF attached to lead');
                            } else {
                                logWebhook('PandaDoc HIPAA Webhook', eventType, body, 'FAILED', 'Final request failed. Status: ' + finalRes.getStatusCode());
                            }
                        } catch (Exception ex) {
                            logWebhook('PandaDoc HIPAA Webhook', eventType, body, 'FAILED', 'Final request failed: ' + ex.getMessage());
                        }
                    } else {
                        logWebhook('PandaDoc HIPAA Webhook', eventType, body, 'FAILED', 'Redirect URL null');
                    }

                } else if (initialRes.getStatusCode() == 200) {
                    System.debug('Download content type: ' + initialRes.getHeader('Content-Type'));
                    
                    Blob pdfBlob = initialRes.getBodyAsBlob();
                    System.enqueueJob(new PandaDocAttachPdfQueueable(docId, null, pdfBlob, 0, false));
                    logWebhook('PandaDoc HIPAA Webhook', eventType, body, 'SUCCESS', 'PDF attached directly from initial request');
                } else {
                    logWebhook('PandaDoc HIPAA Webhook', eventType, body, 'FAILED', 'Unexpected status: ' + initialRes.getStatusCode());
                }

                // Safely fetch extra attachments in a separate queueable
                System.enqueueJob(new PandaDocFetchExtraAttachmentsQueueable(docId, eventType, body));
            }

        } catch (Exception e) {
            System.debug('Webhook handler exception: ' + e.getMessage());
            logWebhook('PandaDoc HIPAA Webhook', null, body, 'FAILED', e.getMessage());
        }
    }

    // Queueable for attaching PDFs (main and extra attachments)
    public class PandaDocAttachPdfQueueable implements Queueable, Database.AllowsCallouts {
        private String docId;
        private String docName;
        private Blob pdfBlob;
        private Integer attempts;
        private Boolean useCustomName;

        public PandaDocAttachPdfQueueable(String docId, String docName, Blob pdfBlob, Integer attempts, Boolean useCustomName) {
            this.docId = docId;
            this.docName = docName;
            this.pdfBlob = pdfBlob;
            this.attempts = (attempts == null) ? 0 : attempts;
            this.useCustomName = (useCustomName == null) ? false : useCustomName;
        }

        public void execute(QueueableContext context) {
            try {
                // 1. Find lead
                //Lead matchedLead;
                List<Lead> leads = [
                    //SELECT Id, FirstName, LastName
                    SELECT Id, FirstName, LastName, Date_Deceased__c, Calling_for_yourself_or_someone_else__c,
                    PandaDoc_HIPAA_ID__c, PandaDoc_CMD_HIPAA_Id__c, PandaDoc_Questionnaire_ID__c // For all three types of PandaDocs
                    FROM Lead
                    //WHERE PandaDoc_HIPAA_ID__c = :docId
                    WHERE PandaDoc_HIPAA_ID__c = :docId
                       OR PandaDoc_CMD_HIPAA_Id__c = :docId
                       OR PandaDoc_Questionnaire_ID__c = :docId
                    LIMIT 1
                ];
                
                /*
                if (!leads.isEmpty()) matchedLead = leads[0];

                if (matchedLead != null) {
                    ContentVersion cv = new ContentVersion();
                    
                    // Title logic
                    if (useCustomName) {
                        cv.Title = docName; // For extra attachments
                    } else {
                        cv.Title = 'Patient Authorization Form - ' + matchedLead.FirstName + ' ' + matchedLead.LastName + '.pdf'; // Main PDF
                    }

                    cv.PathOnClient = cv.Title;
                    cv.VersionData = pdfBlob;
                    cv.FirstPublishLocationId = matchedLead.Id;
                    insert cv;
				*/
                if (!leads.isEmpty()) {
                    Lead matchedLead = leads[0];
                    String docTitle;

                    if (docId.equals(matchedLead.PandaDoc_HIPAA_ID__c)) {
                        docTitle = 'Patient Authorization Form - ' + matchedLead.FirstName + ' ' + matchedLead.LastName + '.pdf';
                    } else if (docId.equals(matchedLead.PandaDoc_CMD_HIPAA_Id__c)) {
                        //docTitle = 'HIPAA (C) - ' + matchedLead.FirstName + ' ' + matchedLead.LastName + '.pdf';
                        // Check for OBO conditions
                            String callingFor = matchedLead.Calling_for_yourself_or_someone_else__c != null ? matchedLead.Calling_for_yourself_or_someone_else__c.toLowerCase() : '';
                            if (!String.isBlank(matchedLead.Date_Deceased__c) || callingFor == 'someone else' || callingFor == 'loved one') {
                                docTitle = 'OBO HIPAA and Questionnaire (C) - ' + matchedLead.FirstName + ' ' + matchedLead.LastName + '.pdf';
                            } else {
                                docTitle = 'HIPAA and Questionnaire (C) - ' + matchedLead.FirstName + ' ' + matchedLead.LastName + '.pdf';
                            }
                    } else if (docId.equals(matchedLead.PandaDoc_Questionnaire_ID__c)) {
                        docTitle = 'Patient Questionnaire (C) - ' + matchedLead.FirstName + ' ' + matchedLead.LastName + '.pdf';
                    } else {
                        docTitle = 'Signed Document - ' + matchedLead.FirstName + ' ' + matchedLead.LastName + '.pdf'; // Fallback name
                    }

                    ContentVersion cv = new ContentVersion();
                    cv.Title = docTitle;
                    cv.PathOnClient = cv.Title;
                    cv.VersionData = pdfBlob;
                    cv.FirstPublishLocationId = matchedLead.Id;
                    insert cv;
                

                    // Publish Platform Event for ANY HIPAA document (old or new).
                    if (docId.equals(matchedLead.PandaDoc_CMD_HIPAA_Id__c) || docId.equals(matchedLead.PandaDoc_HIPAA_ID__c)) {
                        publishPlatformEvent(matchedLead.Id);
                    }
                    
                
                    
                /*
                    // ===== START: PUBLISH PLATFORM EVENT AFTER SUCCESSFUL INSERT =====
                
                // Only publish the event for the main document, not the extra attachments.
                if (!useCustomName) {
                    HIPAA_Document_Signed__e event = new HIPAA_Document_Signed__e(
                        LeadId__c = matchedLead.Id 
                    );
                    
                    Database.SaveResult sr = EventBus.publish(event);

                    if (sr.isSuccess()) {
                        System.debug('Successfully published HIPAA_Document_Signed__e event for Lead ID: ' + matchedLead.Id);
                    } else {
                        // Log errors if publishing fails
                        for (Database.Error err : sr.getErrors()) {
                            System.debug('Error publishing HIPAA event: ' + err.getStatusCode() + ' - ' + err.getMessage());
                        }
                    }
                }

                // ===== END: PUBLISH PLATFORM EVENT ===============================
                */ 
                    

                    Api_Log__c log = new Api_Log__c(
                        DateTime__c = System.now(),
                        Endpoint__c = 'PandaDoc HIPAA Webhook',
                        Method_Type__c = 'ATTACH',
                        Body__c = 'PDF attached for ' + matchedLead.Id,
                        Response_Body__c = 'Success',
                        Response_Code__c = 'SUCCESS'
                    );
                    insert log;
                    return;
                }

                // Retry if lead not found
                if (attempts < 5) {
                    System.enqueueJob(new PandaDocAttachPdfQueueable(docId, docName, pdfBlob, attempts + 1, useCustomName));
                } else {
                    Api_Log__c log = new Api_Log__c(
                        DateTime__c = System.now(),
                        Endpoint__c = 'PandaDoc HIPAA Webhook',
                        Method_Type__c = 'ATTACH',
                        Body__c = 'Lead not found after retries for docId ' + docId,
                        Response_Body__c = 'Failure',
                        Response_Code__c = 'FAILED'
                    );
                    insert log;
                }

            } catch (Exception ex) {
                Api_Log__c log = new Api_Log__c(
                    DateTime__c = System.now(),
                    Endpoint__c = 'PandaDoc HIPAA Webhook',
                    Method_Type__c = 'ATTACH',
                    Body__c = 'Error: ' + ex.getMessage(),
                    Response_Body__c = ex.getStackTraceString(),
                    Response_Code__c = 'ERROR'
                );
                insert log;
            }
            
        }
            
            private void publishPlatformEvent(String leadId) {
            HIPAA_Document_Signed__e event = new HIPAA_Document_Signed__e(LeadId__c = leadId);
            Database.SaveResult sr = EventBus.publish(event);
            if (!sr.isSuccess()) {
                for(Database.Error err : sr.getErrors()) {
                    System.debug('Error publishing platform event: ' + err.getMessage());
                }
            }
        }
    }

    // Queueable for safely fetching extra attachments
    public class PandaDocFetchExtraAttachmentsQueueable implements Queueable, Database.AllowsCallouts {
        private String docId;
        private String eventType;
        private String payload;

        public PandaDocFetchExtraAttachmentsQueueable(String docId, String eventType, String payload) {
            this.docId = docId;
            this.eventType = eventType;
            this.payload = payload;
        }

        public void execute(QueueableContext context) {
            Http http = new Http();
            try {
                HttpRequest detailsReq = new HttpRequest();
                detailsReq.setEndpoint('https://api.pandadoc.com/public/v1/documents/' + docId + '/details');
                detailsReq.setMethod('GET');
                detailsReq.setHeader('Authorization', 'API-Key 0e884b62f6436213bbd6972c39666baa5d108769');
                HttpResponse detailsRes = http.send(detailsReq);

                if (detailsRes.getStatusCode() != 200) {
                    PandaDocHIPAAWebhookHandler.logWebhook(
                        'PandaDoc HIPAA Webhook - Extra Attachments', 
                        eventType, 
                        payload, 
                        'FAILED', 
                        'Failed to fetch document details: ' + detailsRes.getStatusCode()
                    );
                    return;
                }

                Map<String,Object> detailsMap = (Map<String,Object>) JSON.deserializeUntyped(detailsRes.getBody());
                if (!detailsMap.containsKey('fields')) {
                    PandaDocHIPAAWebhookHandler.logWebhook(
                        'PandaDoc HIPAA Webhook - Extra Attachments',
                        eventType,
                        payload,
                        'INFO',
                        'No fields found in document details'
                    );
                    return;
                }

                List<Object> fieldsList = (List<Object>) detailsMap.get('fields');
                for (Object f : fieldsList) {
                    if (!(f instanceof Map<String,Object>)) continue;
                    Map<String,Object> field = (Map<String,Object>) f;
                    if (!field.containsKey('value')) continue;
                    Map<String,Object> valueMap = (Map<String,Object>) field.get('value');
                    if (!valueMap.containsKey('url')) continue;

                    String fileUrl  = (String) valueMap.get('url');
                    String fileName = (String) valueMap.get('name');

                    if (fileUrl != null) {
                        try {
                            HttpRequest attReq = new HttpRequest();
                            attReq.setEndpoint(fileUrl);
                            attReq.setMethod('GET');
                            attReq.setHeader('Authorization', 'API-Key 0e884b62f6436213bbd6972c39666baa5d108769');
                            HttpResponse attRes = http.send(attReq);

                            if (attRes.getStatusCode() == 200) {
                                Blob fileBlob = attRes.getBodyAsBlob();

                                // Find lead and generate custom name for extra attachment
                                Lead matchedLead;
                                List<Lead> leads = [SELECT Id FROM Lead WHERE PandaDoc_HIPAA_ID__c = :docId LIMIT 1];
                                if (!leads.isEmpty()) {
                                    matchedLead = leads[0];
                                    String sfId15Right = String.valueOf(matchedLead.Id).substring(String.valueOf(matchedLead.Id).length() - 15);
                                    String extraFileName = sfId15Right + ' - Medical Proof.pdf';

                                    // Enqueue with custom name
                                    System.enqueueJob(new PandaDocAttachPdfQueueable(docId, extraFileName, fileBlob, 0, true));

                                    PandaDocHIPAAWebhookHandler.logWebhook(
                                        'PandaDoc HIPAA Webhook - Extra Attachments',
                                        eventType,
                                        payload,
                                        'SUCCESS',
                                        'Extra attachment ' + fileName + ' enqueued'
                                    );
                                }
                            } else {
                                PandaDocHIPAAWebhookHandler.logWebhook(
                                    'PandaDoc HIPAA Webhook - Extra Attachments',
                                    eventType,
                                    payload,
                                    'FAILED',
                                    'Failed to download attachment ' + fileName + '. Status: ' + attRes.getStatusCode()
                                );
                            }

                        } catch (Exception ex) {
                            PandaDocHIPAAWebhookHandler.logWebhook(
                                'PandaDoc HIPAA Webhook - Extra Attachments',
                                eventType,
                                payload,
                                'ERROR',
                                'Exception downloading attachment ' + fileName + ': ' + ex.getMessage()
                            );
                        }
                    }
                }

            } catch (Exception ex) {
                PandaDocHIPAAWebhookHandler.logWebhook(
                    'PandaDoc HIPAA Webhook - Extra Attachments',
                    eventType,
                    payload,
                    'ERROR',
                    'Exception fetching extra attachments: ' + ex.getMessage()
                );
            }
        }
    }

    @TestVisible
    private static void logWebhook(String source, String eventType, String payload, String status, String message) {
        Api_Log__c log = new Api_Log__c(
            DateTime__c = System.now(),
            Endpoint__c = source,
            Method_Type__c = 'POST',
            Body__c = payload,
            Response_Body__c = message,
            Response_Code__c = status
        );
        insert log;
    }
}