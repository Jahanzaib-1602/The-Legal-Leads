public class DVInjuryLawApi {

    @invocableMethod(label='DV_Injury_Law_API' description='This method will return the DV Injury Law API response')
    public static void campaignDVIV(List<Id> clientIds) {
        if(System.IsBatch() == false && System.isFuture() == false)
        { 
            // make your future call here 
            campaignDVIVFuture(clientIds);
        }
    }

    @future(callout=true)
    public static void campaignDVIVFuture(List<Id> clientIds) {
        try{
            Id clientId = clientIds[0];
            String result = dvCampaignRelayIV(clientId);
            System.debug('Result is : ' + result);
        }
        catch(Exception e){
            System.debug('Error in campaignDVIVFuture: ' + e.getMessage());
        }
    }

    public static String dvCampaignRelayIV(Id currentId){
        list<Api_Log__c> apilogs = new list<Api_Log__c>();

        Client__c currentClient = [SELECT Id, Name, Phone__c, First_Name__c, Last_Name__c,
        Street__c, City__c, State__c, Zip_Code__c, Lead_Order__c, Verification_ID__c,
        Salesforce_Response__c
        FROM Client__c WHERE Id = :currentId LIMIT 1];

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

        String source = 'TLL';
        String user = 'TLL1';
        String pass = 'TLL1';
        String function = 'add_lead';
        String dnc_check = 'Y';
        String campaign_dnc_check = 'Y';
        String duplicate_check = 'DUPSYS';
        String add_to_hopper = 'N';
        String hopper_local_call_time = 'Y';
        String tz_method = 'postalcode';
        String phone_code = '1';
        String phone_number = currentClient.Phone__c;
        String first_name = sanatizeValues(fName);
        String last_name = sanatizeValues(lName);
        String address1 = sanatizeValues(currentClient.Street__c);
        String city = sanatizeValues(currentClient.City__c);
        String state = sanatizeValues(currentClient.State__c);
        String postal_code = currentClient.Zip_Code__c;
        String list_id = '10603290'; // test list_id: 9999999999 10603290
        String province = 'TLL';
        String owner = 'HAIR';
        String alt_phone = currentClient.Lead_Order__c;
        String address2 = currentClient.Verification_ID__c;
        String vendor_lead_code = 'TLL_HAIR';

        String baseUrl = 'https://dv.talkitpro.com/vicidial/non_agent_api.php?';
        String url = baseUrl + 
        'source=' + source +
        '&user=' + user + 
        '&pass=' + pass + 
        '&function=' + function + 
        '&dnc_check=' + dnc_check + 
        '&campaign_dnc_check=' + campaign_dnc_check + 
        '&duplicate_check=' + duplicate_check + 
        '&add_to_hopper=' + add_to_hopper + 
        '&hopper_local_call_time=' + hopper_local_call_time + 
        '&tz_method=' + tz_method + 
        '&phone_code=' + phone_code + 
        '&phone_number=' + phone_number + 
        '&first_name=' + first_name + 
        '&last_name=' + last_name + 
        '&address1=' + address1 + 
        '&city=' + city + 
        '&state=' + state + 
        '&postal_code=' + postal_code + 
        '&list_id=' + list_id + 
        '&province=' + province + 
        '&owner=' + owner + 
        '&alt_phone=' + alt_phone + 
        '&address2=' + address2 + 
        '&vendor_lead_code=' + vendor_lead_code;

        System.debug('URL is : ' + url);
        
        //url = 'https://dv.talkitpro.com/vicidial/non_agent_api.php?source=TLL&user=TLL1&pass=TLL1&function=add_lead&dnc_check=Y&campaign_dnc_check=Y&duplicate_check=DUPSYS&add_to_hopper=N&hopper_local_call_time=Y&tz_method=postalcode&phone_code=1&phone_number=7418529636&first_name=test&last_name=tester&address1=test+street&city=test+city&state=test+state&postal_code=52807&list_id=9999999999&province=TLL&owner=HAIR&alt_phone=8018a000002mxDUAAY&address2=test&vendor_lead_code=TLL_HAIR';
        try{
            String pingUrl = 'https://ping.expressmarketinginc.com/beta/TIP/';
            String pingBody = '{"url":"'+url+'"}';
            System.debug('Ping Body is : ' + pingBody);
            Map<String,String> headers = new Map<String,String>();
            headers.put('Authorization','zTIPdf//4873gF9000banana#4');
            ApiCaller.ApiResponse getApiCall=ApiCaller.apiCall(pingUrl,'POST',pingBody, headers);
            apiLogs.add(getApiCall.apiLog);
            insert apiLogs;

            String response = getApiCall.responseBody;
            System.debug('Response is : ' + response);
            String jsonResponse = response;
            Map<String, Object> parsedResponse = (Map<String, Object>) JSON.deserializeUntyped(jsonResponse);
    
            // Access the values from the parsed response
            Boolean isError = (Boolean) parsedResponse.get('error');
            String message = (String) parsedResponse.get('message');
            Integer unixTime = Integer.valueOf(parsedResponse.get('unixtime'));
            Map<String, Object> result = (Map<String, Object>) parsedResponse.get('result');
    
            // Access the values from the nested 'result' map
            Map<String, Object> response1 = (Map<String, Object>) result.get('response');
            String responseBody = (String) response1.get('body');
            Integer responseCode = Integer.valueOf(response1.get('code'));
    
            System.debug('Response Code is : ' + responseCode);
            System.debug('Response Body is : ' + responseBody);
            // Now you can work with the parsed values as needed
            Boolean isSuccess = false;
            if(response.contains('SUCCESS')){
                isSuccess = true;
                String unwantedChars = '%3A+|%7C|\\|';
                // Remove unwanted characters
				String cleanedString = responseBody.replaceAll(unwantedChars, ' ');
                currentClient.Salesforce_Response__c = cleanedString;
                update currentClient;
            }
            else{
                isSuccess = false;
                String unwantedChars = '%3A+|%7C|\\|';
                // Remove unwanted characters
				String cleanedString = responseBody.replaceAll(unwantedChars, ' ');
                currentClient.Salesforce_Response__c = cleanedString;
                update currentClient;
                return response;
            }
            return '';
        }
        catch(Exception e){
            System.debug('Error in dvCampaignRelayIV: ' + e.getMessage());
            return e.getMessage();
        }
    }

    public static String sanatizeValues(String value){
        if(value == null){
            value = '';
            return value;
        }
        if(value.contains(' ')){
            value = value.replace(' ', '+');       
        }
        return value;
    }
}