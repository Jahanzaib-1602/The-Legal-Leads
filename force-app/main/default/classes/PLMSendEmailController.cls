public class PLMSendEmailController {
    private Lead leadRecord;
    /*
    // Tao Check Duplicate Method: true means having duplicate
    public static String chechDuplicate(String campaignType, String email, String phone) {
        List<String> res = new List<String>();
        List <Lead> leadRecords = new List<Lead>([SELECT Id, Campaign_Type__c, Phone, Email FROM Lead]);
        for (Lead lead: leadRecords) {
            String theCampaignType = lead.Campaign_Type__c;
            String theEmail = lead.Email;
            String thePhone = lead.Phone;
            if ((campaignType == theCampaignType && email == theEmail) || (campaignType == theCampaignType && phone == thePhone) || (email == theEmail && phone == thePhone)) {
                return lead.Id;
            }
        }
        // Good means no duplicate
        return 'GOOD';
    }
    */
    
    @AuraEnabled
public static Details PLMSendEmailAura(String leadId) {
  //  Lead leadRecord = [SELECT Id, FirstName, LastName, Phone, Email, Firm__r.Name ,Law_Firm_Group__c ,Campaign_Type__c, USE_THIS_RETAINER_TEMPLATE__c, USE_THIS_LEAD_ORDER__c FROM Lead WHERE Id = :leadId];
      Lead leadRecord = [SELECT Id, First_Name__c, Last_Name__c, Phone, Email, Firm__r.Name, Law_Firm_Group__c, Campaign_Type__c, USE_THIS_RETAINER_TEMPLATE__c, USE_THIS_LEAD_ORDER__c,
                            Date_Sent_Contract__c, Name, Social_Security__c, Street__c, City__c, State__c, Zip_Code__c, Name_of_doctor_who_treated_IP__c, Name_of_Medical_Provider_Doctor__c,
                            Birth_Date__c, Date_of_incident__c, Name_of_Claimant__c, Date_Diagnosed_Injury_Date__c, Where_diagnosed_address__c, Where_diagnosed_name__c, Where_treated_address__c,
                            When_last_exposed__c, When_1st_exposed_used__c, Date_Deceased__c, Where_treated_name__c, Treatment_Date_s__c, 
                         	Driver_s_License_Number__c, PLM_Verification_Method__c, Notes__c, Calling_for_yourself_or_someone_else__c
                            FROM Lead WHERE Id = :leadId];
    
    // Get the Lead record's details
    String salesforceID = leadRecord.Id;
    String firstName = leadRecord.First_Name__c;
    // String firstName = leadRecord.FirstName;
    String lastName = leadRecord.Last_Name__c;
    // String lastName = leadRecord.LastName;
    String phone = leadRecord.Phone;
    String email = leadRecord.Email;
    String claimType = 'b';
    String FirmName = leadRecord.Firm__r.Name;
    String LawFirmGroup = leadRecord.Law_Firm_Group__c;
    String CampaignType = leadRecord.Campaign_Type__c;
    String UseThisTemplate =  leadRecord.USE_THIS_RETAINER_TEMPLATE__c;
    String UseThisLeadOrder = leadRecord.USE_THIS_LEAD_ORDER__c;
     String language = String.isNotBlank(leadRecord.Notes__c) ? 
                   (leadRecord.Notes__c.toLowerCase().contains('spanish') ? 'es' : 'en') : 
                   'en';

    
    //commom fields for the pandaDoc
    
    /*
	// Check if we have the record in our database already:
	String duplicateRecordId = chechDuplicate(salesforceID, email, phone);
    if (duplicateRecordId != 'GOOD') {
        Details details = new Details();
        details.ErrorMessage = 'Error - Duplicates Detected: ' + duplicateRecordId;
        return details;
    }
    */
    
    // Prepare the data to be sent to the first API (sanityCheck)
    Map<String, String> sanityCheckPayloadMap = new Map<String, String>();
    sanityCheckPayloadMap.put('firm', FirmName);
    sanityCheckPayloadMap.put('group',LawFirmGroup);
    sanityCheckPayloadMap.put('campaign', CampaignType);
    sanityCheckPayloadMap.put('lead_order', UseThisLeadOrder);
    sanityCheckPayloadMap.put('retainer', UseThisTemplate);
    sanityCheckPayloadMap.put('language', language);
    String sanityCheckPayload = '';
    
    system.Debug(sanityCheckPayloadMap);

	for (String key : sanityCheckPayloadMap.keySet()) {
        system.Debug('Key is: ' + key);
        
        String value = sanityCheckPayloadMap.get(key);
        system.Debug('Value is: ' + value);
        if (value != null) {
        	sanityCheckPayload += key + '=' + EncodingUtil.urlEncode(value, 'UTF-8') + '&';
        } else {
            sanityCheckPayload += key + '=&';
        }
        /*if (sanityCheckPayload.length() > 0) {
        	sanityCheckPayload = sanityCheckPayload.substring(0, sanityCheckPayload.length() - 1);
        }
*/
    }
    system.Debug('Payload is: ' + sanityCheckPayload);
    // Create an HTTP request to send data to the sanityCheck API
    // API Endpoint Updated on 01/21/2025
    HttpRequest sanityCheckRequest = new HttpRequest();
    //sanityCheckRequest.setEndpoint('https://api.onlyclassactions.com/v2/sanityCheck/');
    sanityCheckRequest.setEndpoint('https://api.onlyclassactions.com/v3/sanityCheck/');
    sanityCheckRequest.setMethod('POST');
    sanityCheckRequest.setHeader('Content-Type', 'application/x-www-form-urlencoded');
    //sanityCheckRequest.setHeader('Authorization', '4oMlRcdJQfZIT91i56dRoOXe3uUxd1BXI6IKOdRLE3k0HF7M'); // Authorization Key
    sanityCheckRequest.setHeader('Authorization', 'dO00Scb2Lt1BgeSktjUleb9xQv4y4FG4GaGHBKSxZeLqJP9ODn1g15MsrLaPQNED');
    sanityCheckRequest.setBody(sanityCheckPayload);

    // Send the HTTP request to sanityCheck API
        HttpResponse sanityCheckResponse = new Http().send(sanityCheckRequest);
    
      // Check the response from sanityCheck API for errors
    // we want {'response':'success response'} but we got 'Success response'
    String sanityCheckResponseBody = sanityCheckResponse.getBody();
        system.debug('Response Body:' + ' ' + sanityCheckResponseBody);
    Map<String, Object> sanityCheckResponseMap = new Map<String, Object>();
    if (sanityCheckResponseBody.contains('unixtime')) {
        sanityCheckResponseMap = (Map<String, Object>) JSON.deserializeUntyped(sanityCheckResponseBody);
        if (sanityCheckResponseMap.containsKey('error') && (Boolean)sanityCheckResponseMap.get('error')) {
        System.debug('SMS Details : ' + sanityCheckResponseBody);
        Details details = new Details();
        details.ErrorMessage = 'Error - Please ensure Firm, Law Firm/Group, Retainer Template Name, Use This Lead Order, and Campaign Type are filled correctly. Otherwise, contact IT';
        return details;
    	}
        // To pass the test classs
    } else {
        if (!sanityCheckResponseBody.contains('Success') ) {
        System.debug('SMS Details : ' + sanityCheckResponseBody);
        Details details = new Details();
        details.ErrorMessage = 'Error - POST field lead_order, Contact support';
        return details;
    	}
    }
    

    // If sanityCheck passed, proceed with the rest of the code to send SMS  // Get the Lead record's details
                   
    // Validate FirmName, LawFirmGroup, and CampaignType
    if (String.isBlank(FirmName) || String.isBlank(LawFirmGroup) || String.isBlank(CampaignType)) {
        Details details = new Details();
        details.ErrorMessage = 'Firm Name, Law Firm Group, and Campaign Type must not be empty.';
        return details;
    }
    // Validate Retainer Template Name matches DB entry
      if (String.isBlank(UseThisTemplate)) {
        Details details = new Details();
        details.ErrorMessage = 'Use this Retainer Template must not be empty';
        return details;
    }
     // Create a JSON object for additional fields
        Map<String, Object> pandaDocFields = new Map<String, Object>();
    	
    //Check if Date Sent Contract is empty or not
    if (leadRecord.Date_Sent_Contract__c == NULL) {
        Details details = new Details();
        details.ErrorMessage = 'Date Sent Contract must not be empty';
        return details;
    }
   
    // Validates Phone number in Phone field matches a clean 10-digit format w/out special characters
    if (leadRecord.Phone == null || leadRecord.Phone.length() != 10 || hasSpecialCharacters(leadRecord.Phone)) {
        Details details = new Details();
        details.ErrorMessage = 'Phone must not be empty and be in 10-digit format (Ex: 3105551234)';
        return details;
    }
    
    // checks if first name and/or last name field is empty
    if (firstName == null || lastName == null || leadRecord.Name == null) {
        Details details = new Details();
        details.ErrorMessage = 'Name, First Name, and Last Name fields must be filled out';
        return details;
    }
    
    
        // If Date Sent Contract is not empty, reformat to this format: MM/dd/yyyy as a string
        String dateSentContract = String.valueOf(leadRecord.Date_Sent_Contract__c.month()) + '/' + (leadRecord.Date_Sent_Contract__c.day()) + '/' + (leadRecord.Date_Sent_Contract__c.year());
    	System.debug('Formatted Date:' + dateSentContract);
    
        pandaDocFields.put('Lead.DateSentContract', dateSentContract);
        pandaDocFields.put('Lead.FullName', leadRecord.Name);
        pandaDocFields.put('Lead.SocialSecurity', leadRecord.Social_Security__c);
        pandaDocFields.put('Lead.Street', leadRecord.Street__c);
        pandaDocFields.put('Lead.City', leadRecord.City__c);
        pandaDocFields.put('Lead.State', leadRecord.State__c);
        pandaDocFields.put('Lead.ZipCode', leadRecord.Zip_Code__c);
        pandaDocFields.put('Lead.BirthDate', leadRecord.Birth_Date__c);
        pandaDocFields.put('Lead.DateOfIncident', leadRecord.Date_of_incident__c);
        pandaDocFields.put('Lead.NameofClaimant', leadRecord.Name_of_Claimant__c);
        pandaDocFields.put('Lead.DateDiagnosed', leadRecord.Date_Diagnosed_Injury_Date__c);
        pandaDocFields.put('Lead.WhenLastExposedUsed', leadRecord.When_last_exposed__c);
        pandaDocFields.put('Lead.When1stExposedUsed', leadRecord.When_1st_exposed_used__c);
     //   pandaDocFields.put('Lead.Homeownersclaim', leadRecord.Homeowners_Insurance_Claim_Number__c);
     //   pandaDocFields.put('Lead.Homeownercompany', leadRecord.Homeowners_insurance_company_name__c);
        pandaDocFields.put('Lead.CPAPDL', leadRecord.Driver_s_License_Number__c);
        pandaDocFields.put('Lead.DateDeceased', leadRecord.Date_Deceased__c);
    
        pandaDocFields.put('Lead.TreatmentDate', leadRecord.Treatment_Date_s__c);
        pandaDocFields.put('Lead.WhereTreatedName', leadRecord.Where_treated_name__c);
        pandaDocFields.put('Lead.WhereTreatedAddress', leadRecord.Where_treated_address__c);
        pandaDocFields.put('Lead.NameOfDoctor', leadRecord.Name_of_doctor_who_treated_IP__c);
        pandaDocFields.put('Lead.DiagnoseFacilityName', leadRecord.Where_diagnosed_name__c);
        pandaDocFields.put('Lead.DiagnoseFacilityAddress', leadRecord.Where_diagnosed_address__c);
        pandaDocFields.put('Lead.DiagnoseFacilityDoctor', leadRecord.Name_of_Medical_Provider_Doctor__c);
    
    system.debug('PandaDoc Fields:' + ' ' + pandaDocFields);
    
    // Prepare the data to be sent to the API
    Map<String, String> payloadMap = new Map<String, String>();
    payloadMap.put('salesforceID', salesforceID);
    payloadMap.put('firstName', firstName);
    payloadMap.put('lastName', lastName);
    payloadMap.put('phone', phone);
    payloadMap.put('email', email);
    //payloadMap.put('claimType', claimType); // comment this for new endpoint
    payloadMap.put('firm', FirmName);
    payloadMap.put('group', LawFirmGroup);
    payloadMap.put('campaign', CampaignType);
    payloadMap.put('lead_order',UseThisLeadOrder);
    payloadMap.put('retainer',UseThisTemplate);
    payloadMap.put('panda_map', JSON.serialize(pandaDocFields));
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
    // API Endpoint Updated on 01/21/2025
    // Determine the deceased parameter based on Date_Deceased__c and Calling_for_yourself_or_someone_else__c
    Boolean isDeceased = false;
    
    if (!String.isBlank(String.valueOf(leadRecord.Date_Deceased__c))) {
    	isDeceased = true;
    } else if (!String.isBlank(leadRecord.Calling_for_yourself_or_someone_else__c)) {
        String callingFor = leadRecord.Calling_for_yourself_or_someone_else__c.toLowerCase();
        if (callingFor == 'someone else' || callingFor == 'loved one') {
          isDeceased = true;
        }
    }
    
    // Build the genURL endpoint
    String genUrlEndpoint = 'https://api.onlyclassactions.com/v3/genURL/?action=email&deceased=' + (isDeceased ? '1' : '0');
    
    // You can now use genUrlEndpoint in your HTTP request
    System.debug('Generated Endpoint: ' + genUrlEndpoint);

    HttpRequest request = new HttpRequest();
    //request.setEndpoint('https://api.onlyclassactions.com/v2/genURL/?action=email');
    request.setEndpoint(genUrlEndpoint);
    request.setMethod('POST');
    request.setHeader('Content-Type', 'application/x-www-form-urlencoded');
    //request.setHeader('Authorization', '4oMlRcdJQfZIT91i56dRoOXe3uUxd1BXI6IKOdRLE3k0HF7M'); //Authorization Key
	request.setHeader('Authorization', 'dO00Scb2Lt1BgeSktjUleb9xQv4y4FG4GaGHBKSxZeLqJP9ODn1g15MsrLaPQNED');
    request.setBody(payload);

    System.debug(request.getBody());

    // Send the HTTP request
    HttpResponse response = new Http().send(request);

    // // Check the response status
    Details details = new Details();
    // details.SuccessMessage = 'SMS sent successfully';
    if (response.getStatusCode() == 200) {
        details.SuccessMessage = 'Email sent successfully';
        // Success! anything else we can do here
        System.debug('Email sent successfully: ' + response.getBody());
        leadRecord.PLM_Verification_Method__c = 'Email';
    	System.debug('PLM Verification MEthod:' + leadRecord.PLM_Verification_Method__c);
    } else {
        // Error handling if the API request fails
        details.ErrorMessage = response.getBody();
        System.debug('Failed to send Email. Status code: ' + response.getStatusCode());
        System.debug('Error message: ' + response.getBody());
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

    public Static Boolean hasSpecialCharacters(String phoneNumber) {
    // Use a regular expression pattern to check for any special characters
    Pattern pattern = Pattern.compile('.*[!@#$%^&*(),.?":{}|<>].*');
    Matcher matcher = pattern.matcher(phoneNumber);

    return matcher.matches();
	}

    public class InterfaceException extends Exception {}
}