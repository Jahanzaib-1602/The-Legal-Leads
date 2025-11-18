public class PostbackWebHookShift44 {
  @InvocableMethod(label='Webhook_S44')
  public static void launchWebhook(List<Id> recordIds) {
    if (!System.isBatch() && !System.isFuture()) {
      for (Id clientId : recordIds) {
        System.enqueueJob(new Shift44WebhookJob(clientId));
      }
    }
  }

  public class Shift44WebhookJob implements Queueable, Database.AllowsCallouts {
    private Id clientId;

    public Shift44WebhookJob(Id clientId) {
      this.clientId = clientId;
    }

    public void execute(QueueableContext context) {
      System.debug('[Shift44WebhookJob] Starting job for Client ID: ' + clientId);

      try {
        Client__c client = [
          SELECT Id, Click_ID__c, UTM_Source__c
          FROM Client__c
          WHERE Id = :clientId
          LIMIT 1
        ];

        if (client != null && client.UTM_Source__c == 'S44') {
          String clickId = EncodingUtil.urlEncode(client.Click_ID__c, 'UTF-8');

          String postbackUrl = 'https://www.qu4e6gsk.com/?nid=323&transaction_id=' + clickId;

          HttpRequest req = new HttpRequest();
          req.setEndpoint(postbackUrl);
          req.setMethod('POST');
          req.setHeader('Accept', 'application/xml');
          // Create JSON body
          Map<String, Object> bodyMap = new Map<String, Object>();
          bodyMap.put('clickId', client.Click_ID__c);
          bodyMap.put('message', 'Postback sent');
          String jsonBody = JSON.serialize(bodyMap);

          req.setBody(jsonBody);

          Http http = new Http();

          List<Api_Log__c> logs = new List<Api_Log__c>();

          try {
            HttpResponse res = http.send(req);

            String responseBody = res.getBody();
            Integer maxLength = 10000;
            if (responseBody != null && responseBody.length() > maxLength) {
              responseBody = responseBody.substring(0, maxLength) + ' [TRUNCATED]';
            }

            logs.add(
              new Api_Log__c(
                Endpoint__c = postbackUrl,
                Method_Type__c = 'POST',
                Response_Code__c = String.valueOf(res.getStatusCode()),
                Response_Body__c = responseBody
              )
            );

            System.debug('Shift44 Webhook → status ' + res.getStatusCode());
          } catch (Exception e) {
            logs.add(
              new Api_Log__c(
                Endpoint__c = postbackUrl,
                Method_Type__c = 'POST',
                Response_Code__c = 'Exception',
                Response_Body__c = e.getMessage()
              )
            );
            System.debug('Callout exception: ' + e.getMessage());
          }

          if (!logs.isEmpty()) {
            insert logs;
          }
        } else {
          System.debug(
            '[Shift44WebhookJob] Client not qualified for Shift44 webhook (missing UTM_Source__c = S44)'
          );
        }
      } catch (Exception e) {
        System.debug('[Shift44WebhookJob] Error processing webhook: ' + e.getMessage());
      }

      System.debug('[Shift44WebhookJob] Job Done');
    }
  }
}