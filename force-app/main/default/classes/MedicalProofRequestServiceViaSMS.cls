public with sharing class MedicalProofRequestServiceViaSMS {
    
    private static final String MESSAGE_MEDIA_ENDPOINT = 'https://api.messagemedia.com/v1/messages';
    private static final String MESSAGE_MEDIA_USER = '8VAsRCJ9LvAPEsf07mAw';
    private static final String MESSAGE_MEDIA_PASS = 'FGKNbnxUHly6OxOXPIAKojNZOiAxZy';

    @AuraEnabled
    public static String sendSmsRequest(Id recordId) {
        sendSmsWithoutProtection(recordId);
        return null;
    }

    // Used by Flow (scheduled paths) - ASYNCHRONOUS
    @InvocableMethod(label='Send SMS Follow-up' description='Sends SMS follow-up asynchronously regardless of status')
    public static void sendSmsFromFlow(List<RequestInput> inputs) {
        for (RequestInput input : inputs) {
            sendSmsAsync(input.recordId, input.customMessage);
        }
    }

    // ASYNCHRONOUS METHOD FOR FLOW
    @future(callout=true)
    private static void sendSmsAsync(Id recordId, String customMessage) {
        String objectType = recordId.getSObjectType().getDescribe().getName();
        String phoneNumber;
        
        if (objectType == 'Lead') {
            Lead l = [SELECT Plain_Number__c FROM Lead WHERE Id = :recordId LIMIT 1];
            phoneNumber = l.Plain_Number__c;
        } else if (objectType == 'Client__c') {
            Client__c c = [SELECT Plain_Phone__c FROM Client__c WHERE Id = :recordId LIMIT 1];
            phoneNumber = c.Plain_Phone__c;
        } else {
            System.debug('MedicalProofRequestServiceViaSMS.sendSmsAsync called with invalid object type for Id: ' + recordId);
            return; 
        }

        if (String.isBlank(phoneNumber)) {
            System.debug('MedicalProofRequestServiceViaSMS.sendSmsAsync called for record with no phone number: ' + recordId);
            return;
        }

        String messageContent = (String.isNotBlank(customMessage))
            ? customMessage
            : 'Hello, thanks for agreeing to submit additional information for your potential claim. \nPlease ensure the proof includes your name and diagnosis/treatment details. \nContact us directly with any questions or issues at (323) 380-4546. \nBest regards, \nPLM Team';
        
        sendSmsViaApi(phoneNumber, messageContent);
    }

    public static void sendSmsWithoutProtection(Id recordId) {
        Lead leadToUpdate = [SELECT Name, Plain_Number__c FROM Lead WHERE Id = :recordId];
        
        String phoneNumber = leadToUpdate.Plain_Number__c;
        if (String.isBlank(phoneNumber)) {
            throw new AuraHandledException('This record does not have a valid phone number.');
        }

        String messageContent = 'Hello, thanks for agreeing to provide additional information for your claim. \nThe images must clearly show your name and diagnosis or treatment details. \nText STOP to opt out';
        
        sendSmsViaApi(phoneNumber, messageContent);
        
        // return 'SMS sent successfully to ' + leadToUpdate.Name;
    }

    // Shared SMS sending logic
    private static void sendSmsViaApi(String phoneNumber, String messageContent) {
        try {
            HttpRequest req = new HttpRequest();
            req.setEndpoint(MESSAGE_MEDIA_ENDPOINT);
            req.setMethod('POST');
           req.setTimeout(30000);
            String auth = MESSAGE_MEDIA_USER + ':' + MESSAGE_MEDIA_PASS;
            Blob authBlob = Blob.valueOf(auth);
            String authHeader = 'Basic ' + EncodingUtil.base64Encode(authBlob);
            req.setHeader('Authorization', authHeader);
            req.setHeader('Content-Type', 'application/json');

            Map<String, Object> message = new Map<String, Object>{
                'destination_number' => '+1' + phoneNumber,
                'content' => messageContent,
                'format' => 'SMS'
            };

            Map<String, Object> payload = new Map<String, Object>{
                'messages' => new List<Object>{ message }
            };

            req.setBody(JSON.serialize(payload));

            Http http = new Http();
            HttpResponse res = http.send(req);

            if (res.getStatusCode() < 200 || res.getStatusCode() >= 300) {
                System.debug('Failed to send SMS. API Error: ' + res.getBody());
                throw new CalloutException('Failed to send SMS: ' + res.getBody());
            }

        } catch (Exception e) {
            System.debug('An error occurred during SMS callout: ' + e.getMessage());
            throw new AuraHandledException('SMS sending failed: ' + e.getMessage());
        }
    }

    // Inner class for Flow inputs
    public class RequestInput {
        @InvocableVariable(required=true)
        public Id recordId;

        @InvocableVariable
        public String customMessage;
    }
}