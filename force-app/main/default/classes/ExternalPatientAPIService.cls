public with sharing class ExternalPatientAPIService {

    private static final String CLIENT_ID = 'b1ce5401-4599-4c0a-aa3a-4073d0adedef';
    @TestVisible
    private static final String BASE_URL = 'https://med-pull.devtesting.live';
    private static final String SECRET_PRIVATE_KEY = '-----BEGIN PRIVATE KEY-----\n' +
        'MIIEvAIBADANBgkqhkiG9w0BAQEFAASCBKYwggSiAgEAAoIBAQCzqROK9r+D46NE\n' +
        'gxMfjcKK1oK6skTf1liJnH1sEh1qRZnlhkIbKapfrFwNwTwjXPnGy10f8w05ZOxd\n' +
        'XM1CdmTl4FuSbNWCWVIz9Z90QvNW4g5qoiNsWbRvPl/JT8LYb4SWvGY/XfUyGA72\n' +
        'p12kBkf1DHdTA+gC12sB4sjh34OGlmpxO/kjv3YCSubJnTDoB0uywStWlm65cot0\n' +
        'D8Z5b0WDh7x4krP7Udn7GFoupvQt2hcDuiPfRlGZepeiY9xlKdJ1LVD2UZLvCknC\n' +
        'XV8IzHaNaW8/pEIFu+lrcwXvlxWBercRlSWtmiJsOZDlx64V0pEbmS20hbTRzPKY\n' +
        'Vp/3/r/ZAgMBAAECggEANCKaYzcbeGB0nosS35M5oySAp0DYL8R5yOU6mEPheVdd\n' +
        'Q3fkcxFyOXVA+VTb6L8wVHnrOjxD2CXrWWR2xBSrTvH+YM1oX/0fl6htb0WGa+4J\n' +
        'lPQcJ3MYozeMgFS/DCPAbCWb3kObxb+ph/YlfFW+R+QoNFTr3Pc6PD/dX36HImTD\n' +
        'Yn4zPelKctKrecztp+Rj7on8CMM1TxDLJ7VPYGq2Je+zSWxbNvL+MJkcTHBrdDWP\n' +
        'eayjkPSIZeqzfDt0X4QjPGdUsPHl7qUe9WYEnqGOJ8xLTk4w0PbEBDqSu5J13keL\n' +
        'WdgkYPu6aX4wRd9J8lVATBND8V5ro8sjZaPXLNW1CQKBgQDXMPzZCOqDGirDvTNC\n' +
        'IRrCk0pGYOCEDeVV1zUFvSzBFUqFTqlbDyYC6Y6d094pb7RnpfiBjuvHgfFoH6pg\n' +
        'kDO8MlEOcc4yA9Ej7qUtnZcugfFE1Wwdp8S9i/AevwXd7litAlG6rxCLqbJwCYMp\n' +
        'UKJLb4YaSmXAZJP8Kc290W707wKBgQDVuyaFu7yUaNLrxYXpb3srh64aeG0sP4NF\n' +
        'tIobdzsiE4qZcLiHiJyFCwhIivb9xzTK3R9HS+kExNEuxWydGB/cDH9dWuJR+EsH\n' +
        'eqYZ7yZbKwQJbXTqoYuGSk1sXsaqHgfgT+H1MiwSC6qdUcK0L0xlozI5ZIwPNgWv\n' +
        '938Zi/bntwKBgHGBHV09HrVYMAZe3ZKb84l+N0c4AjSlP7ovcYA9cEXH/S6jdyDY\n' +
        'tKwElX0aK6yfhwDEwndT83mgSL0rNqsIZMF3qNl9nc0zxjS1w9pzrTKSx7gO+qAJ\n' +
        'xfRUw6r0BxwwhAV9m65keM2yDLSbz9sS9QflI07qvxDj/Eqdoi/lMClxAoGAHiI8\n' +
        '1C4b8HC3DDbVIoxtOT3v9ht0iQCLaZCCyEyPMca/i9Kwsas5JijgChpNqIolj1SN\n' +
        'zGePevSk6Ys8PQnhtAyvCGJ/9j6jlXJdaNqm9cOi1hFwooQUP+LJ97WFHQcO5Tle\n' +
        'CkwAmqq6a2PTp8PjaZEQy7a5aIudUan7aYaqURECgYB4MDk51PZo7dzQWmVNOgKN\n' +
        'UhgAsRm7rhSC8fr3vqWlXlfmqOtyVR11opAZy6I8ni2DistynG2oPOJhHq6J8tUn\n' +
        'AIIOkPMee8C16eswKASvPw2JjalePHBhGGvGpanwzYP65lISMzpg8dO1YeuDUm8p\n' +
        'TzdABjI4MWFTW85+GABrLA==\n' +
        '-----END PRIVATE KEY-----';


    // CREATE PATIENT
    @AuraEnabled(cacheable=false)
    public static void createPatient(Id leadId) {
        ensureWebhookSubscription();
        createPatient_Step1_GetData(leadId);
    }

    /**
     * @description Step 1: Perform all callouts to get data, then all DML to save files
     * and create links. Finally, queue Step 2.
     */
    @future(callout=true)
    public static void createPatient_Step1_GetData(Id leadId) {
        Lead patient = [
            SELECT Id, Plaid_ID__c, vis_first_name__c, vis_last_name__c
            FROM Lead
            WHERE Id = :leadId
            LIMIT 1
        ];

        // 1. CALLOUTS FIRST
        String s3Link = null;
        Blob imageBlob = null;
        
        if (String.isNotBlank(patient.Plaid_ID__c)) {
            try {
                s3Link = getIdvS3LinkNoLog(patient.Plaid_ID__c);
                if (String.isNotBlank(s3Link)) {
                    imageBlob = downloadFile(s3Link);
                }
            } catch (Exception e) {
                System.debug('Failed to get or download IDV file: ' + e.getMessage());
                logApiCall('createPatient_Step1_GetData (IDV Fetch)', 'LeadId: ' + leadId, 'Exception: ' + e.getMessage(), 'Exception');
                //createLogRecord('createPatient_Step1_GetData (IDV Fetch)', 'LeadId: ' + leadId, 'Exception: ' + e.getMessage(), 'Exception');
            }
        }

        // 2. DML SECOND
        String questionnaireLink = getQuestionnaireDownloadUrl(patient);
        String idvLink = null;
        if (imageBlob != null) {
            try {
                String fileTitle = 'FrontIDV - ' + patient.vis_first_name__c + ' ' + patient.vis_last_name__c;
                idvLink = saveFileAndGetPublicLink(patient, imageBlob, fileTitle, '.jpg');
            } catch (Exception e) {
                System.debug('Failed to save IDV file and create link: ' + e.getMessage());
                logApiCall('createPatient_Step1_GetData (IDV Save)', 'LeadId: ' + leadId, 'Exception: ' + e.getMessage(), 'Exception');
            }
        }
        
        // 3. BUILD PAYLOAD AND QUEUE STEP 2
        String patientJson = buildPatientPayloadJson(leadId, questionnaireLink, idvLink);
        
        System.enqueueJob(new PatientSenderQueueable(leadId, null, patientJson));
    }



    // UPDATE PATIENT
    @AuraEnabled(cacheable=false)
    public static String updatePatient(Id leadId, String externalPatientId) {
        updatePatient_Step1_GetData(leadId, externalPatientId);
        return 'Patient update process has been started.';
    }

    @future(callout=true)
    public static void updatePatient_Step1_GetData(Id leadId, String externalPatientId) {
        Lead patient = [
            SELECT Id, Plaid_ID__c, vis_first_name__c, vis_last_name__c
            FROM Lead
            WHERE Id = :leadId
            LIMIT 1
        ];

        // 1. CALLOUTS FIRST
        String s3Link = null;
        Blob imageBlob = null;
        if (String.isNotBlank(patient.Plaid_ID__c)) {
            try {
                s3Link = getIdvS3Link(patient.Plaid_ID__c);
                if (String.isNotBlank(s3Link)) {
                    imageBlob = downloadFile(s3Link);
                }
            } catch (Exception e) {
                System.debug('Failed to get or download IDV file for update: ' + e.getMessage());
                logApiCall('updatePatient_Step1_GetData (IDV Fetch)', 'LeadId: ' + leadId, 'Exception: ' + e.getMessage(), 'Exception');
            }
        }

        // 2. DML SECOND
        String questionnaireLink = getQuestionnaireDownloadUrl(patient);
        String idvLink = null;
        if (imageBlob != null) {
            try {
                String fileTitle = 'FrontIDV - ' + patient.vis_first_name__c + ' ' + patient.vis_last_name__c;
                idvLink = saveFileAndGetPublicLink(patient, imageBlob, fileTitle, '.jpg');
            } catch (Exception e) {
                 System.debug('Failed to save IDV file for update: ' + e.getMessage());
                logApiCall('updatePatient_Step1_GetData (IDV Save)', 'LeadId: ' + leadId, 'Exception: ' + e.getMessage(), 'Exception');
            }
        }

        // 3. BUILD PAYLOAD AND QUEUE STEP 2
        String patientJson = buildPatientPayloadJson(leadId, questionnaireLink, idvLink);
        
        System.enqueueJob(new PatientSenderQueueable(leadId, externalPatientId, patientJson));
    }

    /**
     * @description Step 2: Runs in a new transaction. Handles the final callout
     * for both Create and Update operations.
     */
    public class PatientSenderQueueable implements Queueable, Database.AllowsCallouts {
        
        private Id leadId;
        private String externalPatientId;
        private String patientJson;

        public PatientSenderQueueable(Id leadId, String externalPatientId, String patientJson) {
            this.leadId = leadId;
            this.externalPatientId = externalPatientId;
            this.patientJson = patientJson;
        }

        public void execute(QueueableContext context) {
            try {
                if (String.isBlank(this.externalPatientId)) {
                    // CREATE LOGIC
                    HttpResponse res = makeAuthorizedCallout('/api/v7/external-leads/create', 'POST', this.patientJson);
                    
                    if (res.getStatusCode() >= 200 && res.getStatusCode() < 300) {
                        handleCreateSuccess(res);
                    } else {
                        System.debug('Create Patient Async Callout Failed: ' + formatResponse(res));
                    }
                } else {
                    // UPDATE LOGIC
                    HttpResponse res = makeAuthorizedCallout('/api/v7/external-leads/update/' + this.externalPatientId, 'PATCH', this.patientJson);
                    
                    if (res.getStatusCode() < 200 || res.getStatusCode() >= 300) {
                        System.debug('Update Patient Async Callout Failed: ' + formatResponse(res));
                    }
                }
            } catch (Exception e) {
                System.debug('CRITICAL Error in PatientSenderQueueable: ' + e.getMessage());
                logApiCall('PatientSenderQueueable', 'LeadId: ' + this.leadId, 'Exception: ' + e.getMessage(), 'Exception');
            }
        }
        
        private void handleCreateSuccess(HttpResponse res) {
            try {
                Map<String, Object> responseMap = (Map<String, Object>) JSON.deserializeUntyped(res.getBody());
                Map<String, Object> dataMap = (Map<String, Object>) responseMap.get('data');
                Map<String, Object> patientDataMap = (Map<String, Object>) dataMap.get('data');
                String extId = (String) patientDataMap.get('patientId');

                if (String.isNotBlank(extId)) {
                    Lead leadToUpdate = new Lead(
                        Id = this.leadId,
                        External_Patient_ID__c = extId
                    );
                    update leadToUpdate;
                }
            } catch (Exception e) {
                System.debug('Failed to update Lead with External Patient ID. Error: ' + e.getMessage());
                logApiCall('PatientSenderQueueable (Parse)', 'LeadId: ' + this.leadId, 'Exception: ' + e.getMessage(), 'Exception');
            }
        }
    }


    // PAYLOAD BUILDER
    private static String buildPatientPayloadJson(Id leadId, String preGeneratedQuestionnaireLink, String preGeneratedIdvLink) {
        Lead patient = [
            SELECT
                FirstName, LastName, Phone, SMS_Text_Phone__c, vis_first_name__c, vis_last_name__c, Calling_for_yourself_or_someone_else__c, Date_Deceased__c,
                Street__c, City__c, State__c, Zip_Code__c, Gender__c, Birth_Date__c,
                OBO_Phone__c, OBO_Street__c, OBO_City__c, OBO_State__c, OBO_Zip_Code__c, OBO_Gender__c, OBO_Birth_Date__c,
                PandaDoc_Signing_URL__c, Photo_ID_URL__c, Plaid_ID__c
            FROM Lead
            WHERE Id = :leadId
            LIMIT 1
        ];
        
        Boolean isObo = False;
        if (!String.isBlank(patient.Date_Deceased__c)) {
            isObo = True;
        } else if (!String.isBlank(patient.Calling_for_yourself_or_someone_else__c)) {
            String callingFor = patient.Calling_for_yourself_or_someone_else__c.toLowerCase();
            if (callingFor == 'someone else' || callingFor == 'loved one') {
                isObo = True;
            }
        }

        PatientPayload payload = new PatientPayload();
        payload.firstName = patient.vis_first_name__c;
        payload.lastName = patient.vis_last_name__c;
        
        if(isObo) {
            payload.phone = patient.OBO_Phone__c;
            payload.street = patient.OBO_Street__c;
            payload.city = patient.OBO_City__c;
            payload.state = patient.OBO_State__c;
            payload.postalCode = patient.OBO_Zip_Code__c;
            payload.gender = patient.OBO_Gender__c?.toLowerCase();
            payload.dob = parseDateString(patient.OBO_Birth_Date__c);
        } else {
            payload.phone = patient.SMS_Text_Phone__c;
            payload.street = patient.Street__c;
            payload.city = patient.City__c;
            payload.state = patient.State__c;
            payload.postalCode = patient.Zip_Code__c;
            payload.gender = patient.Gender__c?.toLowerCase();
            payload.dob = parseDateString(patient.Birth_Date__c);
        }
        
        payload.other = patient.Id;
        payload.questionnaireFormFile = preGeneratedQuestionnaireLink;
        payload.idPhotoFile = preGeneratedIdvLink;
        payload.hipaaFile = preGeneratedQuestionnaireLink;
        
        System.debug('=== PAYLOAD DEBUG LINKS FOR LEAD: ' + leadId + ' ===');
        System.debug('HIPAA File URL: ' + payload.hipaaFile);
        System.debug('ID Photo URL: ' + payload.idPhotoFile);
        System.debug('Questionnaire URL: ' + payload.questionnaireFormFile);
        System.debug('=== END PAYLOAD DEBUG ===');
        
        return JSON.serialize(payload, true);
    }
    
    /**
     * @description Performs a callout to download the file from the S3 link.
     */
    private static Blob downloadFile(String url) {
        if (String.isBlank(url)) return null;
        
        try {
            HttpRequest req = new HttpRequest();
            req.setEndpoint(url);
            req.setMethod('GET');
            req.setTimeout(120000);
            
            HttpResponse res = new Http().send(req);
            
            if (res.getStatusCode() == 200) {
                return res.getBodyAsBlob();
            } else {
                System.debug('Failed to download file from ' + url + '. Status: ' + res.getStatusCode());
                logApiCall('downloadFile (Internal)', url, res.getBody(), String.valueOf(res.getStatusCode()));
                return null;
            }
        } catch (Exception e) {
            System.debug('Exception downloading file: ' + e.getMessage());
            logApiCall('downloadFile (Internal)', url, 'Exception: ' + e.getMessage(), 'Exception');
            return null;
        }
    }

    /**
     * @description Saves the downloaded image and creates an expiring public link, and Performs DML
     */
    private static String saveFileAndGetPublicLink(Lead patient, Blob fileBody, String fileTitle, String fileExtension) {
        if (patient == null || fileBody == null || String.isBlank(fileTitle)) {
            return null;
        }

        try {
            ContentVersion cv = new ContentVersion();
            cv.Title = fileTitle;
            cv.VersionData = fileBody;
            cv.PathOnClient = fileTitle + fileExtension;
            insert cv;
            
            cv = [SELECT Id, ContentDocumentId FROM ContentVersion WHERE Id = :cv.Id LIMIT 1];
            
            ContentDocumentLink cdl = new ContentDocumentLink();
            cdl.LinkedEntityId = patient.Id;
            cdl.ContentDocumentId = cv.ContentDocumentId;
            cdl.ShareType = 'V';
            insert cdl;
            
            ContentDistribution cd = new ContentDistribution();
            cd.Name = 'Temp Link IDV Front for ' + patient.Id;
            cd.ContentVersionId = cv.Id;
            cd.PreferencesAllowViewInBrowser = false;
            cd.PreferencesAllowOriginalDownload = true;
            cd.PreferencesExpires = true;
            cd.PreferencesNotifyOnVisit = false;
            cd.PreferencesLinkLatestVersion = true;
            cd.ExpiryDate = System.now().addHours(1);
            insert cd;
            
            cd = [SELECT ContentDownloadUrl FROM ContentDistribution WHERE Id = :cd.Id LIMIT 1];
            
            System.debug('Created Public URL: ' + cd.ContentDownloadUrl + ' for ' + fileTitle);
            return cd.ContentDownloadUrl;

        } catch (Exception e) {
            System.debug('CRITICAL: Failed to save file or create link. Error: ' + e.getMessage());
            logApiCall('saveFileAndGetPublicLink (Internal)', 'LeadId: ' + patient.Id + ', Title: ' + fileTitle, 'Exception: ' + e.getMessage(), 'Exception');
            return null;
        }
    }
    
    // Helper method to parse the date strings
    private static String parseDateString(String dateStr) {
        if (String.isBlank(dateStr)) {
            return null;
        }
        
        try {
            List<String> parts = dateStr.split('/');
            if (parts.size() == 3) {
                Integer month = Integer.valueOf(parts[0]);
                Integer day = Integer.valueOf(parts[1]);
                Integer year = Integer.valueOf(parts[2]);
                
                Date birthDate = Date.newInstance(year, month, day);
                Datetime birthDateTime = Datetime.newInstance(birthDate, Time.newInstance(0, 0, 0, 0));
                return birthDateTime.formatGmt('yyyy-MM-dd');
            }
        } catch (Exception e) {
            System.debug('Error parsing date: ' + e.getMessage());
        }
        
        return null;
    }

    @AuraEnabled(cacheable=false)
    public static String getAccessToken() {
        JSONGenerator gen = JSON.createGenerator(false);
        gen.writeStartObject();
        gen.writeStringField('clientId', CLIENT_ID);
        gen.writeFieldName('scopes');
        gen.writeStartArray();
        gen.writeString('read:data');
        gen.writeString('write:data');
        gen.writeEndArray();
        gen.writeNumberField('exp', 3600);
        gen.writeEndObject();
        String payloadJson = gen.getAsString();
        
        String privateKeyClean = SECRET_PRIVATE_KEY
            .replace('-----BEGIN PRIVATE KEY-----', '')
            .replace('-----END PRIVATE KEY-----', '')
            .replaceAll('\\n', '')
            .replaceAll('\\r', '')
            .replaceAll('\\s', '');
        
        Blob signatureBlob = Crypto.sign('RSA-SHA256', Blob.valueOf(payloadJson), EncodingUtil.base64Decode(privateKeyClean));
        String signature = EncodingUtil.base64Encode(signatureBlob);
        
        Map<String, Object> requestBodyMap = new Map<String, Object>{
            'signature' => signature,
            'clientId' => CLIENT_ID,
            'scopes' => new List<String>{'read:data', 'write:data'},
            'exp' => 3600
        };
        
        HttpRequest req = new HttpRequest();
        req.setEndpoint(BASE_URL + '/api/v7/auth-client/request-token');
        req.setMethod('POST');
        req.setHeader('Content-Type', 'application/json');
        req.setHeader('Accept', '*/*');
        req.setBody(JSON.serialize(requestBodyMap));
        req.setTimeout(120000);
        
        HttpResponse res = new Http().send(req);
        
        if (res.getStatusCode() == 200) {
            Map<String, Object> responseMap = (Map<String, Object>) JSON.deserializeUntyped(res.getBody());
            Map<String, Object> dataMap = (Map<String, Object>) responseMap.get('data');
            return (String) dataMap.get('token');
        } else {
            String errorMsg = 'Token Request Failed: ' + res.getStatusCode() + ' - ' + res.getBody();
            System.debug(errorMsg);
            throw new CalloutException(errorMsg);
        }
    }

    @TestVisible
    private static HttpResponse makeAuthorizedCallout(String path, String method, String body) {
        String accessToken = getAccessToken();
        HttpRequest req = new HttpRequest();
        req.setEndpoint(BASE_URL + path);
        req.setMethod(method);
        req.setHeader('Authorization', 'Bearer ' + accessToken);
        req.setHeader('Content-Type', 'application/json');
        req.setHeader('Accept', '*/*');
        if (String.isNotBlank(body)) {
            req.setBody(body);
        }
        HttpResponse res = new Http().send(req);
        
        if (System.isFuture() || System.isQueueable()) {
            createLogRecord(path, body, res.getBody(), String.valueOf(res.getStatusCode()));
        } else {
            logApiCall(path, body, res.getBody(), String.valueOf(res.getStatusCode()));
        }
            
        return res;
    }
    
    private static String formatResponse(HttpResponse res) {
        if (res.getStatusCode() >= 200 && res.getStatusCode() < 300) {
            return JSON.serializePretty(JSON.deserializeUntyped(res.getBody()));
        } else {
            return 'Error: ' + res.getStatusCode() + '\n' + res.getBody();
        }
    }

    @AuraEnabled(cacheable=false)
    public static String getPatientById(String patientId) {
        HttpResponse res = makeAuthorizedCallout('/api/v7/external-leads/patient/' + patientId, 'GET', null);
        return formatResponse(res);
    }

    @AuraEnabled(cacheable=false)
    public static String subscribeToWebhook(String webhookJson) {
        HttpResponse res = makeAuthorizedCallout('/api/v7/external-leads/event-subscription', 'POST', webhookJson);
        return formatResponse(res);
    }
    
    public class PatientPayload {
        public String firstName; public String lastName; public String phone;
        public String street; public String city; public String state;
        public String postalCode; public String gender; public String dob;
        public String hipaaFile; public String idPhotoFile; public String questionnaireFormFile;
        public String other; public List<Address> additionalAddresses;
    }

    public class Address {
        public String street; public String city;
        public String state; public String postalCode;
    }
    
    private static void ensureWebhookSubscription() {
        Webhook_Settings__c settings = Webhook_Settings__c.getOrgDefaults();
        if (settings.Is_Subscribed__c == false) {
            //String webhookUrl = 'https://thelegalleads--full.sandbox.my.salesforce-sites.com/PatientAPIWebhook/services/apexrest/patientStatus';
            String webhookUrl = 'https://thelegalleads.my.salesforce-sites.com/PatientAPIWebhook/services/apexrest/patientStatus';
            
            
            Map<String, Object> payload = new Map<String, Object>{ 'endpoint' => webhookUrl, 'header' => new List<Object>() };
            String webhookJson = JSON.serialize(payload);

            try {
                HttpResponse res = makeAuthorizedCallout('/api/v7/external-leads/event-subscription', 'POST', webhookJson);
                if (res.getStatusCode() >= 200 && res.getStatusCode() < 300) {
                    settings.Is_Subscribed__c = true;
                    update settings;
                } else {
                    throw new CalloutException('Failed to subscribe to webhook: ' + res.getBody());
                }
            } catch (Exception e) {
                System.debug('Webhook Subscription Failed: ' + e.getMessage());
                throw e;
            }
        }
    }
    
    @future
    public static void logApiCall(String endpoint, String requestBody, String responseBody, String status) {
        createLogRecord(endpoint, requestBody, responseBody, status);
    }
    
    private static void createLogRecord(String endpoint, String requestBody, String responseBody, String status) {
        try {
            Api_Log__c newLog = new Api_Log__c();
            newLog.Endpoint__c = endpoint;
            newLog.Body__c = requestBody?.abbreviate(131072);
            newLog.Response_Body__c = responseBody?.abbreviate(131072);
            newLog.Response_Code__c = status;
            insert newLog;
        } catch (Exception e) {
            System.debug('CRITICAL: Failed to create API Log record. Error: ' + e.getMessage());
        }
    }

    @AuraEnabled(cacheable=false)
    public static String getPatientByIdNoLog(String patientId) {
        HttpResponse res = makeAuthorizedCalloutNoLog('/api/v7/external-leads/patient/' + patientId, 'GET', null);
        return formatResponse(res);
    }
    
    private static HttpResponse makeAuthorizedCalloutNoLog(String path, String method, String body) {
        String accessToken = getAccessToken();
        HttpRequest req = new HttpRequest();
        req.setEndpoint(BASE_URL + path);
        req.setMethod(method);
        req.setHeader('Authorization', 'Bearer ' + accessToken);
        req.setHeader('Content-Type', 'application/json');
        req.setHeader('Accept', '*/*');
        if (String.isNotBlank(body)) {
            req.setBody(body);
        }
        HttpResponse res = new Http().send(req);
        return res;
    }
    
    private static String getIdvS3Link(String plaidId) {
        String idvEndpointBase = 'https://idcheck.expressmarketinginc.com/id_front/';
        String idvAuthToken = 'hkjUYApa2mDxVC3HdpKImx4V2xBk8DGtgi7pBGgrA0cWrSzO';
        String fullEndpoint = idvEndpointBase + '?ID=' + EncodingUtil.urlEncode(plaidId, 'UTF-8');
        String requestBodyForLog = null;

        HttpRequest req = new HttpRequest();
        req.setEndpoint(fullEndpoint); 
        req.setMethod('GET');       
        req.setHeader('Authorization', idvAuthToken);
        req.setHeader('Accept', '*/*');
        req.setTimeout(120000);

        HttpResponse res;
        String s3Link = null;

        try {
            res = new Http().send(req);

            if (System.isFuture() || System.isQueueable()) {
                createLogRecord(fullEndpoint, requestBodyForLog, res.getBody(), String.valueOf(res.getStatusCode()));
            } else {
                logApiCall(fullEndpoint, requestBodyForLog, res.getBody(), String.valueOf(res.getStatusCode()));
            }

            if (res.getStatusCode() >= 200 && res.getStatusCode() < 300) {
                String responseBody = res.getBody();
                if (String.isNotBlank(responseBody) && responseBody.trim().startsWith('https:')) {
                    s3Link = responseBody.trim();
                } else {
                    try {
                        Map<String, Object> responseMap = (Map<String, Object>) JSON.deserializeUntyped(responseBody);
                        if (responseMap.containsKey('info') && responseMap.get('info') instanceOf String) {
                            s3Link = (String) responseMap.get('info');
                        } else if (responseMap.containsKey('s3Link')) {
                            s3Link = (String) responseMap.get('s3Link');
                        } else if (responseMap.containsKey('link')) {
                            s3Link = (String) responseMap.get('link');
                        } else {
                            System.debug('IDvS3Link: Could not find URL key in JSON response: ' + responseBody);
                        }
                    } catch (Exception jsonEx) {
                        System.debug('IDvS3Link: Response was not a valid URL or JSON: ' + responseBody + '. Error: ' + jsonEx.getMessage());
                    }
                }
            } else {
                System.debug('IDvS3Link callout failed with status ' + res.getStatusCode() + ': ' + res.getBody());
            }
        } catch (Exception e) {
            System.debug('IDvS3Link exception during callout: ' + e.getMessage());
            if (System.isFuture() || System.isQueueable()) {
                createLogRecord(fullEndpoint, requestBodyForLog, 'Exception: ' + e.getMessage(), 'Exception');
            } else {
                logApiCall(fullEndpoint, requestBodyForLog, 'Exception: ' + e.getMessage(), 'Exception');
            }
        }
        return s3Link;
    }
    
    private static String getIdvS3LinkNoLog(String plaidId) {
        String idvEndpointBase = 'https://idcheck.expressmarketinginc.com/id_front/';
        String idvAuthToken = 'hkjUYApa2mDxVC3HdpKImx4V2xBk8DGtgi7pBGgrA0cWrSzO';
        String fullEndpoint = idvEndpointBase + '?ID=' + EncodingUtil.urlEncode(plaidId, 'UTF-8');

        HttpRequest req = new HttpRequest();
        req.setEndpoint(fullEndpoint); 
        req.setMethod('GET');       
        req.setHeader('Authorization', idvAuthToken);
        req.setHeader('Accept', '*/*');
        req.setTimeout(120000);

        String s3Link = null;

        try {
            HttpResponse res = new Http().send(req);

            if (res.getStatusCode() >= 200 && res.getStatusCode() < 300) {
                String responseBody = res.getBody();
                if (String.isNotBlank(responseBody) && responseBody.trim().startsWith('https:')) {
                    s3Link = responseBody.trim();
                } else {
                    try {
                        Map<String, Object> responseMap = (Map<String, Object>) JSON.deserializeUntyped(responseBody);
                        if (responseMap.containsKey('info') && responseMap.get('info') instanceOf String) {
                            s3Link = (String) responseMap.get('info');
                        } else if (responseMap.containsKey('s3Link')) {
                            s3Link = (String) responseMap.get('s3Link');
                        } else if (responseMap.containsKey('link')) {
                            s3Link = (String) responseMap.get('link');
                        } else {
                            System.debug('IDvS3Link: Could not find URL key in JSON response: ' + responseBody);
                        }
                    } catch (Exception jsonEx) {
                        System.debug('IDvS3Link: Response parsing error: ' + jsonEx.getMessage());
                    }
                }
            } else {
                System.debug('IDvS3Link callout failed with status ' + res.getStatusCode());
            }
        } catch (Exception e) {
            System.debug('IDvS3Link exception: ' + e.getMessage());
        }
        return s3Link;
    }
    
    private static String getQuestionnaireDownloadUrl(Lead patient) {
        String searchPattern = 'MRC3 Auth - %';
        
        try {


			// First get the ContentDocumentIds linked to this patient
        List<ContentDocumentLink> cdLinks = [
            SELECT ContentDocumentId 
            FROM ContentDocumentLink 
            WHERE LinkedEntityId = :patient.Id
        ];
        
        if (cdLinks.isEmpty()) {
            System.debug('No files found for patient: ' + patient.Id);
            return null;
        }
        
        // Extract ContentDocumentIds
        Set<Id> contentDocIds = new Set<Id>();
        for (ContentDocumentLink cdl : cdLinks) {
            contentDocIds.add(cdl.ContentDocumentId);
        }
        
        // Query ContentVersions using the extracted IDs
        List<ContentVersion> cvs = [
            SELECT Id, ContentDocumentId
            FROM ContentVersion 
            WHERE ContentDocumentId IN :contentDocIds
            AND Title LIKE :searchPattern
            ORDER BY CreatedDate DESC 
            LIMIT 1
        ];            
            /*
            List<ContentVersion> cvs = [
                SELECT Id, ContentDocumentId
                FROM ContentVersion 
                WHERE ContentDocumentId IN (
                    SELECT ContentDocumentId 
                    FROM ContentDocumentLink 
                    WHERE LinkedEntityId = :patient.Id
                ) 
                AND Title LIKE :searchPattern
                ORDER BY CreatedDate DESC 
                LIMIT 1
            ];
*/
    
            if (cvs.isEmpty()) {
                System.debug('CMD HIPAA and Questionnaire file not found for ' + patient.Id + ' with pattern: ' + searchPattern);
                return null;
            }
            
            Id contentVersionId = cvs[0].Id;
    
            ContentDistribution cd = new ContentDistribution();
            cd.Name = 'Temp Link for ' + patient.Id;
            cd.ContentVersionId = contentVersionId;
            cd.PreferencesAllowViewInBrowser = false;
            cd.PreferencesAllowOriginalDownload = true;
            cd.PreferencesExpires = true;
            cd.PreferencesNotifyOnVisit = false;
            cd.PreferencesLinkLatestVersion = true;
            cd.ExpiryDate = System.now().addHours(1);
            
            insert cd; // DML
    
            cd = [SELECT ContentDownloadUrl, DistributionPublicUrl, ExpiryDate 
                  FROM ContentDistribution 
                  WHERE Id = :cd.Id 
                  LIMIT 1];
    
            System.debug('Download URL: ' + cd.ContentDownloadUrl);
            System.debug('Expires on: ' + cd.ExpiryDate);
    
            return cd.ContentDownloadUrl;
        
            } catch (Exception e) {
                System.debug('CRITICAL: Failed to create questionnaire download link. Error: ' + e.getMessage());
                if (System.isFuture() || System.isQueueable()) {
                    createLogRecord(
                        'getQuestionnaireDownloadUrl (Internal)', 
                        'LeadId: ' + patient.Id + ', SearchPattern: ' + searchPattern,
                        'Exception: ' + e.getMessage(), 
                        'Exception'
                    );
                } else {
                    logApiCall(
                        'getQuestionnaireDownloadUrl (Internal)', 
                        'LeadId: ' + patient.Id + ', SearchPattern: ' + searchPattern,
                        'Exception: ' + e.getMessage(), 
                        'Exception'
                    );
                }
                return null;
            }
        }   
}