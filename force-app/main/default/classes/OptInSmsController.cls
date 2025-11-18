public class OptInSmsController {
    private Lead leadRecord;

    @AuraEnabled
    public static Details OptInSendSmsAura(String leadId, String ObjectName){
        Details details = new Details();
        System.debug('Lead Id: ' + leadId);
        System.debug('Object Name: ' + ObjectName);
    
        if(ObjectName == 'Lead'){
            Lead leadRecord = [SELECT Id, Name, Phone, SMS_Opt_In__c, Campaign_Type__c FROM Lead WHERE Id = :leadId];
            try {
                String fName, lName;
                Integer whiteSpaces = leadRecord.Name.countMatches(' ');
                if(whiteSpaces==0){
                    fName = null;
                    lName = leadRecord.Name;
                    System.debug('LastName is : ' + lName);
                }
                else if(whiteSpaces>=1){
                    List<String> fullName = leadRecord.Name.split(' ');
                    fName = fullName.get(0);
                    System.debug('First Name is : ' + fName);
                    lName = fullName.get(whiteSpaces);
                    System.debug('Last Name is : ' + lName);
                }
                else{
                    System.debug('Name In else');
                }
                String leadName = fName+' '+lName;
                
                list<Api_Log__c> apilogs = new list<Api_Log__c>();
                // prod: https://thelegalleads.my.salesforce-sites.com/snich/services/apexrest/api/v1/message
                String messageMediaUrl = Label.Message_Media_API_URL; // 'https://api.messagemedia.com/v1/messages';
                String callbackUrl = Label.Message_Media_Callback_URL; // 'https://thelegalleads--full.sandbox.my.site.com/services/apexrest/api/v1/testclass';
                String messageMediaAuthToken = Label.Message_Media_Auth_Token; // 'Basic NkZLZmpla1FjTEJUVkpyYWozMDY6Y1lXdFlCbWk2b251ekNyb00wUnRNZTFTeE04Z0xS';
                System.debug('messageMediaUrl : ' + messageMediaUrl);
                System.debug('callBackUrl : ' + callBackUrl);
                System.debug('Lead Phone : ' + leadRecord.Id);
                // [client_name], Thanks for signing up to receive information about your [campaign_type] claim. 
                // Respond “YES” to receive automated messages and calls from PLM to this number about your claim.  Consent not req’d to purchase. Reply STOP to unsubscribe.
                String tempContent = Label.Opt_In_Message_Content; 
                String content = tempContent.replace('[campaign_type]', leadRecord.Campaign_Type__c);
                content = content.replace('[client_name]', leadName);
                String tempNumber = leadRecord.Phone;
                if (!tempNumber.contains('+1')) {
                    tempNumber = '+1' + tempNumber;
                }
                String destinationNumber = tempNumber;
                String format = 'SMS';
                Boolean deliveryReport = true;
    
                // Create the JSON payload
                Map<String, Object> message = new Map<String, Object>();
                // message.put('callback_url', callbackUrl);
                message.put('content', content);
                message.put('destination_number', destinationNumber);
                message.put('format', format);
                message.put('delivery_report', deliveryReport);
    
                List<Map<String, Object>> messages = new List<Map<String, Object>>();
                messages.add(message);
    
                Map<String, Object> payload = new Map<String, Object>();
                payload.put('messages', messages);
    
                String jsonPayload = JSON.serialize(payload);
    
                System.debug('JSON Payload: ' + jsonPayload);
    
                Map<String, String> headers = new Map<String, String>();
                headers.put('Content-Type', 'application/json');
                headers.put('Authorization', messageMediaAuthToken);
    
                ApiCaller.ApiResponse getApiCall = ApiCaller.apiCall(messageMediaUrl, 'POST', jsonPayload, headers);
                apilogs.add(getApiCall.apiLog);
                insert apilogs;
    
                String response = getApiCall.responseBody;
                System.debug('Response: ' + response);
                Integer statusCode = getApiCall.statusCode;
                System.debug('Status Code: ' + statusCode);
                if(statusCode >= 200 && statusCode < 300){
                    details.SuccessMessage = 'SMS Sent Successfully to ' + destinationNumber;
                } else {
                    details.ErrorMessage = 'Error sending SMS: Contact IT';
                }
                if(leadRecord.SMS_Opt_In__c != null){
                    leadRecord.SMS_Opt_In__c = '';
                    update leadRecord;
                }
    
            } catch (Exception e) {
                System.debug('Error in OptInSendSmsAura: ' + e.getMessage());
                details.ErrorMessage = 'Error sending SMS: '+ e.getMessage();
            }
            
        }
        else if(ObjectName == 'Client__c'){
            Client__c clientRecord = [SELECT Id, Name, Phone__c, SMS_Opt_In__c, Campaign_Type__c FROM Client__c WHERE Id = :leadId];
            try {
                String fName, lName;
                Integer whiteSpaces = clientRecord.Name.countMatches(' ');
                if(whiteSpaces==0){
                    fName = null;
                    lName = clientRecord.Name;
                    System.debug('LastName is : ' + lName);
                }
                else if(whiteSpaces>=1){
                    List<String> fullName = clientRecord.Name.split(' ');
                    fName = fullName.get(0);
                    System.debug('First Name is : ' + fName);
                    lName = fullName.get(whiteSpaces);
                    System.debug('Last Name is : ' + lName);
                }
                else{
                    System.debug('Name In else');
                }
                String leadName = fName+' '+lName;
                
                list<Api_Log__c> apilogs = new list<Api_Log__c>();
                // prod: https://thelegalleads.my.salesforce-sites.com/snich/services/apexrest/api/v1/message
                String messageMediaUrl = Label.Message_Media_API_URL; // 'https://api.messagemedia.com/v1/messages';
                String callbackUrl = Label.Message_Media_Callback_URL; // 'https://thelegalleads--full.sandbox.my.site.com/services/apexrest/api/v1/testclass';
                String messageMediaAuthToken = Label.Message_Media_Auth_Token; // 'Basic NkZLZmpla1FjTEJUVkpyYWozMDY6Y1lXdFlCbWk2b251ekNyb00wUnRNZTFTeE04Z0xS';
                System.debug('messageMediaUrl : ' + messageMediaUrl);
                System.debug('callBackUrl : ' + callBackUrl);
                System.debug('Lead Phone : ' + clientRecord.Id);
                // [client_name], Thanks for signing up to receive information about your [campaign_type] claim. 
                // Respond “YES” to receive automated messages and calls from PLM to this number about your claim.  Consent not req’d to purchase. Reply STOP to unsubscribe.
                String tempContent = Label.Opt_In_Message_Content; 
                String content = tempContent.replace('[campaign_type]', clientRecord.Campaign_Type__c);
                content = content.replace('[client_name]', leadName);
                String tempNumber = clientRecord.Phone__c;
                if (!tempNumber.contains('+1')) {
                    tempNumber = '+1' + tempNumber;
                }
                String destinationNumber = tempNumber;
                String format = 'SMS';
                Boolean deliveryReport = true;
    
                // Create the JSON payload
                Map<String, Object> message = new Map<String, Object>();
                // message.put('callback_url', callbackUrl);
                message.put('content', content);
                message.put('destination_number', destinationNumber);
                message.put('format', format);
                message.put('delivery_report', deliveryReport);
    
                List<Map<String, Object>> messages = new List<Map<String, Object>>();
                messages.add(message);
    
                Map<String, Object> payload = new Map<String, Object>();
                payload.put('messages', messages);
    
                String jsonPayload = JSON.serialize(payload);
    
                System.debug('JSON Payload: ' + jsonPayload);
    
                Map<String, String> headers = new Map<String, String>();
                headers.put('Content-Type', 'application/json');
                headers.put('Authorization', messageMediaAuthToken);
    
                ApiCaller.ApiResponse getApiCall = ApiCaller.apiCall(messageMediaUrl, 'POST', jsonPayload, headers);
                apilogs.add(getApiCall.apiLog);
                insert apilogs;
    
                String response = getApiCall.responseBody;
                System.debug('Response: ' + response);
                Integer statusCode = getApiCall.statusCode;
                System.debug('Status Code: ' + statusCode);
                if(statusCode >= 200 && statusCode < 300){
                    details.SuccessMessage = 'SMS Sent Successfully to ' + destinationNumber;
                } else {
                    details.ErrorMessage = 'Error sending SMS: Contact IT';
                }
                if(clientRecord.SMS_Opt_In__c != null){
                    clientRecord.SMS_Opt_In__c = '';
                    update clientRecord;
                }
    
            } catch (Exception e) {
                System.debug('Error in OptInSendSmsAura: ' + e.getMessage());
                details.ErrorMessage = 'Error sending SMS: '+ e.getMessage();
            }
            
        }

        
        return details;
    }

    public class Details{
        @AuraEnabled
        public String ErrorMessage;
        @AuraEnabled
        public String SuccessMessage;
    }
}