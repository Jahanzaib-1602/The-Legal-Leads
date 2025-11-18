public class PostbackWebHookMaxBounty {
    @invocableMethod(label='Webhook_MB')
    public static void maxBountyWebhook(List<Id> recordIds) {
        if (!System.isBatch() && !System.isFuture()) {
            try {
                System.debug('[PostbackWebHookMaxBounty]: Start');
                Id clientId = recordIds[0];
                maxBountyPost(clientId); // Call future method directly
                System.debug('[PostbackWebHookMaxBounty]: End');
            } catch (Exception e) {
                System.debug('[PostbackWebHookMaxBounty]: Error ' + e.getMessage());
            }
        }
    }

    @future(callout=true)
    public static void maxBountyPost(String clientId) {
        System.debug('[PostbackWebHookMaxBounty.maxBountyPost]: Start');
        try {
            Client__c client = [
                SELECT Id, Click_ID__c, UTM_Source__c, List_Name__c, Lead_Status__c, campaign_type__c
                FROM Client__c 
                WHERE Id = :clientId 
                LIMIT 1
            ];

            if (client != null && client.UTM_Source__c == 'MB') {
                String apiURL = 'https://chant3rm1.com/trk/lead?mbm=15009&mbr=sale&mbd=' + client.Id + '&mbi=' + client.Click_ID__c;

                Map<String, String> headers = new Map<String, String>{ 'Accept' => 'application/json' };
                ApiCaller.ApiResponse response = ApiCaller.apiCall(apiURL, 'GET', null, headers);

                Api_Log__c log = response.apiLog;
                insert log;

                System.debug('Postback to MB vendor complete: ' + response.responseBody);
            }
        } catch (Exception e) {
            System.debug('[PostbackWebHookMaxBounty.maxBountyPost]: Error ' + e.getMessage());
        }
        System.debug('[PostbackWebHookMaxBounty.maxBountyPost]: End');
    }
}