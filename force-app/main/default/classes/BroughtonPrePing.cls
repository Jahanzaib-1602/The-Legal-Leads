public class BroughtonPrePing {
    @invocableMethod(label='BroughtonPrePing')
    public static void prePing(List<Id> clientId)
    {
        if(System.IsBatch() == false && System.isFuture() == false)
        { 
            // make your future call here 
            prePingFuture(clientId[0]);
        }
        
    }
    @Future(callout=true)
    public static void prePingFuture(Id prospectId) {
        Id currentId=prospectId;
        System.debug(currentId);
        try {
            Lead currentClient = [Select Pre_Ping_Response__c from Lead where id=:currentId];
            ApiCaller.ApiResponse resultResponse = prePingCheck(currentID);
            System.debug('Response body: ' + resultResponse.responseBody);
            // Deal with each cases. BP preping instructions can be found here:https://docs.google.com/document/d/1iEuAPu2BvuwAHRQ-cLvmxoNExvy9tKTIxg7cOSK_fMc/edit
            Integer statusCode = resultResponse.statusCode;
            Map<String, Object> resultMap = (Map<String, Object>)JSON.deserializeUntyped(resultResponse.responseBody);
            // Success:
            if (statusCode == 200) {
                String responseBody = resultResponse.responseBody;
                // BP's body has success field?
                if (!resultResponse.responseBody.contains('success') && !responseBody.contains('Success')) {
                    currentClient.Pre_Ping_Response__c='BP\'s API does not contain success';
                } else {
                    String successValue = (String)resultMap.get('success');
                    String duplicateStatus = (String)resultMap.get('duplicate');
                    String duplicate = (duplicateStatus == 'true') ? 'DUPLICATE' : 'no duplicate';
                    //currentClient.Pre_Ping_Response__c = 'Check is ' + successValue + ' with duplicate status: ' + duplicate;
                    currentClient.Pre_Ping_Response__c = duplicate;
                }
            // Failed
            } else {
                String titile = (String)resultMap.get('title');
                String detail = (String)resultMap.get('detail');
                currentClient.Pre_Ping_Response__c = titile + 'Detail: ' + detail;
            }
            update currentClient;
        }
        catch(exception e) {
            List<String> errorEmails=new List<String>();
            /*
            errorEmails.add('michael.b@thelegalleads.com');
            errorEmails.add('tao.y@thelegalleads.com');
            errorEmails.add('shrey.p@thelegalleads.com');
            Email_Logger.LogError('Error in BroughtonPrePing - prePingFuture','Message: '+e.getMessage()+'<br/>StackTrace: '+e.getStackTraceString(),errorEmails);
            // currentClient.Pre_Ping_Response__c = 'BroughtonPrePing Apex Error!';
            // */
        }
    }
    
    
    // Update API Log and generate response from Broughton
    public static ApiCaller.ApiResponse prePingCheck(Id currentID) {
        list<Api_Log__c> apiLogs=new List<Api_Log__c>();
        Lead currentClient =[Select Phone, Campaign_Type__c from Lead where id=:currentId];
        String cleanedPhone = phoneFormatt(currentClient.Phone);
        String token = Label.Broughton_Token;
        String campaignType = currentClient.Campaign_Type__c;
        
        // Create mapping of our campaignTypes to Broughton's CaseTypes
		Map<String, String> campaignTypeMap = new Map<String, String>{
    		'Talcum' => 'Talcum Powder',
    		'Hair Products' => 'Hair Relaxer',
            'CPAP' => 'CPAP Machine',
            'AFFF' => 'Firefighting Foam',
            'PFAS' => 'PFAS Contamination',
            'NEC' => 'Infant Formula NEC',
            'Catheter' => 'PowerPort'
		};
            
        // Check if the campaignType exists in the map, then update it
        if (campaignTypeMap.containsKey(campaignType)) {
            campaignType = campaignTypeMap.get(campaignType);
        }
        
        String docBody = '{"token":"'+token+'","phone":"'+cleanedPhone+'","caseType":"'+campaignType+'"}';
        System.debug('DocBody: ' + docBody);
        String apiURL = 'https://marketingapi.broughtonpartners.com/services/apexrest/intakesPreCheck';
        Map<String,String> pHeader = new Map<String,String>();
        pHeader.put('content-type','application/json');
        ApiCaller.ApiResponse getApiCall=ApiCaller.apiCall(apiURL,'POST',docBody,pHeader);
        apiLogs.add(getApiCall.apiLog);
        insert apiLogs;
        System.debug(getApiCall);
        return getApiCall;
    }
    
    
    public static String phoneFormatt(String originalPhone) {
        // corner case:
        if (originalPhone == null || originalPhone.length() == 0) {
            return originalPhone;
        }
        // General Case:
        String cleanedPhoneNumber = originalPhone.replaceAll('[^\\d]', '');
        return cleanedPhoneNumber;
    }
}