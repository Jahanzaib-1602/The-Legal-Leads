public class MassTortStrategiesHSApi {
    @invocableMethod(label='MassTort_Campaign_HS' description='This method will return the Mass Tort Strategies Campaign Hair Straightener API response')
    public static void campaignMassTortStrategiesHS(List<Id> clientIds) {
        if(System.IsBatch() == false && System.isFuture() == false)
        { 
            // make your future call here 
            campaignMassTortHSFuture(clientIds);
        }
    }

    @future(callout=true)
    public static void campaignMassTortHSFuture(List<Id> clientIds){
        try{
            Id currentId = clientIds[0];
            System.debug('currentId: ' + currentId);
            String result = massTortCampaignRelayHS(currentId);
            System.debug('result: ' + result);
            if (result.contains('Contact IT')) {
                Client__c currentClient = [SELECT Salesforce_Response__c from Client__c WHERE Id = :currentId LIMIT 1];
                currentClient.Salesforce_Response__c = result;
                update currentClient;
            }
        }
        catch(exception e){
            Id currentId = clientIds[0];
            Client__c currentClient = [SELECT Salesforce_Response__c from Client__c WHERE Id = :currentId LIMIT 1];
            currentClient.Salesforce_Response__c = 'Contact IT: '+ e.getMessage();
            update currentClient;
        }
    }

    public static String massTortCampaignRelayHS(Id currentId){
        
        List<Api_Log__c> apiLogs = new List<Api_Log__c>();

        Client__c currentClient = [SELECT Id, Name, Salesforce_Response__c, Campaign_Type__c, Phone__c, Street__c, City__c, State__c, Zip_Code__c, Email__c, Birth_Date__c,
        Date_of_Birth__c, PLM_IP_Address__c, Verification_ID_2__c, Verification_ID__c, Served_in_Military__c, Claimant_Age_At_Diagnosis__c, Age_at_Diagnosis__c,
        Diagnosis__c, Notes__c, Qualifier_Recording__c FROM Client__c WHERE Id = :currentId LIMIT 1];

        String fName, lName;
        Integer whiteSpaces = currentClient.Name.countMatches(' ');
        if(whiteSpaces==0){
            fName = null;
            lName = currentClient.Name;
            System.debug('LastName is : ' + lName);
        }
        else if(whiteSpaces>=1){
            List<String> fullName = currentClient.Name.split(' ');
            fName = fullName.get(0);
            System.debug('First Name is : ' + fName);
            lName = fullName.get(whiteSpaces);
            System.debug('Last Name is : ' + lName);
        }
        else{
            System.debug('Name In else');
        }
        String pingUrl = 'https://balto2sf.expressmarketinginc.com/MTS/getfolder';
        Map<String,String> pingHeaders = new Map<String,String>();
        pingHeaders.put('Content-Type', 'application/json');
        pingHeaders.put('Authorization','Bearer NkZLZmpla1FjTEJUVkpyYWozMDY6Y1lXdFlCbWk2b251ekNyb00wUnRNZTFTeE04Z0xS');
        Map<String, Object> pingBody = new Map<String,Object>();
        pingBody.put('client_id', currentClient.Id);
        pingBody.put('client_name', currentClient.Name);
        pingBody.put('campaign_type', currentClient.Campaign_Type__c);
        String pingBodyString = JSON.serialize(pingBody);
        ApiCaller.ApiResponse pingApiCall = ApiCaller.apiCall(pingUrl,'POST', pingBodyString, pingHeaders);
        apiLogs.add(pingApiCall.apiLog);
        String pingResponseBody = pingApiCall.responseBody;
        System.debug('pingResponseBody: '+ pingResponseBody);
        Map<String, Object> pingResponse = (Map<String, Object>) JSON.deserializeUntyped(pingResponseBody);
        String pingResultId = (String) pingResponse.get('id') == null ? 'N/A' : (String) pingResponse.get('id');
        String pingResultUrl = (String) pingResponse.get('url') == null ? 'N/A' : (String) pingResponse.get('url');
        //String pingResultId = 'N/A';
        //String pingResultUrl = 'N/A';
        String lp_campaign_id = '668c36f81114a'; // required field
        String lp_campaign_key = 'TrgLjxGFbv9YNp4Hy2QJ'; // required field
        String lp_test = '1'; // 1 for test remove in production
        String in_military = currentClient.Served_in_Military__c == null ? 'N/A' : currentClient.Served_in_Military__c; // required field
        String illness = currentClient.Diagnosis__c == null ? 'N/A': currentClient.Diagnosis__c; // required field
        String lp_response = 'JSON'; // required field
        String first_name = fName; // required field
        String last_name = lName; // required field
        String phone_cell = currentClient.Phone__c == null ? 'N/A' : currentClient.Phone__c;
        String phone_home = currentClient.Phone__c == null ? 'N/A' : currentClient.Phone__c;
        String address = currentClient.Street__c == null ? 'N/A' : currentClient.Street__c;
        String city = currentClient.City__c == null ? 'N/A' : currentClient.City__c;
        String state = currentClient.State__c == null ? 'N/A' : currentClient.State__c;
        String zip = currentClient.Zip_Code__c == null ? 'N/A' : currentClient.Zip_Code__c;
        String country = 'USA';
        String email_address = currentClient.Email__c == null ? 'N/A' : currentClient.Email__c;
        String dob = currentClient.Birth_Date__c == null ? 'N/A' : currentClient.Birth_Date__c;
        String ip_address = currentClient.PLM_IP_Address__c == null ? 'N/A' : currentClient.PLM_IP_Address__c;
        String which_cancer = currentClient.Diagnosis__c == null ? 'N/A': currentClient.Diagnosis__c;
        String used_hair_relaxer = 'Yes';
        String description = currentClient.Notes__c == null ? 'N/A': currentClient.Notes__c;
        // String how_old_diagnosed = currentClient.Claimant_Age_At_Diagnosis__c == null ? 'N/A' : currentClient.Claimant_Age_At_Diagnosis__c;
        String how_old_diagnosed = String.valueOf(currentClient.Age_at_Diagnosis__c) == null ? 'N/A' : String.valueOf(currentClient.Age_at_Diagnosis__c);
        String jornaya_lead_id = currentClient.Verification_ID_2__c == null ? 'N/A' : currentClient.Verification_ID_2__c;
        String trusted_form_cert_id = currentClient.Verification_ID__c == null ? 'N/A' : currentClient.Verification_ID__c;
        String live_transfer_call_files = currentClient.Qualifier_Recording__c == null ? 'N/A' : currentClient.Qualifier_Recording__c;

        try{
            String apiURL = 'https://adlabx.leadspediatrack.com/post.do';
            Map<String,String> pHeader = new Map<String,String>();
   
            // post data as form data
            pHeader.put('Content-Type', 'application/x-www-form-urlencoded');

                String formData = 'lp_campaign_id=' + EncodingUtil.urlEncode(lp_campaign_id, 'UTF-8') +
                                '&lp_campaign_key=' + EncodingUtil.urlEncode(lp_campaign_key, 'UTF-8') +
                                //'&in_military=' + EncodingUtil.urlEncode(in_military, 'UTF-8') +
                                //'&illness=' + EncodingUtil.urlEncode(illness, 'UTF-8') +
                                '&lp_response=' + EncodingUtil.urlEncode(lp_response, 'UTF-8') +
                                //'&lp_test=' + EncodingUtil.urlEncode(lp_test, 'UTF-8') +
                                '&first_name=' + EncodingUtil.urlEncode(first_name, 'UTF-8') +
                                '&last_name=' + EncodingUtil.urlEncode(last_name, 'UTF-8') +
                                '&phone_home=' + EncodingUtil.urlEncode(phone_home, 'UTF-8') +
                                '&phone_cell=' + EncodingUtil.urlEncode(phone_cell, 'UTF-8') +
                                '&address=' + EncodingUtil.urlEncode(address, 'UTF-8') +
                                '&city=' + EncodingUtil.urlEncode(city, 'UTF-8') +
                                '&state=' + EncodingUtil.urlEncode(state, 'UTF-8') +
                                '&zip=' + EncodingUtil.urlEncode(zip, 'UTF-8') +
                                '&country=' + EncodingUtil.urlEncode(country, 'UTF-8') +
                                '&email_address=' + EncodingUtil.urlEncode(email_address, 'UTF-8') +
                                '&dob=' + EncodingUtil.urlEncode(dob, 'UTF-8') +
                                '&ip_address=' + EncodingUtil.urlEncode(ip_address, 'UTF-8') +
                                '&used_hair_relaxer=' + EncodingUtil.urlEncode(used_hair_relaxer, 'UTF-8') +
                                '&which_cancer=' + EncodingUtil.urlEncode(which_cancer, 'UTF-8') +
                                //'&description=' + EncodingUtil.urlEncode(description, 'UTF-8') +
                                '&how_old_diagnosed=' + EncodingUtil.urlEncode(how_old_diagnosed, 'UTF-8') +
                                '&jornaya_lead_id=' + EncodingUtil.urlEncode(jornaya_lead_id, 'UTF-8') +
                                '&live_transfer_call_files=' + EncodingUtil.urlEncode(pingResultUrl, 'UTF-8') +
                                '&trusted_form_cert_id=' + EncodingUtil.urlEncode(trusted_form_cert_id, 'UTF-8');

            System.debug('formData: ' + formData);
            ApiCaller.ApiResponse getApiCall=ApiCaller.apiCall(apiURL,'POST', formData, pHeader);
            apiLogs.add(getApiCall.apiLog);
            
            insert apiLogs;
    
            System.debug('getApiCall: ' + getApiCall);
    
            String apiSuccess;
            String apiResponseBody = getApiCall.responseBody;
            System.debug('apiResponseBody: ' + apiResponseBody);
    
            Map<String, Object> apiResponse = (Map<String, Object>) JSON.deserializeUntyped(apiResponseBody);
            String apiResult = (String) apiResponse.get('result');
            System.debug('apiResult: ' + apiResult);
            String apiLeadId = (String) apiResponse.get('lead_id');
            System.debug('apiLeadId: ' + apiLeadId);
            String apiMsg = (String) apiResponse.get('msg');
            System.debug('apiMsg: ' + apiMsg);
            // List<Object> apiErrors = (List<Object>) apiResponse.get('errors');
            // System.debug('apiErrors: ' + apiErrors);
            // String apiErrorsString = apiErrors.toString();
    
            if (apiResult == 'success') {
                currentClient.Salesforce_Response__c = apiResult + ' - ' + apiLeadId + ' - ' + apiMsg + ' - ' + pingResultId;
                update currentClient;
            }
            else if (apiResponse.get('errors') != null) {
                // Map<String, Object> apiErrors = (Map<String, Object>) apiResponse.get('errors');
                List<Object> apiErrors = (List<Object>) apiResponse.get('errors');
                System.debug('apiErrors: ' + apiErrors);
                String apiErrorsString = apiErrors.get(0).toString();
                if (apiErrorsString == 'Duplicate') {
                    currentClient.Salesforce_Response__c = 'success' +' - ' + apiLeadId + ' - ' + 'Duplicate' + ' - ' + pingResultId;
                    update currentClient;
                }
                else {
                    currentClient.Salesforce_Response__c = apiResult +' - ' + apiLeadId + ' - ' + apiMsg + ' - ' + pingResultId;
                    update currentClient;
                }

                // String apiErrorsString = apiErrors.get('error').toString();
                // if (apiErrorsString == 'Duplicate') {
                //     currentClient.Salesforce_Response__c = 'success' +' - ' + apiLeadId + ' - ' + 'Duplicate' + ' - ' + pingResultId;
                //     update currentClient;
                // }
                // else {
                //     currentClient.Salesforce_Response__c = apiResult +' - ' + apiLeadId + ' - ' + apiMsg + ' - ' + pingResultId;
                //     update currentClient;
                // }
            }
            else {
                currentClient.Salesforce_Response__c = apiResult +' - ' + apiLeadId + ' - ' + apiMsg + ' - ' + pingResultId;
                update currentClient;
            }
            return apiResult + ' - ' + apiLeadId + ' - ' + apiMsg;
        }
        catch(exception e){
            return 'Contact IT: '+ e.getMessage();
        }
    }
}