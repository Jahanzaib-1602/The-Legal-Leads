public class PostbackWebHookMonetise {

    @InvocableMethod(label='Webhook_MT')
    public static void launchWebhook(List<Id> recordIds) {
        if (!System.isBatch() && !System.isFuture()) {
            for (Id clientId : recordIds) {
                System.enqueueJob(new MonetiseWebhookJob(clientId));
            }
        }
    }

    public class MonetiseWebhookJob implements Queueable, Database.AllowsCallouts {
        private Id clientId;

        public MonetiseWebhookJob(Id clientId) {
            this.clientId = clientId;
        }

        public void execute(QueueableContext context) {
            System.debug('[MonetiseWebhookJob] Starting job for Client ID: ' + clientId);

            try {
                Client__c client = [
                    SELECT Id, Click_ID__c, UTM_Source__c
                    FROM Client__c 
                    WHERE Id = :clientId 
                    LIMIT 1
                ];

                if (client != null && ((client.UTM_Source__c == 'MT') || (client.UTM_Source__c == 'MC'))) {
                    String clickId = EncodingUtil.urlEncode(client.Click_ID__c, 'UTF-8');
                    
                    String postbackUrl = 'https://linktrack.co.uk/p.ashx?a=1340&e=1562&f=pb&r=' + clickId;

                    HttpRequest req = new HttpRequest();
                    req.setEndpoint(postbackUrl);
                    req.setMethod('POST');
                    req.setHeader('Accept', 'application/xml');

                    Http http = new Http();

                    List<Api_Log__c> logs = new List<Api_Log__c>();

                    try {
                        HttpResponse res = http.send(req);

                        String responseBody = res.getBody();
                        Integer maxLength = 10000;
                        if (responseBody != null && responseBody.length() > maxLength) {
                            responseBody = responseBody.substring(0, maxLength) + ' [TRUNCATED]';
                        }

                        logs.add(new Api_Log__c(
                            Endpoint__c = postbackUrl,
                            Method_Type__c = 'POST',
                            Response_Code__c = String.valueOf(res.getStatusCode()),
                            Response_Body__c = responseBody
                        ));

                        System.debug('Monetise Webhook → status ' + res.getStatusCode());
                    } catch (Exception e) {
                        logs.add(new Api_Log__c(
                            Endpoint__c = postbackUrl,
                            Method_Type__c = 'POST',
                            Response_Code__c = 'Exception',
                            Response_Body__c = e.getMessage()
                        ));
                        System.debug('Callout exception: ' + e.getMessage());
                    }

                    if (!logs.isEmpty()) {
                        insert logs;
                    }
                } else {
                    System.debug('[MonetiseWebhookJob] Client not qualified for Monetise webhook (missing UTM_Source__c = MT) || (missing UTM_Source__c = MC)');
                }
            } catch (Exception e) {
                System.debug('[MonetiseWebhookJob] Error processing webhook: ' + e.getMessage());
            }

            System.debug('[MonetiseWebhookJob] Job Done');
        }
    }
}