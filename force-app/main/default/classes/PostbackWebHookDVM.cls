/**
 * @File Name: PostbackWebHookDVM.apxc
 * @Description: Used for Postbacks to Digital Viking Media Vendor
 * @author: Mahijeet Reddy Gaddam
 * @modified By: Mahijeet Reddy Gaddam
 * @modification:
 * @Last Modified On: June 03, 2025
 * @Modification Log:
 *==============================================================================
 * Ver |   Date   |          Author       |  Version Desc
 *==============================================================================
 * 1.0 | 05/22/25 | Mahijeet Reddy Gaddam |  Initial Version
   2.0 | 06/03/25 | Mahijeet Reddy Gaddam |  Added Request body to avoid 411 Errors
 **/


//AFTER REVIEW:

public class PostbackWebHookDVM {
    @InvocableMethod(label='Webhook_DVM')
    public static void launchDVMWebhook(List<Id> recordIds) {
        if (!System.isBatch() && !System.isFuture()) {
            for (Id clientId : recordIds) {
                System.enqueueJob(new DVMWebhookJob(clientId));
            }
        }
    }

    public class DVMWebhookJob implements Queueable, Database.AllowsCallouts {
        private Id clientId;

        public DVMWebhookJob(Id clientId) {
            this.clientId = clientId;
        }

        public void execute(QueueableContext context) {
            System.debug('[DVMWebhookJob] Starting job for Client ID: ' + clientId);

            try {
                Client__c client = [
                    SELECT Id, Click_ID__c, UTM_Source__c
                    FROM Client__c 
                    WHERE Id = :clientId 
                    LIMIT 1
                ];

                if (client != null && client.UTM_Source__c == 'DVM') {
                    String clickId = EncodingUtil.urlEncode(client.Click_ID__c, 'UTF-8');
                    String postbackUrl = 'https://www.qw9trk.com/?nid=1128&transaction_id=' + clickId;

                    HttpRequest req = new HttpRequest();
                    req.setEndpoint(postbackUrl);
                    req.setMethod('POST');
                    req.setHeader('Accept', 'application/xml');
                    
                    String requestBody = 'DVM';
                    req.setBody(requestBody);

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

                        System.debug('[DVMWebhookJob] Response status: ' + res.getStatusCode());
                    } catch (Exception e) {
                        logs.add(new Api_Log__c(
                            Endpoint__c = postbackUrl,
                            Method_Type__c = 'POST',
                            Response_Code__c = 'Exception',
                            Response_Body__c = e.getMessage()
                        ));
                        System.debug('[DVMWebhookJob] Callout exception: ' + e.getMessage());
                    }

                    if (!logs.isEmpty()) {
                        insert logs;
                    }
                } else {
                    System.debug('[DVMWebhookJob] Client not qualified for DVM webhook (missing UTM_Source__c = DVM)');
                }
            } catch (Exception e) {
                System.debug('[DVMWebhookJob] Error processing webhook: ' + e.getMessage());
            }

            System.debug('[DVMWebhookJob] Job Done');
        }
    }
}



/*
//BEFORE REVIEW:

public class PostbackWebHookDVM {
    @invocableMethod(label='Webhook_DVM')
    public static void launchDVMWebhook(List<Id> recordIds) {
        if (!System.isBatch()) {
            try {
                System.debug('[PostbackWebHookDVM]: Start');
                Id clientId = recordIds[0];
                System.enqueueJob(new DVMWebhookJob(clientId));
                System.debug('[PostbackWebHookDVM]: Enqueued job');
            } catch (Exception e) {
                System.debug('[PostbackWebHookDVM]: Error ' + e.getMessage());
            }
        }
    }

    public class DVMWebhookJob implements Queueable, Database.AllowsCallouts {
        private Id clientId;

        public DVMWebhookJob(Id clientId) {
            this.clientId = clientId;
        }

        public void execute(QueueableContext context) {
            System.debug('[DVMWebhookJob]: Start');
            try {
                Client__c client = [
                    SELECT Id, Click_ID__c, UTM_Source__c
                    FROM Client__c 
                    WHERE Id = :clientId 
                    LIMIT 1
                ];

                if (client != null && client.UTM_Source__c == 'DVM') {
                    String clickId = EncodingUtil.urlEncode(client.Click_ID__c, 'UTF-8');
                    String postbackUrl = 'https://www.qw9trk.com/?nid=1128&transaction_id=' + clickId;

                    HttpRequest req = new HttpRequest();
                    req.setEndpoint(postbackUrl);
                    req.setMethod('POST');
                    req.setHeader('Accept', 'application/xml');

                    Http http = new Http();
                    HttpResponse res = http.send(req);

                    System.debug('Response Status: ' + res.getStatus());
                    System.debug('Response Body: ' + res.getBody());

                    Api_Log__c log = new Api_Log__c(
                        Response_Code__c = String.valueOf(res.getStatusCode()),
                        Response_Body__c = res.getBody()
                    );
                    insert log;
                }
            } catch (Exception e) {
                System.debug('[DVMWebhookJob]: Error ' + e.getMessage());
            }
            System.debug('[DVMWebhookJob]: End');
        }
    }
}

*/