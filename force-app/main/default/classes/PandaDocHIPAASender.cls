public with sharing class PandaDocHIPAASender {

    private static final String PANDADOC_ENDPOINT = 'https://api.pandadoc.com/public/v1/documents';
    private static final String PANDADOC_API_KEY = Label.PandaDoc_API_KEY;
    //private static final String PANDADOC_API_KEY = 'API-Key 0e884b62f6436213bbd6972c39666baa5d108769';

    public class PandaDocResponse {
        @AuraEnabled public String documentId;
        @AuraEnabled public String status;
        @AuraEnabled public String error;
        @AuraEnabled public String message;
    }
    
    // ===================================================
    // PUBLIC EMAIL METHODS (Directly calling the unified method)
    // ===================================================
    
    @AuraEnabled
    public static PandaDocResponse sendHIPAADoc(String leadId) {
        return sendHIPAADocumentEmail(leadId, true); // true = primary email
    }
    
    @AuraEnabled
    public static PandaDocResponse sendHIPAADocToSecondary(String leadId) {
        return sendHIPAADocumentEmail(leadId, false); // false = secondary email
    }
    
    // ===================================================
    // UNIFIED EMAIL METHOD
    // ===================================================
    
    private static PandaDocResponse sendHIPAADocumentEmail(String leadId, Boolean usePrimaryEmail) {
        String methodName = usePrimaryEmail ? 'sendHIPAADoc' : 'sendHIPAADocToSecondary';
        System.debug('[' + methodName + '] START for LeadId=' + leadId);
        PandaDocResponse result = new PandaDocResponse();

        try {
            Lead leadRecord = [
                SELECT Id, FirstName, LastName, Email, Phone, Alternative_Contact_Email__c, Birth_Date__c, Street__c, City__c, State__c, Zip_Code__c,
                       vis_first_name__c, vis_last_name__c, vis_date_of_birth__c, vis_gender__c, vis_ssn__c, vis_zip_code_list__c,
                       PandaDoc_HIPAA_Id__c, PandaDoc_Signing_URL__c, PandaDoc_Expiry__c, Date_Sent_Contract__c, 
                Calling_for_yourself_or_someone_else__c, Date_Deceased__c, Name_of_Claimant__c, Relationship_to_that_person__c
                FROM Lead
                WHERE Id = :leadId
                LIMIT 1
            ];
            System.debug('[' + methodName + '] Loaded Lead: ' + leadRecord);

            // Get the appropriate email based on the flag
            String recipientEmail = usePrimaryEmail ? leadRecord.Email : leadRecord.Alternative_Contact_Email__c;
            String emailFieldName = usePrimaryEmail ? 'email' : 'Alternative Email';
            
            // Validation
            if (String.isBlank(recipientEmail)) {
                result.error = 'Lead must have a valid ' + emailFieldName + '.'; 
                return result;
            }
            if (String.isBlank(leadRecord.FirstName) || String.isBlank(leadRecord.LastName)) {
                result.error = 'Lead must have valid first and last name.'; 
                return result;
            }

            Http http = new Http();
            Boolean createNew = true;
            //Pandadoc Template Selection: Non OBO or OBO:
            String dynamicTemplateID = 'Ls7qnXMDcpL2XVEMACoLaj';
            
            if (!String.isBlank(leadRecord.Date_Deceased__c)) {
                dynamicTemplateID = 'rJXBKr5T3LC5WW9sSsW7FH';
            } else if (!String.isBlank(leadRecord.Calling_for_yourself_or_someone_else__c)) {
                String callingFor = leadRecord.Calling_for_yourself_or_someone_else__c.toLowerCase();
                if (callingFor == 'someone else' || callingFor == 'loved one') {
                    dynamicTemplateID = 'rJXBKr5T3LC5WW9sSsW7FH';
                }
            }
            //Pandadoc Birthdate decision field - Either Vis birth date for OBO Cases (or) Birth Date for Non OBO Cases
            String PandaDocBirthDate = leadRecord.Birth_Date__c;
            if (!String.isBlank(leadRecord.Calling_for_yourself_or_someone_else__c)) {
                if (leadRecord.Calling_for_yourself_or_someone_else__c.toLowerCase() == 'someone else' || 
                    leadRecord.Calling_for_yourself_or_someone_else__c.toLowerCase() == 'loved one') {
                        PandaDocBirthDate = leadRecord.vis_date_of_birth__c;
                    }
            }

            // =========================
            // Reuse Existing Document
            // =========================
            if (!String.isBlank(leadRecord.PandaDoc_HIPAA_Id__c) && leadRecord.PandaDoc_Expiry__c != null) {
                if (System.now() < leadRecord.PandaDoc_Expiry__c) {
                    createNew = false;
                    System.debug('[' + methodName + '] Reusing existing doc. Sending reminder...');

                    // Fetch document details
                    HttpRequest detailsReq = new HttpRequest();
                    detailsReq.setEndpoint(PANDADOC_ENDPOINT + '/' + leadRecord.PandaDoc_HIPAA_Id__c + '/details');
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
                            sendReq.setEndpoint(PANDADOC_ENDPOINT + '/' + leadRecord.PandaDoc_HIPAA_Id__c + '/send-reminder');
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

                                leadRecord.PandaDoc_Signing_URL__c = signingUrl;
                                leadRecord.PandaDoc_Expiry__c = (expiry != null ? Datetime.valueOfGmt(expiry.replace('T',' ').replace('Z','')) : null);
                                update leadRecord;

                                result.documentId = leadRecord.PandaDoc_HIPAA_Id__c;
                                String emailType = usePrimaryEmail ? '' : ' to Secondary Email';
                                result.status = 'Reused existing document and reminder sent' + emailType + ' successfully.';
                                return result;
                            } else {
                                String emailType = usePrimaryEmail ? '' : ' to Secondary Email';
                                result.error = 'Failed to send reminder' + emailType + '. Response: ' + sendRes.getBody();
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

            // =========================
            // Create New Document
            // =========================
            if (createNew) {
                System.debug('[' + methodName + '] Creating new document...');
                Map<String, Object> payload = new Map<String, Object>{
                    'name' => 'Patient Authorization Form - ' + leadRecord.FirstName + ' ' + leadRecord.LastName,
                    'template_uuid' => dynamicTemplateID,
                    'recipients' => new List<Object>{
                        new Map<String, Object>{
                            'email' => recipientEmail, // Uses the dynamic email
                            'first_name' => leadRecord.FirstName,
                            'last_name' => leadRecord.LastName,
                            'role' => 'Client'
                        }
                    },
                    'tokens' => new List<Object>{
                        //new Map<String, Object>{ 'name' => 'FirstName', 'value' => leadRecord.vis_first_name__c },
                        //new Map<String, Object>{ 'name' => 'LastName', 'value' => leadRecord.vis_last_name__c },
						new Map<String, Object>{ 'name' => 'FirstName', 'value' => leadRecord.FirstName },
                        new Map<String, Object>{ 'name' => 'LastName', 'value' => leadRecord.LastName },
                        new Map<String, Object>{ 'name' => 'Phone', 'value' => leadRecord.Phone },
                        new Map<String, Object>{ 'name' => 'Lead.DateSentContract', 'value' => String.valueOf(Date.today()) },
                        new Map<String, Object>{ 'name' => 'Lead.BirthDate', 'value' => PandaDocBirthDate },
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

                HttpRequest req = new HttpRequest();
                req.setEndpoint(PANDADOC_ENDPOINT);
                req.setTimeout(60000);
                req.setMethod('POST');
                req.setHeader('Content-Type', 'application/json');
                req.setHeader('Authorization', PANDADOC_API_KEY);
                req.setBody(JSON.serialize(payload));
                HttpResponse res = http.send(req);

                System.debug('[' + methodName + '] CreateDoc response: Status=' + res.getStatusCode() + ' Body=' + res.getBody());

                if (res.getStatusCode() == 200 || res.getStatusCode() == 201) {
                    Map<String, Object> responseMap = (Map<String, Object>) JSON.deserializeUntyped(res.getBody());
                    String documentId = (String) responseMap.get('id');
                    Integer attempts = 0; Boolean isReady = false;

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

                                HttpRequest sendReq = new HttpRequest();
                                sendReq.setEndpoint(PANDADOC_ENDPOINT + '/' + documentId + '/send');
                                //set Timeout of 60 Seconds
                                sendReq.setTimeout(60000);
                                sendReq.setMethod('POST');
                                sendReq.setHeader('Authorization', PANDADOC_API_KEY);
                                sendReq.setHeader('Content-Type', 'application/json');
                                sendReq.setBody('{"message": "Please sign your Patient Authorization Form."}');
                                HttpResponse sendRes = http.send(sendReq);

                                if (sendRes.getStatusCode() == 200 || sendRes.getStatusCode() == 201) {
                                    HttpRequest detailsReq2 = new HttpRequest();
                                    detailsReq2.setEndpoint(PANDADOC_ENDPOINT + '/' + documentId + '/details');
                                    detailsReq2.setMethod('GET');
                                    detailsReq2.setHeader('Authorization', PANDADOC_API_KEY);
                                    HttpResponse detailsRes2 = http.send(detailsReq2);

                                    String signingUrl = null; Datetime expiryDt = null;
                                    if (detailsRes2.getStatusCode() == 200) {
                                        Map<String, Object> detailsMap2 = (Map<String, Object>) JSON.deserializeUntyped(detailsRes2.getBody());
                                        List<Object> recipients = (List<Object>) detailsMap2.get('recipients');
                                        if (!recipients.isEmpty()) {
                                            Map<String, Object> recipient = (Map<String, Object>) recipients[0];
                                            signingUrl = (String) recipient.get('shared_link');
                                        }
                                        String expiry = (String) detailsMap2.get('expiration_date');
                                        expiryDt = (expiry != null ? Datetime.valueOfGmt(expiry.replace('T',' ').replace('Z','')) : null);
                                    }

                                    leadRecord.PandaDoc_HIPAA_Id__c = documentId;
                                    leadRecord.PandaDoc_Signing_URL__c = signingUrl;
                                    leadRecord.PandaDoc_Expiry__c = expiryDt;
                                    update leadRecord;

                                    result.documentId = documentId;
                                    result.status = 'Document created, sent, and details saved successfully.';
                                } else {
                                    result.error = 'Error sending document: ' + sendRes.getBody();
                                }
                            }
                        }
                        attempts++;
                    }
                    if (!isReady) {
                        result.error = 'Document was not ready after 25 attempts.';
                    }
                } else {
                    result.error = 'Error creating document: ' + res.getBody();
                }
            }
        } catch (Exception e) {
            result.error = 'Exception: ' + e.getMessage();
            System.debug('[' + methodName + '] EXCEPTION: ' + e.getMessage());
        }
        System.debug('[' + methodName + '] END. Result=' + JSON.serialize(result));
        return result;
    }
    
    // ===================================================
    // SMS methods for Primary Phone Number
    // ===================================================
    
    @AuraEnabled
    public static String sendSigningUrlViaSMS(String leadId) {
        System.debug('[sendSigningUrlViaSMS] START for LeadId=' + leadId);
        try {
            Lead leadRecord = [
                SELECT Id, Phone, PandaDoc_Signing_URL__c, FirstName, SMS_Text_Phone__c, PandaDoc_Expiry__c
                FROM Lead
                WHERE Id = :leadId
                LIMIT 1
            ];

            if (String.isBlank(leadRecord.Phone)) {
                return 'Error: Lead has no phone number.';
            }
            if (String.isBlank(leadRecord.PandaDoc_Signing_URL__c)) {
                return 'Error: Lead has no PandaDoc Signing URL stored.';
            }
            if (System.now() > leadRecord.PandaDoc_Expiry__c) {
                return 'Error: PandaDoc Signing URL has expired, please re-generate using Send Email Button!';
            }

            HttpRequest req = new HttpRequest();
            req.setEndpoint('https://api.messagemedia.com/v1/messages');
            req.setMethod('POST');

            String auth = '8VAsRCJ9LvAPEsf07mAw' + ':' + 'FGKNbnxUHly6OxOXPIAKojNZOiAxZy';
            Blob authBlob = Blob.valueOf(auth);
            String authHeader = 'Basic ' + EncodingUtil.base64Encode(authBlob);
            req.setHeader('Authorization', authHeader);
            req.setHeader('Content-Type', 'application/json');
            req.setHeader('Accept', 'application/json');

            String body = JSON.serialize(new Map<String, Object>{
                'messages' => new List<Object>{
                    new Map<String, Object>{
                        'content' => 'Hello ' + leadRecord.FirstName + ', please find your Patient Authorization Form here: ' + leadRecord.PandaDoc_Signing_URL__c,
                        'destination_number' => leadRecord.SMS_Text_Phone__c,
                        'format' => 'SMS'
                    }
                }
            });
            req.setBody(body);

            Http http = new Http();
            HttpResponse res = http.send(req);

            if (res.getStatusCode() == 200 || res.getStatusCode() == 201 || res.getStatusCode() == 202) {
                return 'SMS sent successfully to ' + leadRecord.SMS_Text_Phone__c;
            } else {
                return 'Failed to send SMS. Status: ' + res.getStatusCode() + ' Response: ' + res.getBody();
            }
        } catch (Exception e) {
            return 'Exception while sending SMS: ' + e.getMessage();
        }
    }
    
    // ===================================================
    // SMS methods for Secondary Phone Number 
    // ===================================================
    
    @AuraEnabled
    public static String sendSigningUrlViaSMSToSecondary(String leadId) {
        System.debug('[sendSigningUrlViaSMSToSecondary] START for LeadId=' + leadId);
        try {
            Lead leadRecord = [
                SELECT Id, Phone, MobilePhone, PandaDoc_Signing_URL__c, FirstName, SMS_Text_Phone__c, SMS_Text_Mobile_Phone__c, PandaDoc_Expiry__c
                FROM Lead
                WHERE Id = :leadId
                LIMIT 1
            ];

            if (String.isBlank(leadRecord.MobilePhone)) {
                return 'Error: Lead has no Secondary Phone Number.';
            }
            if (String.isBlank(leadRecord.PandaDoc_Signing_URL__c)) {
                return 'Error: Lead has no PandaDoc Signing URL stored.';
            }
            if (System.now() > leadRecord.PandaDoc_Expiry__c) {
                return 'Error: PandaDoc Signing URL has expired, please re-generate using Send Email Button!';
            }

            HttpRequest req = new HttpRequest();
            req.setEndpoint('https://api.messagemedia.com/v1/messages');
            req.setMethod('POST');

            String auth = '8VAsRCJ9LvAPEsf07mAw' + ':' + 'FGKNbnxUHly6OxOXPIAKojNZOiAxZy';
            Blob authBlob = Blob.valueOf(auth);
            String authHeader = 'Basic ' + EncodingUtil.base64Encode(authBlob);
            req.setHeader('Authorization', authHeader);
            req.setHeader('Content-Type', 'application/json');
            req.setHeader('Accept', 'application/json');

            String body = JSON.serialize(new Map<String, Object>{
                'messages' => new List<Object>{
                    new Map<String, Object>{
                        'content' => 'Hello ' + leadRecord.FirstName + ', please find your Patient Authorization Form here: ' + leadRecord.PandaDoc_Signing_URL__c,
                        'destination_number' => leadRecord.SMS_Text_Mobile_Phone__c,
                        'format' => 'SMS'
                    }
                }
            });
            req.setBody(body);

            Http http = new Http();
            HttpResponse res = http.send(req);

            if (res.getStatusCode() == 200 || res.getStatusCode() == 201 || res.getStatusCode() == 202) {
                return 'SMS sent successfully to Secondary Phone Number:' + leadRecord.SMS_Text_Mobile_Phone__c;
            } else {
                return 'Failed to send SMS to Secondary Phone Number. Status: ' + res.getStatusCode() + ' Response: ' + res.getBody();
            }
        } catch (Exception e) {
            return 'Exception while sending SMS to Secondary Phone Number: ' + e.getMessage();
        }
    }   
}