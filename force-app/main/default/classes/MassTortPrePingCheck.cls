public class MassTortPrePingCheck {
	@invocableMethod(label='MassTort_Campaign_CampL_PrePing' description='This method will return the Mass Tort Strategies Campaign Camp L Pre Ping response')
    public static void campaignMassTortStrategiesCampLPrePing(List<Id> clientIds) {
        if(System.IsBatch() == false && System.isFuture() == false)
        { 
            // make your future call here 
            campaignMassTortCampLPrePingFuture(clientIds);
        }
    }

    @future(callout=true)
    public static void campaignMassTortCampLPrePingFuture(List<Id> clientIds){
        try{
            Id currentId = clientIds[0];
            System.debug('currentId: ' + currentId);
            String result = massTortCampaignRelayCampLPrePing(currentId);
            System.debug('result: ' + result);
            if (result.contains('Contact IT')) {
                Lead currentClient = [SELECT Pre_Ping_Response__c from Lead WHERE Id = :currentId LIMIT 1];
                currentClient.Pre_Ping_Response__c = result;
                update currentClient;
            }
        }
        catch(exception e){
            Id currentId = clientIds[0];
            Client__c currentClient = [SELECT Pre_Ping_Response__c from Client__c WHERE Id = :currentId LIMIT 1];
            currentClient.Pre_Ping_Response__c = 'Contact IT: '+ e.getMessage();
            update currentClient;
        }
    }

    public static String massTortCampaignRelayCampLPrePing(Id currentId){
        
        List<Api_Log__c> apiLogs = new List<Api_Log__c>();

        Lead currentClient = [SELECT Id, Phone, Email, Campaign_Type__c, Pre_Ping_Response__c
        FROM Lead WHERE Id = :currentId LIMIT 1];

        String lp_campaign_id; // required field
        String lp_campaign_key; // required field
        switch on currentClient.Campaign_Type__c {
            when 'Camp Lejeune' {
                lp_campaign_id = '6647ae97a6f53';
                lp_campaign_key = 'gZ74WFBxhD9rcPLX3dwY';
            }
            when 'Roundup' {
                lp_campaign_id = '664baa356dfc7';
                lp_campaign_key = 'kG4VyTvZcjPDMfg6BC9r';
            }
            when 'Hair Products' {
                lp_campaign_id = '668c36f81114a';
                lp_campaign_key = 'TrgLjxGFbv9YNp4Hy2QJ';
            }
            when else {
                currentClient.Pre_Ping_Response__c = 'Campaign Type Invalid for Pre Ping';
                update currentClient;
                return 'Campaign Type Invalid for Pre Ping';
            }
        }
        //String lp_test = '1'; // 1 for test remove in production
        String phone_cell = currentClient.Phone == null ? 'N/A' : currentClient.Phone;
        if(phone_cell.contains('+1')){
            phone_cell = phone_cell.replace('+1', '');
        }
        String email_address = currentClient.Email == null ? 'N/A' : currentClient.Email;

        try{
            String apiURL = 'https://adlabx.leadspediatrack.com/dup-check.do';
            Map<String,String> pHeader = new Map<String,String>();
   
            // post data as form data
            pHeader.put('Content-Type', 'application/x-www-form-urlencoded');

                String formData = 'lp_campaign_id=' + EncodingUtil.urlEncode(lp_campaign_id, 'UTF-8') +
                                '&lp_campaign_key=' + EncodingUtil.urlEncode(lp_campaign_key, 'UTF-8') +
                                //'&lp_test=' + EncodingUtil.urlEncode(lp_test, 'UTF-8') +
                                '&phone_home=' + EncodingUtil.urlEncode(phone_cell, 'UTF-8') +
                                '&email_address=' + EncodingUtil.urlEncode(email_address, 'UTF-8');

            System.debug('formData: ' + formData);
            ApiCaller.ApiResponse getApiCall=ApiCaller.apiCall(apiURL,'POST', formData, pHeader);
            apiLogs.add(getApiCall.apiLog);
            
            insert apiLogs;
    
            System.debug('getApiCall: ' + getApiCall);
    
            String apiSuccess;
            String apiResponseBody = getApiCall.responseBody;
            System.debug('apiResponseBody: ' + apiResponseBody);
    
            Map<String, Object> apiResponse = (Map<String, Object>) JSON.deserializeUntyped(apiResponseBody);
            Boolean apiResult = (Boolean) apiResponse.get('duplicate');
            System.debug('apiResult: ' + apiResult);
            String apiLeadId = (String) apiResponse.get('id');
            System.debug('apiLeadId: ' + apiLeadId);
            String apiMsg = (String) apiResponse.get('message');
            System.debug('apiMsg: ' + apiMsg);
            // List<Object> apiErrors = (List<Object>) apiResponse.get('errors');
            // System.debug('apiErrors: ' + apiErrors);
            // String apiErrorsString = apiErrors.toString();
    
            if (apiResult == false) {
                currentClient.Pre_Ping_Response__c = 'success' + ' - ' + apiLeadId + ' - ' + apiMsg;
                update currentClient;
            } else {
                currentClient.Pre_Ping_Response__c = 'Duplicate' +' - ' + apiLeadId + ' - ' + apiMsg;
                update currentClient;
            }
            return apiResult + ' - ' + apiLeadId + ' - ' + apiMsg;
        }
        catch(exception e){
            return 'Contact IT: '+ e.getMessage();
        }
    }
}