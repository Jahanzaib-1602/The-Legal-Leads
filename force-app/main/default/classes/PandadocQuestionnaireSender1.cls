public with sharing class PandadocQuestionnaireSender1 {
    
    private static final String PANDADOC_ENDPOINT = 'https://api.pandadoc.com/public/v1/documents';
    private static final String PANDADOC_API_KEY = Label.PandaDoc_API_KEY;
    private static final String SMS_ENDPOINT = 'https://api.messagemedia.com/v1/messages';
    private static final String SMS_AUTH_KEY = '8VAsRCJ9LvAPEsf07mAw';
    private static final String SMS_AUTH_SECRET = 'FGKNbnxUHly6OxOXPIAKojNZOiAxZy';
    
    // Template UUIDs for the combined document
    private static final String STANDARD_TEMPLATE = 'C5FGiM8WomXiyAwWgrfZm8'; // Non-OBO
    private static final String OBO_TEMPLATE = 'Pa98nNrxJ5dooWFAADj3mB'; // OBO/Deceased
    
    public class PandaDocResponse {
        @AuraEnabled public String documentId;
        @AuraEnabled public String status;
        @AuraEnabled public String error;
        @AuraEnabled public String message;
    }
    
    // ===================================================
    // PUBLIC METHODS - Send to Primary Email + SMS
    // ===================================================
    @AuraEnabled
    public static PandaDocResponse sendToPrimary(String leadId) {
        return sendCombinedDocument(leadId, true);
    }
    
    // ===================================================
    // PUBLIC METHODS - Send to Secondary Email + SMS
    // ===================================================
    @AuraEnabled
    public static PandaDocResponse sendToSecondary(String leadId) {
        return sendCombinedDocument(leadId, false);
    }
    
    // ===================================================
    // UNIFIED METHOD - Creates Document + Sends Email + Sends SMS
    // ===================================================
    private static PandaDocResponse sendCombinedDocument(String leadId, Boolean usePrimary) {
        String methodName = usePrimary ? 'sendToPrimary' : 'sendToSecondary';
        System.debug('[' + methodName + '] START for LeadId=' + leadId);
        PandaDocResponse result = new PandaDocResponse();
        
        try {
            // Query Lead record with all necessary fields
            Lead leadRecord = [
                SELECT Id, FirstName, LastName, Email, Phone, Alternative_Contact_Email__c, 
                MobilePhone, Birth_Date__c, Street__c, City__c, State__c, Zip_Code__c,
                vis_first_name__c, vis_last_name__c, vis_date_of_birth__c, 
                SMS_Text_Phone__c, SMS_Text_Mobile_Phone__c,
                Calling_for_yourself_or_someone_else__c, Date_Deceased__c, 
                Name_of_Claimant__c, Relationship_to_that_person__c,
                PandaDoc_CMD_HIPAA_Id__c, PandaDoc_CMD_HIPAA_URL__c,PandaDoc_CMD_Expiry__c
                FROM Lead
                WHERE Id = :leadId
                LIMIT 1
            ];
            
            // Determine which email and phone to use
            String recipientEmail = usePrimary ? leadRecord.Email : leadRecord.Alternative_Contact_Email__c;
            String smsPhone = usePrimary ? leadRecord.SMS_Text_Phone__c : leadRecord.SMS_Text_Mobile_Phone__c;
            String emailType = usePrimary ? 'Primary Email' : 'Secondary Email';
            String smsType = usePrimary ? 'Primary Phone' : 'Secondary Phone';
            
            // Validation
            if (String.isBlank(recipientEmail)) {
                result.error = 'Lead must have a valid ' + emailType + '.';
                return result;
            }
            if (String.isBlank(leadRecord.FirstName) || String.isBlank(leadRecord.LastName)) {
                result.error = 'Lead must have valid first and last name.';
                return result;
            }
            if (String.isBlank(smsPhone)) {
                result.error = 'Lead must have a valid ' + smsType + ' for SMS.';
                return result;
            }
            
            // Determine template based on OBO logic
            String templateId = STANDARD_TEMPLATE;
            String pandaDocBirthDate = leadRecord.Birth_Date__c;
            
            if (!String.isBlank(leadRecord.Date_Deceased__c)) {
                templateId = OBO_TEMPLATE;
                pandaDocBirthDate = leadRecord.vis_date_of_birth__c;
            } else if (!String.isBlank(leadRecord.Calling_for_yourself_or_someone_else__c)) {
                String callingFor = leadRecord.Calling_for_yourself_or_someone_else__c.toLowerCase();
                if (callingFor == 'someone else' || callingFor == 'loved one') {
                    templateId = OBO_TEMPLATE;
                    pandaDocBirthDate = leadRecord.vis_date_of_birth__c;
                }
            }
            
            System.debug('[' + methodName + '] Creating new document with template: ' + templateId);
            
            // Build PandaDoc payload
            Map<String, Object> payload = new Map<String, Object>{
                'name' => 'HIPAA and Questionnaire (C) - ' + leadRecord.FirstName + ' ' + leadRecord.LastName,
                    'template_uuid' => templateId,
                    'recipients' => new List<Object>{
                        new Map<String, Object>{
                            'email' => recipientEmail,
                                'first_name' => leadRecord.FirstName,
                                'last_name' => leadRecord.LastName,
                                'role' => 'Client'
                                }
                    },
                        'tokens' => new List<Object>{
                            new Map<String, Object>{ 'name' => 'FirstName', 'value' => leadRecord.FirstName },
                                new Map<String, Object>{ 'name' => 'LastName', 'value' => leadRecord.LastName },
                                    new Map<String, Object>{ 'name' => 'Phone', 'value' => leadRecord.Phone },
                                        new Map<String, Object>{ 'name' => 'Lead.DateSentContract', 'value' => String.valueOf(Date.today()) },
                                            new Map<String, Object>{ 'name' => 'Lead.BirthDate', 'value' => pandaDocBirthDate },
                                                new Map<String, Object>{ 'name' => 'Lead.NameofClaimant', 'value' => leadRecord.Name_of_Claimant__c },
                                                    new Map<String, Object>{ 'name' => 'Lead.RelationshipToTheDeceased', 'value' => leadRecord.Relationship_to_that_person__c },
                                                        new Map<String, Object>{ 'name' => 'Lead.Email', 'value' => leadRecord.Email },
                                                            new Map<String, Object>{ 'name' => 'Lead.Phone', 'value' => leadRecord.Phone },
                                                                new Map<String, Object>{ 'name' => 'Lead.Street', 'value' => leadRecord.Street__c },
                                                                    new Map<String, Object>{ 'name' => 'Lead.City', 'value' => leadRecord.City__c },
                                                                        new Map<String, Object>{ 'name' => 'Lead.State', 'value' => leadRecord.State__c },
                                                                            new Map<String, Object>{ 'name' => 'Lead.ZipCode', 'value' => leadRecord.Zip_Code__c }
                        },
                            'send_email' => true
                            };
                                Boolean createNew = true;
            Http http = new Http();
            // reuse existing document
            if (!String.isBlank(leadRecord.PandaDoc_CMD_HIPAA_ID__c) && leadRecord.PandaDoc_CMD_Expiry__c != null) {
                if (System.now() < leadRecord.PandaDoc_CMD_Expiry__c) {
                    createNew = false;
                    System.debug('[' + methodName + '] Reusing existing doc. Sending reminder...');
                    
                    // Fetch document details
                    HttpRequest detailsReq = new HttpRequest();
                    detailsReq.setEndpoint(PANDADOC_ENDPOINT + '/' + leadRecord.PandaDoc_CMD_HIPAA_ID__c + '/details');
                    detailsReq.setMethod('GET');
                    detailsReq.setHeader('Authorization', PANDADOC_API_KEY);
                    HttpResponse detailsRes = http.send(detailsReq);
                    
                    if (detailsRes.getStatusCode() == 200) {
                        Map<String,Object> detailsMap = (Map<String,Object>) JSON.deserializeUntyped(detailsRes.getBody());
                        List<Object> recipients = (List<Object>) detailsMap.get('recipients');
                        
                        if (!recipients.isEmpty()) {
                            Map<String,Object> recipient = (Map<String,Object>) recipients[0];
                            String recipientId = (String) recipient.get('id');
                            
                            // Send reminder
                            Map<String,Object> deliveryMethods = new Map<String,Object>{'email' => true,'sms' => false};
                                
                                Map<String,Object> reminder = new Map<String,Object>{
                                    'recipient_id' => recipientId,
                                        'delivery_methods' => deliveryMethods,
                                        'message' => 'Please sign your Patient Authorization Form.'
                                        };
                                            
                                            Map<String,Object> bodyMap = new Map<String,Object>{ 'reminders' => new List<Object>{reminder} };
                                                
                                                HttpRequest sendReq = new HttpRequest();
                            sendReq.setEndpoint(PANDADOC_ENDPOINT + '/' + leadRecord.PandaDoc_CMD_HIPAA_ID__c + '/send-reminder');
                            sendReq.setTimeout(60000);
                            sendReq.setMethod('POST');
                            sendReq.setHeader('Authorization', PANDADOC_API_KEY);
                            sendReq.setHeader('Content-Type', 'application/json');
                            sendReq.setBody(JSON.serialize(bodyMap));
                            
                            HttpResponse sendRes = http.send(sendReq);
                            System.debug('[' + methodName + '] Send reminder response: Status=' + sendRes.getStatusCode() + ' Body=' + sendRes.getBody());
                            
                            if (sendRes.getStatusCode() == 200 || sendRes.getStatusCode() == 201 || sendRes.getStatusCode() == 202) {
                                String signingUrl = (String) recipient.get('shared_link');
                                String expiry = (String) detailsMap.get('expiration_date');
                                
                                leadRecord.PandaDoc_CMD_HIPAA_URL__c = signingUrl;
                                leadRecord.PandaDoc_CMD_Expiry__c = (expiry != null ? Datetime.valueOfGmt(expiry.replace('T',' ').replace('Z','')) : null);
                                update leadRecord;
                                
                                result.documentId = leadRecord.PandaDoc_CMD_HIPAA_ID__c;
                                String emailType1 = usePrimary ? '' : ' to Secondary Email';
                                result.status = 'Reused existing document and reminder sent' + emailType1 + ' successfully.';
                                return result;
                            } else {
                                String emailType2 = usePrimary ? '' : ' to Secondary Email';
                                result.error = 'Failed to send reminder' + emailType2 + '. Response: ' + sendRes.getBody();
                                return result;
                            }
                        } else {
                            result.error = 'No recipients found on existing document.';
                            return result;
                        }
                    } else {
                        result.error = 'Failed to fetch document details for reminder. Response: ' + detailsRes.getBody();
                        return result;
                    }
                }
            }
            
            
            // Step 1: Create Document
            if(createNew){
                HttpRequest createReq = new HttpRequest();
                createReq.setEndpoint(PANDADOC_ENDPOINT);
                createReq.setTimeout(60000);
                createReq.setMethod('POST');
                createReq.setHeader('Content-Type', 'application/json');
                createReq.setHeader('Authorization', PANDADOC_API_KEY);
                createReq.setBody(JSON.serialize(payload));
                HttpResponse createRes = http.send(createReq);
                
                System.debug('[' + methodName + '] Create response: Status=' + createRes.getStatusCode() + ' Body=' + createRes.getBody());
                
                if (createRes.getStatusCode() == 200 || createRes.getStatusCode() == 201) {
                    Map<String, Object> responseMap = (Map<String, Object>) JSON.deserializeUntyped(createRes.getBody());
                    String documentId = (String) responseMap.get('id');
                    
                    // Step 2: Poll until document is ready
                    Integer attempts = 0;
                    Boolean isReady = false;
                    while (attempts < 25 && !isReady) {
                        HttpRequest statusReq = new HttpRequest();
                        statusReq.setEndpoint(PANDADOC_ENDPOINT + '/' + documentId);
                        statusReq.setMethod('GET');
                        statusReq.setHeader('Authorization', PANDADOC_API_KEY);
                        HttpResponse statusRes = http.send(statusReq);
                        
                        if (statusRes.getStatusCode() == 200) {
                            Map<String, Object> statusMap = (Map<String, Object>) JSON.deserializeUntyped(statusRes.getBody());
                            String docStatus = (String) statusMap.get('status');
                            if (docStatus == 'document.draft') {
                                isReady = true;
                            }
                        }
                        attempts++;
                    }
                    
                    if (!isReady) {
                        result.error = 'Document was not ready after 25 attempts.';
                        return result;
                    }
                    
                    // Step 3: Send the document (triggers email)
                    HttpRequest sendReq = new HttpRequest();
                    sendReq.setEndpoint(PANDADOC_ENDPOINT + '/' + documentId + '/send');
                    sendReq.setTimeout(60000);
                    sendReq.setMethod('POST');
                    sendReq.setHeader('Authorization', PANDADOC_API_KEY);
                    sendReq.setHeader('Content-Type', 'application/json');
                    sendReq.setBody('{"message": "Please sign your HIPAA and Questionnaire (C) form."}');
                    HttpResponse sendRes = http.send(sendReq);
                    
                    System.debug('[' + methodName + '] Send response: Status=' + sendRes.getStatusCode());
                    
                    if (sendRes.getStatusCode() != 200 && sendRes.getStatusCode() != 201) {
                        result.error = 'Error sending document: ' + sendRes.getBody();
                        return result;
                    }
                    // Step 4: Fetch signing URL
                    HttpRequest detailsReq = new HttpRequest();
                    detailsReq.setEndpoint(PANDADOC_ENDPOINT + '/' + documentId + '/details');
                    detailsReq.setMethod('GET');
                    detailsReq.setHeader('Authorization', PANDADOC_API_KEY);
                    HttpResponse detailsRes = http.send(detailsReq);
                    
                    String signingUrl = null;
                    Datetime expiryDt = null;
                    if (detailsRes.getStatusCode() == 200) {
                        Map<String, Object> detailsMap = (Map<String, Object>) JSON.deserializeUntyped(detailsRes.getBody());
                        List<Object> recipients = (List<Object>) detailsMap.get('recipients');
                        if (!recipients.isEmpty()) {
                            signingUrl = (String)((Map<String, Object>)recipients[0]).get('shared_link');
                        }
                        String expiry = (String) detailsMap.get('expiration_date');
                        expiryDt = (expiry != null ? Datetime.valueOfGmt(expiry.replace('T',' ').replace('Z','')) : null);
                    }
                    
                    if (String.isBlank(signingUrl)) {
                        result.error = 'Could not retrieve signing URL from PandaDoc.';
                        return result;
                    }
                    
                    // Step 5: Send SMS
                    String smsResult = sendSMS(leadRecord.FirstName, signingUrl, smsPhone);
                    
                    // Step 6: Update Lead record (After sending sms to avoid DML Errors)
                    leadRecord.PandaDoc_CMD_HIPAA_Id__c = documentId;
                    leadRecord.PandaDoc_CMD_HIPAA_URL__c = signingUrl;
                    leadRecord.PandaDoc_CMD_Expiry__c = expiryDt;
                    update leadRecord;
                    
                    
                    
                    if (smsResult.startsWith('Error') || smsResult.startsWith('Exception')) {
                        result.documentId = documentId;
                        result.status = 'Document sent via email successfully, but SMS failed: ' + smsResult;
                        result.error = smsResult;
                    } else {
                        result.documentId = documentId;
                        result.status = 'Document sent successfully via ' + emailType + ' and SMS to ' + smsType + '.';
                    }
                    
                } else {
                    result.error = 'Error creating document: ' + createRes.getBody();
                }
            }
            
            
        } catch (Exception e) {
            result.error = 'Exception: ' + e.getTypeName() + ': ' + e.getMessage();
            System.debug('[' + methodName + '] EXCEPTION: ' + e.getStackTraceString());
        }
        
        System.debug('[' + methodName + '] END. Result=' + JSON.serialize(result));
        return result;
    }
    
    // ===================================================
    // HELPER METHOD - Send SMS
    // ===================================================
    private static String sendSMS(String firstName, String signingUrl, String phoneNumber) {
        try {
            if (String.isBlank(phoneNumber)) {
                return 'Error: No phone number provided.';
            }
            
            HttpRequest req = new HttpRequest();
            req.setEndpoint(SMS_ENDPOINT);
            req.setMethod('POST');
            req.setTimeout(60000);
            
            String auth = SMS_AUTH_KEY + ':' + SMS_AUTH_SECRET;
            Blob authBlob = Blob.valueOf(auth);
            String authHeader = 'Basic ' + EncodingUtil.base64Encode(authBlob);
            req.setHeader('Authorization', authHeader);
            req.setHeader('Content-Type', 'application/json');
            req.setHeader('Accept', 'application/json');
            
            String messageContent = 'Hello ' + firstName + ', please find your HIPAA and Questionnaire (C) Form here: ' + signingUrl;
            
            Map<String, Object> smsBody = new Map<String, Object>{
                'messages' => new List<Object>{
                    new Map<String, Object>{
                        'content' => messageContent,
                            'destination_number' => phoneNumber,
                            'format' => 'SMS'
                            }
                }
            };
                
                req.setBody(JSON.serialize(smsBody));
            
            Http http = new Http();
            HttpResponse res = http.send(req);
            
            System.debug('[sendSMS] Response: Status=' + res.getStatusCode() + ' Body=' + res.getBody());
            
            if (res.getStatusCode() == 200 || res.getStatusCode() == 201 || res.getStatusCode() == 202) {
                return 'SMS sent successfully to ' + phoneNumber;
            } else {
                return 'Error: Failed to send SMS. Status: ' + res.getStatusCode() + ' Response: ' + res.getBody();
            }
            
        } catch (Exception e) {
            return 'Exception while sending SMS: ' + e.getMessage();
        }
    }
    
    
    
}