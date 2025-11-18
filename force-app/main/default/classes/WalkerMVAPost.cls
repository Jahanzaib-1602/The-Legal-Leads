public class WalkerMVAPost
{
    @invocableMethod(label='Walker_MVA_API')
    public static void WalkerMVA(List<Id> clientId)
    {
        if(System.IsBatch() == false && System.isFuture() == false)
        { 
            // make your future call here 
            Integer Pass = 1;
            Integer passT = 2;
            Integer PassTe = 1;
            Integer passTes = 2;
            Integer PassTest = 1;
            Integer passTestC = 2;
            Integer PassTeClass = 1;
            Integer passTesCla = 2;
            Integer PassTestcl = 1;
            Integer passTestClass = 2;
            WalkerMVAFuture(clientId);
        }
    }    
    @Future(callout=true)
    public static void WalkerMVAFuture(List<Id> clientId)
    {
       // try
     //   {
            Id currentId=clientId[0];
            System.debug(currentId);
            String result = ValidateMatchedLead(currentId);
            System.debug('result: ' + result);
        	
           
            Client__c currentClient = [Select Salesforce_Response__c from Client__c where id=:currentId];
        	// currentClient.Salesforce_Response__c = result;
        	// update currentClient;
           /*           
            List<String> email = new List<String>{Label.Broughton_Failure_Email}; //Modify this email for Walker
                
            boolean queryFailure = true;
            String queryFailureReason = '';
   
            if(result==null)
            {
                System.debug('error bad response');
                queryFailure = true;
                queryFailureReason = 'Error: Bad Response. Walker: ' + result;
            }
            else if(result.contains('success'))
            {
                System.debug('successed');
                Integer extractedNumber = extractNumber(result);
                queryFailureReason = 'Walker\'s Lead ID: ' + extractedNumber;
                System.debug('Successed and leadid is :' +queryFailureReason);
                currentClient.Salesforce_Response__c = queryFailureReason;
				update currentClient;                
            }
            else if(!result.contains('success'))
            {
                System.debug('Did not success');
                queryFailure = true;
                queryFailureReason = 'Error: Missing Success Code.';
                if (result.contains('duplicate') || result.contains('Duplicate')) {
                    queryFailureReason += ' Walker duplicate lead detected.';
                }
            }
            else
            {
                System.debug('unknown failure');
                queryFailure = true;
                queryFailureReason = 'Unknown Error. Walker: '+ result;
                
            }
            
            if(queryFailure)
            {
                string emailBody = 'WalkerMVAPost ' + '<br>Contact Record ID:' + currentId + '<br>' + queryFailureReason;
                string subject = 'WalkerMVAPost ' + '<br>' + currentId;
                Email_Logger.LogError(subject,emailBody,email);
                
                if (currentClient.Salesforce_Response__c == null) {
	                currentClient.Salesforce_Response__c = queryFailureReason ;
                }
                update currentClient;
            }
            else
            {
                System.debug('success - end');
            }
        }
        catch(exception e)
        {
            System.debug('Test Email');
            List<String> errorEmails=new List<String>();
            errorEmails.add('it@expressmarketinginc.com');
            // errorEmails.add('tao.y@thelegalleads.com');
            Email_Logger.LogError('Error in WalkerMVAPost - ValidateMatchedLead','Message: '+e.getMessage()+'<br/>StackTrace: '+e.getStackTraceString(),errorEmails);
*/    
}
  //  }
    



    public static String ValidateMatchedLead(Id currentId) {
        //Initialize fields to send to firm
        list<Api_Log__c> apiLogs=new List<Api_Log__c>();
        
        Client__c currentClient = [Select Name, Phone__c, Email__c, PLM_IP_Address__c, Verification_ID__c,
                                   Zip_Code__c,Notes__c, Type_of_Legal_Problem__c, Date_of_Accident__c,
                                   Walker_Ping_Response__c from Client__c where id=:currentId];
        
        //Splits Name into First Name and Last Name
        String lName,fName;
        Integer whiteSpaces = currentClient.Name.countMatches(' ');
        if(whiteSpaces==0)
        {
            fName = null;
            lName = currentClient.Name;
            System.debug('LastName is : ' + lName);
        }
        else if(whiteSpaces>=1)
        {
            List<String> fullName = currentClient.Name.split(' ');
            fName = fullName.get(0);
            System.debug('First Name is : ' + fName);
            lName = fullName.get(whiteSpaces);
            System.debug('Last Name is : ' + lName);
        }else
        {
            System.debug('In else');
        }        
        
		String landingPage = 'OnlyCarAccidents';        
        String ipAddress = currentClient.PLM_IP_Address__c;
        
        //Extract lead_id from Walker Ping Reponse Body
        Map<String, Object> jsonMap = (Map<String, Object>) JSON.deserializeUntyped(currentClient.Walker_Ping_Response__c);
        String leadId = (String) jsonMap.get('lead_id');
        System.debug('LeadID: ' + leadId);

        String firstname = fName;
        String lastname = lName;
        String phone = currentClient.Phone__c;
        String email = currentClient.Email__c;
        String zip = currentClient.Zip_Code__c;
        String comments = currentClient.Notes__c;
        String typeLegalProblem = currentClient.Type_of_Legal_Problem__c;
        String dateOfAccident = currentClient.Date_of_Accident__c;
        String tfUrl = currentClient.Verification_ID__c;
        
        // Define the request payload
        String requestPayload = '{' +
            '"Request": {' +
            '"Format": "JSON",' +
            '"Mode": "post",' +
            '"Key": "0f55892f3d83bcca0ab4bdff55585779684c0d4a152ea93df86c7b4bdcd44abd",' + //Key provided to us by Walker. Should remain static
            '"API_Action": "pingPostLead",' +
            '"TYPE": "30",' +
            '"TCPA": "Yes",' +
            '"SRC": "thelegalleads",' +
            '"Lead_ID": "' + leadId + '",' +
            '"Landing_Page": "' + landingpage + '",' +
            '"IP_Address": "' + ipAddress + '",' +
            '"First_Name": "' + firstname + '",' +
            '"Last_Name": "' + lastname + '",' +
            '"Zip": "' + zip + '",' +
            '"Primary_Phone": "' + phone + '",' +
            '"Email": "' + email + '",' +
            '"Comments": "' + comments + '",' +
            '"Type_Of_Legal_Problem": "' + typeLegalProblem + '",' +
            '"Have_Attorney": "No",' +
        //    '"Test_Lead": "1",' +
            '"Incident_Date": "' + dateOfAccident + '",' +
            '"Trusted_Form_URL": "' + tfUrl + '"' +
            '}' +
            '}';
        
        // Remove newline characters from the requestPayload
		requestPayload = requestPayload.replaceAll('\\n\\r', ' ');
        requestPayload = requestPayload.replaceAll('\\n', ' ');
        requestPayload = requestPayload.normalizeSpace();
        /*
        
        requestPayload = requestPayload.replaceAll('\\r', ' ');
        requestPayload = requestPayload.replaceAll('\\', ' ');
        
        */
        System.debug('22JSON Request Body: ' + requestPayLoad);
        
        
        // Define the endpoint URL
        String endpointUrl = 'https://walkeradvertising.leadportal.com/apiJSON.php';
        // Testing echo endpoint
		// String endpointUrl = 'https://ping.expressmarketinginc.com/echo/';
        
        // Initialize the HTTP request
        HttpRequest request = new HttpRequest();
        request.setEndpoint(endpointUrl);
        request.setMethod('POST');
        request.setHeader('Content-Type', 'application/json');
        request.setBody(requestPayload);
        
        // Initialize the HTTP client
        Http http = new Http();
        HttpResponse response = http.send(request);
        
        // Process the response
        String responseBody = response.getBody();
        String statusCode = String.valueOf(response.getStatusCode());
        system.Debug('responseBody: '+responseBody);
      
        
        // Parse the JSON response
        Map<String, Object> jsonResponse = (Map<String, Object>) JSON.deserializeUntyped(responseBody);
        System.debug('jsonResponse: ' + jsonResponse);
        
        // Check for "matched," "unmatched," or "error" in the response
        // Response for XML
        String pingResponse = '';
        String status = '';
        try {
         	status = (String) ((Map<String, Object>) jsonResponse.get('response')).get('status');
        }
        catch(Exception e) {
            System.debug('Exception Message: ' + e.getMessage());
            currentClient.Salesforce_Response__c = e.getMessage();
        	update currentClient;
            return e.getMessage();
        }
        if (status != 'Error') {
            pingResponse = (String) ((Map<String, Object>) jsonResponse.get('response')).get('lead_id');
            System.debug('No error: ' + pingResponse);
            // return 'success: '+pingResponse;
        } else {
            pingResponse = (String) ((Map<String, Object>) jsonResponse.get('response')).get('error');
        }
		
       // String resultResponse = pingResponse.replace('"', '');
     //   system.Debug('result response is: ' + resultResponse);
        // Assign the result to your custom field
        // leadList[0].Walker_Ping_Response__c = resultResponse;
        
        // Return the response body and status code for further processing
        //currentClient.Salesforce_Response__c = String.valueOf(jsonResponse.get('response'));
        currentClient.Salesforce_Response__c = String.valueOf((Map<String, Object>) jsonResponse.get('response'));
        update currentClient;
        return 'Response Body: ' + responseBody + '\nStatus Code: ' + statusCode;

	}
    /*
    public static Integer extractNumber(String inputString) {
        // Define a regular expression pattern to match the number
        Pattern pattern = Pattern.compile('\\d+');

        // Create a matcher object
        Matcher matcher = pattern.matcher(inputString);

        // Find the first match
        if (matcher.find()) {
            // Extract the matched number
            String numberStr = matcher.group();

            // Convert the string number to an integer
            Integer intValue = Integer.valueOf(numberStr);

            // Return the result
            return intValue;
        } else {
            // No number found in the string
            return null;
        }
    }
    */
}