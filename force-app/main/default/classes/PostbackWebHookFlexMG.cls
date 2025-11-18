public class PostbackWebHookFlexMG {

    @InvocableMethod(label='Webhook_FMG')
    public static void launchWebhook(List<Id> recordIds) {
        if (!System.isBatch() && !System.isFuture()) {
            for (Id clientId : recordIds) {
                System.enqueueJob(new FlexMGWebhookJob(clientId));
            }
        }
    }

    public class FlexMGWebhookJob implements Queueable, Database.AllowsCallouts {
        private Id clientId;

        public FlexMGWebhookJob(Id clientId) {
            this.clientId = clientId;
        }

        public void execute(QueueableContext context) {
            System.debug('[FlexMGWebhookJob] Starting job for Client ID: ' + clientId);

            try {
                Client__c client = [
                    SELECT Id, Click_ID__c, UTM_Source__c, Campaign_Type__c
                    FROM Client__c 
                    WHERE Id = :clientId 
                    LIMIT 1
                ];

                if (client != null && client.UTM_Source__c == 'FMG') {
                    String clickId = EncodingUtil.urlEncode(client.Click_ID__c, 'UTF-8');
                    String campaignType = client.Campaign_Type__c;
                    String sid ='';
                    if (campaignType == 'PFAS') {
                        sid = '38956';
                    } else if (campaignType == 'Roundup') {
                        sid = '38790';
                    } else if (campaignType == 'Talcum') {
                        sid = '38957';
                    }

                    String postbackUrl = 'https://www.figurecode.com/rd/px.php?hid=' + clickId + '&sid=' + sid + '&transid=' + clickId;
                       // https://www.figurecode.com/rd/px.php?hid=[EXTERNAL_ID_VALUE]&sid=38790&transid=[UNIQUE_TRANSACTION_ID]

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

                        System.debug('FlexMG Webhook → status ' + res.getStatusCode());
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
                    System.debug('[FlexMGWebhookJob] Client not qualified for FlexMG webhook (missing UTM_Source__c = FMG)');
                }
            } catch (Exception e) {
                System.debug('[FlexMGWebhookJob] Error processing webhook: ' + e.getMessage());
            }

            System.debug('[FlexMGWebhookJob] Job Done');
        }
    }
}