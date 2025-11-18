public class PostbackWebHookLaunchPotato {
    @invocableMethod(label='Webhook_LP')
    public static void launchPotatoWebhook(List<Id> recordIds) {
        if (!System.isBatch() && !System.isFuture()) {
            try {
                System.debug('[PostbackWebHookLaunchPotato]: Start');
                Id clientId = recordIds[0];
                launchPotatoPost(clientId); // Call future method directly
                System.debug('[PostbackWebHookLaunchPotato]: End');
            } catch (Exception e) {
                System.debug('[PostbackWebHookLaunchPotato]: Error ' + e.getMessage());
            }
        }
    }

    @future(callout=true)
    public static void launchPotatoPost(String clientId) {
        System.debug('[PostbackWebHookLaunchPotato.launchPotatoPost]: Start');
        try {
            Client__c client = [
                SELECT Id, Click_ID__c, UTM_Source__c, List_Name__c, Lead_Status__c, campaign_type__c
                FROM Client__c 
                WHERE Id = :clientId 
                LIMIT 1
            ];

            if (client != null && client.UTM_Source__c == 'LP') {
                //String apiURL = 'https://r.servetrack.swpstrack.com/aff_goal?a=lsr&goal_name=conversion&adv_id=2472&transaction_id=' + client.Click_ID__c;
                //String apiURL = 'http://r.servetrack.swpstrack.com/aff_lsr?transaction_id=' + client.Click_ID__c;
                //NEW GLOBAL POSTBACK LINK FOR LAUNCH POTATO
                String apiURL = label.Postback_Launch_Potato + client.Click_ID__c;

                Map<String, String> headers = new Map<String, String>{ 'Accept' => 'application/json' };
                ApiCaller.ApiResponse response = ApiCaller.apiCall(apiURL, 'POST', null, headers);

                Api_Log__c log = response.apiLog;
                insert log;

                System.debug('Postback to LP vendor complete: ' + response.responseBody);
            }
        } catch (Exception e) {
            System.debug('[PostbackWebHookLaunchPotato.launchPotatoPost]: Error ' + e.getMessage());
        }
        System.debug('[PostbackWebHookLaunchPotato.launchPotatoPost]: End');
    }
}