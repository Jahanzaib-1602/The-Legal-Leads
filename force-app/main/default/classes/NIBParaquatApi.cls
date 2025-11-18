public class NIBParaquatApi {

    @invocableMethod(label='NIB_PARAQUAT_API' description='This method will return the NIB Paraquat API response')
    public static void campaignNIBParaquat(List<Id> clientIds) {
        if(System.IsBatch() == false && System.isFuture() == false)
        { 
            // make your future call here 
            campaignNIBParaquatFuture(clientIds);
        }
    }

    @future(callout=true)
    public static void campaignNIBParaquatFuture(List<Id> clientIds) {
        try{
            Id clientId = clientIds[0];
            String result = nibCampaignRelayParaquat(clientId);
            System.debug('Result is : ' + result);
        }
        catch(Exception e){
            System.debug('Error in campaignDVIVFuture: ' + e.getMessage());
        }
    }

    public static String nibCampaignRelayParaquat(Id currentId){
        list<Api_Log__c> apilogs = new list<Api_Log__c>();

        Client__c currentClient = [SELECT Id, Name, Phone__c, First_Name__c, Last_Name__c, Email__c,
        Street__c, City__c, State__c, Zip_Code__c, Lead_Order__c, Verification_ID__c, Copy_of_court_docs_appointing_your_rep__c, Exposure_Mixed_Sprayed_Applied_etc__c,
        Salesforce_Response__c, How_were_you_exposed__c, When_was_IP_diagnosed__c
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

        String campaign = '66058d77b6dbea5ddfa0bf20'; // campaign id not sure Required
        String status = 'intakeinprogress'; // Required // test
        Boolean isCase = false; // Required
        String first_name = fName; // Required
        String last_name = lName; // Required
        String phone = currentClient.Phone__c; // Required
        String email = currentClient.Email__c; // Required
        
        String intake_qa_Currently_Represented_by_Another_Firm_c = 'No'; // Yes/No
        String Diagnosed_with_Parkinsons_c =  'Yes'; // No
        String Exposed_scenerios = currentClient.Exposure_Mixed_Sprayed_Applied_etc__c != null ? currentClient.Exposure_Mixed_Sprayed_Applied_etc__c : '';
        String know_exposed = currentClient.How_were_you_exposed__c != null ? currentClient.How_were_you_exposed__c : '';
        String diagnosed_six_years = currentClient.When_was_IP_diagnosed__c ; //
        String poa_copy = currentClient.Copy_of_court_docs_appointing_your_rep__c;

        // Json Payload build
        Map<String, Object> payloadMap = new Map<String, Object>();
        payloadMap.put('campaign', campaign);
        payloadMap.put('status', status);
        payloadMap.put('isCase', isCase);
        payloadMap.put('first_name', first_name);
        payloadMap.put('last_name', last_name);
        payloadMap.put('phone', phone);
        payloadMap.put('email', email);
        payloadMap.put('intake_qa_Currently_Represented_by_Another_Firm_c', intake_qa_Currently_Represented_by_Another_Firm_c);
        payloadMap.put('intake_qa_Diagnosed_with_Parkinsons_c', Diagnosed_with_Parkinsons_c);
        payloadMap.put('intake_qa_Exposed_scenerios', Exposed_scenerios);
        payloadMap.put('intake_qa_know_exposed', know_exposed);
        payloadMap.put('intake_qa_diagnosed_six_years', diagnosed_six_years);
        payloadMap.put('intake_qa_poa_copy', poa_copy);


        String jsonPayload = JSON.serialize(payloadMap);
        System.debug('Json Payload is : ' + jsonPayload);

        //String endpoint = 'https://sta.caseopp.com/api/createOpp'; // Test may change
        String endpoint = 'https://pro.caseopp.com/api/createOpp'; // Prod may change
        
        
        Map<String,String> headers = new Map<String,String>();
        headers.put('Content-Type','application/json');
        headers.put('Authorization','Bearer f1f9503c-a0c2-448c-baaf-3c96e463bc05');
        try{
            ApiCaller.ApiResponse getApiCall=ApiCaller.apiCall(endpoint,'POST',jsonPayload, headers);
            apiLogs.add(getApiCall.apiLog);
    
            String response = getApiCall.responseBody;
            System.debug('Response is : ' + response);
    
            Map<String, Object> parsedResponse = (Map<String, Object>) JSON.deserializeUntyped(response);
    
            // Access the values from the parsed response
            Boolean success = (Boolean) parsedResponse.get('success');
            String message = (String) parsedResponse.get('message');
            String nibLeadId = (String) parsedResponse.get('id');
            String error = (String) parsedResponse.get('error');
    
            System.debug('Response success is : ' + success);
            System.debug('Response nibLeadId is : ' + nibLeadId);

            if(success == true){
                currentClient.Salesforce_Response__c = nibLeadId;
                update currentClient;
            }
            else{
                currentClient.Salesforce_Response__c = 'Error - contact IT: ' + error;
                update currentClient;
            }
            insert apiLogs;
            return response;
        }
        catch(Exception e){
            currentClient.Salesforce_Response__c = 'Error - contact IT';
            update currentClient;
            insert apiLogs;
            System.debug('Error in campaignDVIVFuture: ' + e.getMessage());
            return 'Error - contact IT';
        }
    }

    // Helpers
    public static String sanatizeValues(String value){
        if(value == null){
            value = '';
            return value;
        }
        if(value.contains('"')){
            value = value.replace('"', '\"');       
        }
        return value;
    }

}