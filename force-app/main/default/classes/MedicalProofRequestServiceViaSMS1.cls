public class MedicalProofRequestServiceViaSMS1 {
    private static final String MESSAGE_MEDIA_ENDPOINT = 'https://api.messagemedia.com/v1/messages';
    private static final String MESSAGE_MEDIA_USER = '8VAsRCJ9LvAPEsf07mAw';
    private static final String MESSAGE_MEDIA_PASS = 'FGKNbnxUHly6OxOXPIAKojNZOiAxZy';

    // Input wrapper (assuming you don't already have it)
    public class RequestInput {
        @InvocableVariable(required=true)
        public Id recordId;
    }

    @InvocableMethod(
        label='Send SMS Follow-up Immediately'
        description='Sends SMS Immediately'
    )
    public static List<String> sendSmsRequest1(List<RequestInput> inputs) {
        List<String> results = new List<String>();

        for (RequestInput input : inputs) {
            if (input == null || input.recordId == null) {
                results.add('No recordId provided.');
                continue;
            }
            String message = sendSmsWithoutProtection(input.recordId);
            results.add(message);
        }

        return results; 
    }

    private static String sendSmsWithoutProtection(Id recordId) {
        Lead leadToUpdate = [
            SELECT Name, Plain_Number__c
            FROM Lead
            WHERE Id = :recordId
            LIMIT 1
        ];

        String phoneNumber = leadToUpdate.Plain_Number__c;
        if (String.isBlank(phoneNumber)) {
            throw new CalloutException('This record does not have a valid phone number.');
        }

        String messageContent =
            'Hello, thanks for agreeing to provide additional information for your claim. \n' +
            'The images must clearly show your name and diagnosis or treatment details. \n' +
            'Text STOP to opt out';

        sendSmsViaApi(phoneNumber, messageContent);

        return 'SMS sent successfully to ' + leadToUpdate.Name;
    }
        @future(callout=true)

    private static void sendSmsViaApi(String phoneNumber, String messageContent) {
        try {
            HttpRequest req = new HttpRequest();
            req.setEndpoint(MESSAGE_MEDIA_ENDPOINT);
            req.setMethod('POST');

            String auth = MESSAGE_MEDIA_USER + ':' + MESSAGE_MEDIA_PASS;
            Blob authBlob = Blob.valueOf(auth);
            String authHeader = 'Basic ' + EncodingUtil.base64Encode(authBlob);
            req.setHeader('Authorization', authHeader);
            req.setHeader('Content-Type', 'application/json');

            Map<String, Object> message = new Map<String, Object>{
                'destination_number' => '+1' + phoneNumber,
                'content'            => messageContent,
                'format'             => 'SMS'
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
            // Again, use a normal exception, not AuraHandledException
            throw new CalloutException('SMS sending failed: ' + e.getMessage());
        }
    }
}