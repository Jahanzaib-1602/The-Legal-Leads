public class PostbackWebHookFlowAction {
    @invocableMethod(label='Webhook_Tywne')
    public static void postbackWebHookFlowAction(List<Id> recordIds) {
        if(System.IsBatch() == false && System.isFuture() == false){
            try{
                System.debug('[PostbackWebHookFlowAction]: Start');
                List<Client__c> client = [SELECT Id, Click_ID__c, List_Name__c FROM Client__c WHERE Id =: recordIds[0]];
                if(client.size() > 0){
                    List<CronTrigger> ctClient = [SELECT Id FROM CronTrigger WHERE CronJobDetail.Name =: client[0].Click_ID__c+'_client' LIMIT 1];
                    if (ctClient.size() > 0) {
                        System.debug('Client Tywne Trigger Exists: '+ ctClient);
                        System.abortJob(ctClient[0].Id);
                    }
                    String cronStr;
                    if(client[0].List_Name__c == 'ZT - Gen Cancer'){
                        cronStr = getScheduleTimeInMin(1);
                    }
                    else{
                        cronStr = getScheduleTime(5);
                    }
                    // cronStr = getScheduleTime();
                    String jobId = System.schedule(client[0].Click_ID__c+'_client', cronStr, new PostBackWebhook(client[0].Id,0)); // 0 is for client postback ping
                    System.debug('New Client Tywne Trigger: '+ jobId + ' for: '+ cronStr);
                }
                System.debug('[PostbackWebHookFlowAction]: End');
            } 
            catch(Exception e){
                System.debug('[PostbackWebHookFlowAction]: Error '+e.getMessage());
            }
        }
    }

    public static string getScheduleTime(Integer days) {
        Datetime dt = Datetime.now().addDays(days);
        // Datetime dt = Datetime.now().addMinutes(2);
        String seconds = String.valueOf(dt.second());
        String minutes = String.valueOf(dt.minute());
        String hours = String.valueOf(dt.hour());
        String day = String.valueOf(dt.day());
        String month = String.valueOf(dt.month());
        String year = String.valueOf(dt.year());
        String cronStr = seconds + ' ' + minutes + ' ' + hours + ' ' + day + ' ' + month + ' ? ' + year;
        return cronStr;
    }

    public static string getScheduleTimeInMin(Integer mins) {
        Datetime dt = Datetime.now().addMinutes(mins);
        String seconds = String.valueOf(dt.second());
        String minutes = String.valueOf(dt.minute());
        String hours = String.valueOf(dt.hour());
        String day = String.valueOf(dt.day());
        String month = String.valueOf(dt.month());
        String year = String.valueOf(dt.year());
        String cronStr = seconds + ' ' + minutes + ' ' + hours + ' ' + day + ' ' + month + ' ? ' + year;
        return cronStr;
    }

    @future(callout=true)
    public static void post(String id){
        System.debug('[PostbackWebHookFlowAction.post]: Start');
        try{
            String apiURL = '';
            List<Client__c> client = [SELECT Id, Click_ID__c FROM Client__c WHERE Id =: id and (Click_ID__c != null or Click_ID__c != '') and Lead_Status__c = 'Approved'
            and List_Name__c = 'SM - Ozempic'];
            if(client.size() != 0){
                apiURL = 'https://smg.api.twyne.io/lo/conversion?clickid=' + client[0].Click_ID__c;
            }
            else{
                client = [SELECT Id, Click_ID__c, UTM_Source__c FROM Client__c WHERE Id =: id and (Click_ID__c != null or Click_ID__c != '') and Lead_Status__c = 'Approved'];
                if (client.size() != 0 && client[0].UTM_Source__c == 'HasT') {
                    apiURL = 'https://postback.hastraffic.com/?clickid='+client[0].Click_ID__c+'&revenue=350&aid=10163';
                }
                else{
                    client = [SELECT Id, Click_ID__c FROM Client__c WHERE Id =: id and (Click_ID__c != null or Click_ID__c != '') and Lead_Status__c = 'Approved' 
                    and (List_Name__c = 'SM - AFFF' or List_Name__c = 'SM - Uterine')];
                    if(client.size() != 0){
                        apiURL = 'https://smg.api.twyne.io/lead/convert?clickid=' + client[0].Click_ID__c;
                    }
                    else{
                        client = [SELECT Id, Click_ID__c FROM Client__c WHERE Id =: id and (Click_ID__c != null or Click_ID__c != '') and Lead_Status__c = 'Approved' 
                                    and (List_Name__c = 'ZT - Gen Cancer')];
                        if(client.size() != 0){
                            apiURL = 'https://monetize.zeeto.io/postback/'+client[0].Click_ID__c+'?ze=e4&zr=100';
                            Map<String,String> headers=new Map<String,String>();
                            headers.put('Accept','application/json');
                            ApiCaller.ApiResponse getApiCall=ApiCaller.apiCall(apiURL,'GET',null,headers); // Debate on this
                            list<Api_Log__c> apiLogs=new List<Api_Log__c>();
                            apiLogs.add(getApiCall.apiLog);
                            System.debug('response Api call: '+getApiCall);
                            String apiSuccess;
                            String apiResponseBody = getApiCall.responseBody;
                            System.debug('APIResponse Body:' + apiResponseBody);
                            insert apiLogs;
                            System.debug('[PostbackWebHookFlowAction.post]: End');
                            return;
                        }
                        else{
                            return;
                        }
                    }
                }
            }
            ApiCaller.ApiResponse getApiCall=ApiCaller.apiCall(apiURL,'GET','',new Map<String,String>()); // Debate on this
            list<Api_Log__c> apiLogs=new List<Api_Log__c>();
            apiLogs.add(getApiCall.apiLog);
            System.debug('response Api call: '+getApiCall);
            String apiSuccess;
            String apiResponseBody = getApiCall.responseBody;
            System.debug('APIResponse Body:' + apiResponseBody);
            insert apiLogs;
            System.debug('[PostbackWebHookFlowAction.post]: End');
        }
        catch(Exception e){
            System.debug('[PostbackWebHookFlowAction.post]: Error '+e.getMessage());
        }
    }
}