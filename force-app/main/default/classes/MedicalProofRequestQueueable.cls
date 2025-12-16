public with sharing class MedicalProofRequestQueueable implements Queueable, Database.AllowsCallouts {

    private Id recordId;

    public MedicalProofRequestQueueable(Id recordId) {
        this.recordId = recordId;
    }

    public void execute(QueueableContext qc) {

        Lead leadRecord = [
            SELECT Name, Plain_Number__c 
            FROM Lead 
            WHERE Id = :recordId 
            LIMIT 1
        ];

        String phoneNumber = leadRecord.Plain_Number__c;

        if (String.isBlank(phoneNumber)) {
            System.debug('No phone number available for record ' + recordId);
            return; 
        }

        String messageContent = 
            'Hello, thanks for agreeing to provide additional information for your claim. \n' +
            'The images must clearly show your name and diagnosis or treatment details. \n' +
            'Text STOP to opt out';

        sendSmsViaApi(phoneNumber, messageContent);
    }

    private static void sendSmsViaApi(String phoneNumber, String messageContent) {
        try {
            HttpRequest req = new HttpRequest();
            req.setEndpoint('https://api.messagemedia.com/v1/messages');
            req.setMethod('POST');
            req.setTimeout(30000);

            String auth = '8VAsRCJ9LvAPEsf07mAw' + ':' + 'FGKNbnxUHly6OxOXPIAKojNZOiAxZy';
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
			system.debug('Response'+res);
            if (res.getStatusCode() < 200 || res.getStatusCode() >= 300) {
                System.debug('SMS API ERROR: ' + res.getBody());
            }

        } catch (Exception e) {
            System.debug('Error during SMS callout: ' + e.getMessage());
        }
    }
}