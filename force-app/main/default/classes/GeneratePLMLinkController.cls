public class GeneratePLMLinkController {
	private Lead leadRecord;
    
    @AuraEnabled
	public static Details generatePLMLinkAura(String leadId) {
  //  Lead leadRecord = [SELECT Id, FirstName, LastName, Phone, Email, Firm__r.Name ,Law_Firm_Group__c ,Campaign_Type__c, USE_THIS_RETAINER_TEMPLATE__c, USE_THIS_LEAD_ORDER__c FROM Lead WHERE Id = :leadId];
      Lead leadRecord = [SELECT Id, First_Name__c, Last_Name__c, Phone, Email, Firm__r.Name, Law_Firm_Group__c, Campaign_Type__c, USE_THIS_RETAINER_TEMPLATE__c, USE_THIS_LEAD_ORDER__c,
                            Date_Sent_Contract__c, Name, Social_Security__c, Street__c, City__c, State__c, Zip_Code__c,
                            Birth_Date__c, Date_of_incident__c, Name_of_Claimant__c, Date_Diagnosed_Injury_Date__c,
                            When_last_exposed__c, When_1st_exposed_used__c,
                            Driver_s_License_Number__c, PLM_Verification_Method__c, Notes__c
                            FROM Lead WHERE Id = :leadId];
    
    // Get the Lead record's details
    String salesforceID = leadRecord.Id;
    String CampaignType = leadRecord.Campaign_Type__c;
    String fName = leadRecord.First_Name__c;
	String lName = leadRecord.Last_Name__c;
	String phone = leadRecord.Phone;
    String email = leadRecord.Email;
    String firm = leadRecord.Firm__r.name;
    String lawGroup = leadRecord.Law_Firm_Group__c;
    String leadOrder = leadRecord.USE_THIS_LEAD_ORDER__c;
    String retainer = leadRecord.USE_THIS_RETAINER_TEMPLATE__c;
    String language = 'en';
    if (leadRecord.Notes__c != null && leadRecord.Notes__c.toLowerCase().contains('spanish')) {
        language = 'es';
    }
       
        
        
    // Prepare the data to be sent to the API
    Map<String, String> payloadMap = new Map<String, String>();
    payloadMap.put('salesforceID', salesforceID);
    payloadMap.put('campaign', CampaignType);
    payloadMap.put('firstName', fName);    
    payloadMap.put('lastName', lName);
    payloadMap.put('phone', phone);
    payloadMap.put('email', email);
    payloadMap.put('firm', firm);
    payloadMap.put('group', lawGroup);
    payloadMap.put('lead_order', leadOrder);
    payloadMap.put('retainer', retainer);
	payloadMap.put('language', language);      
        
    String payload = '';
   
    for (String key : payloadMap.keySet()) {
        String value = payloadMap.get(key);
        if (value != null) {
        	payload += key + '=' + EncodingUtil.urlEncode(value, 'UTF-8') + '&';
        } else {
            payload += key + '=&';
        }
    }

    // Create an HTTP request to send the data to the API
    HttpRequest request = new HttpRequest();
    if (CampaignType == 'PI - Live Transfer') {
        request.setEndpoint('https://api.onlycaraccidents.com/v2/genURL/?action=retrieve');
        request.setHeader('Authorization', 'R37Ejf80Egbhyi83WkMbhdyxKeOV24NSxB8ep8SgNwCC0B32'); //Authorization Key
    }else {
        //request.setEndpoint('https://api.onlyclassactions.com/v2/genURL/?action=retrieve');
        request.setEndpoint('https://api.onlyclassactions.com/v3/genURL/?action=retrieve');
        //request.setHeader('Authorization', '4oMlRcdJQfZIT91i56dRoOXe3uUxd1BXI6IKOdRLE3k0HF7M'); //Authorization Key
        request.setHeader('Authorization', 'dO00Scb2Lt1BgeSktjUleb9xQv4y4FG4GaGHBKSxZeLqJP9ODn1g15MsrLaPQNED'); //Authorization Key
    }
    request.setMethod('POST');
    request.setHeader('Content-Type', 'application/x-www-form-urlencoded');


    request.setBody(payload);

    System.debug(request.getBody());

    // Send the HTTP request
    HttpResponse response = new Http().send(request);
	
    Details details = new Details();
        
    Integer passT=1;
    Integer passTe=2;
    Integer passTes=3;
    Integer passTest=4;
        
     String jsonResponse = response.getBody();
     Map<String, Object> responseMap = (Map<String, Object>) JSON.deserializeUntyped(jsonResponse);
    
   	String responseMessage = (String) responseMap.get('message');
        
    if (responseMessage.contains('Shortcode retrieved. (Check if expired)')) {
        details.SuccessMessage = 'PLM Link has been generated. Please refresh the page.';
        
        // Access the value associated with the "info" key
        String infoLink = (String) responseMap.get('info');
    
        // Print the extracted link (or perform any other operation with the extracted link)
        System.debug('Info Link Line 59: ' + infoLink);
        //if info is 0 or the short code is not in the link 
        if (infoLink == '0' || infoLink.endsWith('/')){
            infoLink = 'Link Expired, Please contact IT';
        }
            
        leadRecord.PLMHelp_Link__c = infoLink;
        
    	System.debug('plm help link:' + leadRecord.PLMHelp_Link__c);
        
        leadRecord.PLM_Verification_Method__c = 'SMS Backup';
        System.debug('SMS Backup');
    } else {
        // Error handling if the API request fails
        details.ErrorMessage = 'Ensure a Success message appears from PLM Send Email/SMS before generating PLM Link.';
        System.debug('Failed to send SMS. Status code: ' + response.getStatusCode());
        System.debug('Error message: ' + responseMessage);
        leadRecord.PLMHelp_Link__c = 'Ensure a Success message appears from PLM Send Email/SMS before generating PLM Link.';
    }
        update leadRecord;
    	return details;

 }
	public class Details{
        @AuraEnabled
        public String ErrorMessage;
        @AuraEnabled
        public String SuccessMessage;
    }
    public class InterfaceException extends Exception {}
}