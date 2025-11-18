public with sharing class millimanForClientObject {
    private static final String OAUTH_URL = Label.Milliman_OAuth_URL;
    private static final String CLIENT_ID = Label.Milliman_Client_ID;
    private static final String CLIENT_SECRET = Label.Milliman_Client_Secret;

    private static final String CREATE_CASE_URL = Label.Milliman_Create_Case_URL;
    private static final String GET_CASE_URL = Label.Milliman_Get_Case_URL;
    private static final String Account_Name = Label.Milliman_Account_Name;


    private static String accessToken;
    private static Long tokenExpiry;

    //Authentication:
    private static void authenticate() {
        if (accessToken != null && tokenExpiry != null && tokenExpiry > DateTime.now().getTime()) {
            return; // Reuse valid token
        }

        // Construct Basic Auth header
        String credentials = CLIENT_ID + ':' + CLIENT_SECRET;
        String encodedCreds = EncodingUtil.base64Encode(Blob.valueOf(credentials));

        HttpRequest req = new HttpRequest();
        req.setEndpoint(OAUTH_URL);
        req.setMethod('POST');
        req.setHeader('Authorization', 'Basic ' + encodedCreds);
        req.setHeader('Content-Type', 'application/x-www-form-urlencoded');
        req.setBody('grant_type=client_credentials');

        Http http = new Http();
        HttpResponse res = http.send(req);

        if (res.getStatusCode() == 200) {
            Map<String, Object> response = (Map<String, Object>) JSON.deserializeUntyped(res.getBody());
            accessToken = (String) response.get('access_token');
            Integer expiresIn = (Integer) response.get('expires_in');
            tokenExpiry = DateTime.now().addSeconds(expiresIn - 60).getTime(); // Buffer time
        } else {
            throw new AuraHandledException('OAuth error: ' + res.getStatus() + ' - ' + res.getBody());
        }
    }
 

    @AuraEnabled
    public static String createCaseViaApi(Id recordId) {
        authenticate();

        // Query Salesforce Lead object
        Client__c client = [
            SELECT Id, first_name__c, last_name__c, Birth_Date__c, Campaign_Type__c, Gender__c, Zip_Code__c, IRIX_Case_ID__c, Social_Security__c  
            FROM Client__c 
            WHERE Id = :recordId
            LIMIT 1
        ];

        // Return if case already exists
            if (String.isNotBlank(client.IRIX_Case_ID__c)) {
                return client.IRIX_Case_ID__c;
            }

        //Gender Handling for API
        String genderVal;
        if (client.Gender__c == 'Male') {
            genderVal = 'm';
        } else if (client.Gender__c == 'Female') {
            genderVal = 'f';
        } else {
            throw new AuraHandledException('Invalid gender on lead. Must be Male or Female.');
        }
        
        //Date of Birth handling for API
            String formattedDob;
            if (String.isNotBlank(client.Birth_Date__c)) {
                if (client.Birth_Date__c.contains('/')) {
                    List<String> parts = client.Birth_Date__c.split('/');
                    if (parts.size() == 3) {
                        String mm = (parts[0].length() == 1 ? '0' + parts[0] : parts[0]);
                        String dd = (parts[1].length() == 1 ? '0' + parts[1] : parts[1]);
                        String yyyy = parts[2];
                        formattedDob = yyyy + '-' + mm + '-' + dd;
                    }
                } else if (client.Birth_Date__c.contains('-')) {
                    // Case when it might already be in YYYY-MM-DD format
                    formattedDob = client.Birth_Date__c;
                }
            }
            
            if (String.isBlank(formattedDob)) {
                throw new AuraHandledException('Invalid or missing birth date. Please format as MM/DD/YYYY or YYYY-MM-DD.');
            }

        
        //Individual Field Checks for API
        if (String.isBlank(client.first_name__c) ||
            String.isBlank(client.last_name__c) ||
            String.isBlank(client.Gender__c) ||
            String.isBlank(client.Campaign_Type__c) ||
		    (String.isBlank(client.Zip_Code__c))
           ) 
        {
        
            throw new AuraHandledException('Missing required field(s). Please ensure all key fields (First Name, Last Name, DOB, Gender, Zipcode or vis-zip list, Campaign Type) are filled.');
        }
 
		// Build request and make API Call
        HttpRequest req = new HttpRequest();
        req.setEndpoint(CREATE_CASE_URL);
        req.setMethod('POST');
        req.setHeader('Authorization', 'Bearer ' + accessToken);
        req.setHeader('Content-Type', 'text/json');

        req.setBody(JSON.serialize(new Map<String, Object>{
            'criteriaSetName' => client.Campaign_Type__c == 'Depo Birth Control' ? 'Depo-Provera' : client.Campaign_Type__c,
            'accountName'    => Account_Name,
            'orderReference' => string.ValueOf(client.Id).right(15),
            'person' => new Map<String, Object>{
                'firstName'   => client.first_name__c,
                'lastName'    => client.last_name__c,
                'dateOfBirth' => formattedDob,                                       
                'gender'      => genderVal,
			 	'zipCode1'    => client.Zip_Code__c,
                'zipCode2'    => '',  //zip2,
                'zipCode3'    => '',   //zip3,
                'zipCode4'    => '',   //zip4,     
                'ssn'         => ''
                //'ssn'         => lead.vis_ssn__c
                //'ssn'         => (lead.vis_ssn__c.toLowerCase().contains('x')) ? '' : lead.vis_ssn__c
                //'ssn'         => '993797701'  //( With Round up this is a MATCH SSN -> GREEN)
                //'ssn'         => '994332294' // ( With Round up, this is a PARTIAL MATCH SSN -> YELLOW)
                //'ssn'         => '994005363' // (With Depo, this is a NO MATCH SSN -> GREY)
                    
                }
            }    
        ));
        
System.debug('Sending body: ' + req.getBody());
System.debug('Headers: ' + req.getHeader('Content-Type'));


        Http http = new Http();
        HttpResponse res = http.send(req);

        if (res.getStatusCode() == 200 || res.getStatusCode() == 201) {
            Map<String, Object> body = (Map<String, Object>) JSON.deserializeUntyped(res.getBody());
            if (body == null || !body.containsKey('orderTrackingId')) {
                throw new AuraHandledException('Missing orderTrackingId in response: ' + res.getBody());
            }

            String orderTrackingId = (String) body.get('orderTrackingId');
            // Step 4: Save orderTrackingId on Lead record
                client.IRIX_Case_ID__c = orderTrackingId;
                update client;

            System.debug('Order Tracking ID: ' + orderTrackingId);
            return orderTrackingId;

            
                } else {
                String rawBody = res.getBody();
                    try {
                        Map<String, Object> errorObj = (Map<String, Object>) JSON.deserializeUntyped(rawBody);
                    
                        String errorMessage = '';
                        if (errorObj.containsKey('errorMessage')) {
                            errorMessage = (String) errorObj.get('errorMessage');
                        } else if (errorObj.containsKey('message')) {
                            errorMessage = (String) errorObj.get('message');
                        } else {
                            errorMessage = 'Unknown error';
                        }
                    
                        String errorCode = errorObj.containsKey('errorCode') ? String.valueOf(errorObj.get('errorCode')) : 'N/A';
                        String trackingId = (String) errorObj.get('errorTrackingId');
                    
                        throw new AuraHandledException(
                            'API Error [' + errorCode + ']: ' + errorMessage +
                            (String.isNotBlank(trackingId) ? ' (Tracking ID: ' + trackingId + ')' : '')
                        );
                    } catch (Exception parseEx) {
                        throw new AuraHandledException('Create Case error: ' + res.getStatus() + ' - ' + rawBody);
                    }

            }
            
/*        } else {
            throw new AuraHandledException('Create Case error: ' + res.getStatus() + ' - ' + res.getBody());
        }   */
        
    }


    @AuraEnabled
	public static String getCaseStatus(String orderTrackingId, Id leadId) {
    authenticate();

    HttpRequest req = new HttpRequest();
    req.setEndpoint(GET_CASE_URL + EncodingUtil.urlEncode(orderTrackingId, 'UTF-8'));
    req.setMethod('GET');
    req.setHeader('Authorization', 'Bearer ' + accessToken);
    req.setTimeout(20000);

    Http http = new Http();
    HttpResponse res = http.send(req);

    if (res.getStatusCode() == 200) {
        Map<String, Object> body = (Map<String, Object>) JSON.deserializeUntyped(res.getBody());
        Map<String, Object> order = (Map<String, Object>) body.get('order');

        if (order != null && order.containsKey('criteriaResult')) {
            List<Object> criteriaResult = (List<Object>) order.get('criteriaResult');

            Set<String> allMatchNames = new Set<String>();
            Set<String> allMatchDescriptions = new Set<String>();
            Set<String> allCriteriaTypes = new Set<String>();
            Set<String> uniqueMedDescs = new Set<String>(); // Collect unique medical descriptions from ALL relevant criteria, both Green (Full Match) and Yellow (Partial) Matches
            Set<String> uniquePresDescs = new Set<String>(); //Collect unique Prescription Description from ALL relevant Criteria, both Green (Full Match) and Yellow (Partial) Matches

            Boolean greenMatchFound = false;

            System.debug('Starting criteriaResult loop. Total items: ' + criteriaResult.size());

            for (Object itemObj : criteriaResult) {
                Map<String, Object> item = (Map<String, Object>) itemObj;
                System.debug('--- Processing new criteriaResult item ---');
                System.debug('Full Item JSON: ' + JSON.serialize(item));

                String result = (String) item.get('result');
                Integer resultValue = (item.containsKey('resultValue') && item.get('resultValue') != null)
                    ? Integer.valueOf(String.valueOf(item.get('resultValue')))
                    : 0;

                String itemName = (String) item.get('name');
                String itemDesc = (String) item.get('description');
                String itemCriteriaType = (String) item.get('criteriaType');
                String normalizedCriteria = itemCriteriaType != null ? itemCriteriaType.trim().toLowerCase() : '';

                System.debug('Extracted values - Name: ' + itemName + ', ResultValue: ' + resultValue + ', Result: ' + result + ', CriteriaType: ' + normalizedCriteria);

                // Check for Green match criteria
                if (resultValue == 1 && result == 'Green' && (normalizedCriteria == 'proof of use/injury' || normalizedCriteria =='proof of injury' || normalizedCriteria =='parkinson flag')) {
                    greenMatchFound = true; // Set flag if any Green match is found (Major Priority)
                    allMatchNames.add(itemName);
                    allMatchDescriptions.add(itemDesc);
                    allCriteriaTypes.add(itemCriteriaType);
                    
                    System.debug('GREEN MATCH CONDITIONS MET for item: ' + itemName);
                    
                    
                    // Collect medical data for this Green match
                    if (item.containsKey('medicalData') && item.get('medicalData') != null) {
                        List<Object> itemMedicalData = (List<Object>) item.get('medicalData');
                        System.debug('  Green match has Medical Data. Count: ' + itemMedicalData.size());
                        for (Object medItemObj : itemMedicalData) {
                            Map<String, Object> medItem = (Map<String, Object>) medItemObj;
                            String description = (String) medItem.get('description');
                            String codeValue = (String) medItem.get('code');

                            if (String.isNotBlank(description) && String.isNotBlank(codeValue)) {
                                uniqueMedDescs.add(description + ' (' + codeValue + ')');
                                System.debug('    Added Green medical description: ' + description + ' (' + codeValue + ')');
                            } else if (String.isNotBlank(description)) {
                                uniqueMedDescs.add(description);
                                System.debug('    Added Green medical description (no code): ' + description);
                            } else {
                                System.debug('    Skipped empty Green medical description.');
                            }
                        }
                    } else {
                         System.debug('  Green match has NO Medical Data.');
                    }
                    System.debug('Current state of collections after Green match processing:');
                    System.debug('  allMatchNames: ' + allMatchNames);
                    System.debug('  allMatchDescriptions: ' + allMatchDescriptions);
                    System.debug('  allCriteriaTypes: ' + allCriteriaTypes);
                    System.debug('  uniqueMedDescs: ' + uniqueMedDescs);
                    
                    //Collect Prescription Data for this particular Green Match
                    if(item.containsKey('prescriptionData') && item.get('prescriptionData') != null) {
                        List<Object> itemPrescriptionData = (List<Object>) item.get('prescriptionData');
                        System.debug('  Green match has Prescription Data. Count: ' + itemPrescriptionData.size());
                        for (Object presItemObj: itemPrescriptionData) {
                            Map<String, Object> presItem = (Map<String, Object>) presItemObj;
                            String drugGenericNameAndDosage = (String) presItem.get('drugGenericNameAndDosage');
                            String codeValue = (String) presItem.get('code');
                            if (String.isNotBlank(drugGenericNameAndDosage) && String.isNotBlank(codeValue)) {
                                uniquePresDescs.add(drugGenericNameAndDosage + ' (' + codeValue + ')');
                                System.debug('    Added Green Prescription description: ' + drugGenericNameAndDosage + ' (' + codeValue + ')');
                            } else if (String.isNotBlank(drugGenericNameAndDosage)) {
                                uniquePresDescs.add(drugGenericNameAndDosage);
                                System.debug('    Added Green Prescription description (no code): ' + drugGenericNameAndDosage);
                            } else {
                                System.debug('    Skipped empty Green Prescription description.');
                             }
                        }
                    } else {
                         System.debug('  Green match has NO Prescription Data.');
                    }
                    System.debug('Current state of collections after Green match processing:');
                    System.debug('  allMatchNames: ' + allMatchNames);
                    System.debug('  allMatchDescriptions: ' + allMatchDescriptions);
                    System.debug('  allCriteriaTypes: ' + allCriteriaTypes);
                    System.debug('  uniquePresDescs: ' + uniquePresDescs);


                }
                // Check for Yellow match criteria (even if a Green match was found, we still will collect other Yellow details, noting down all partial macthes as well, for analysis)
                else if ((resultValue == 1 || resultValue == 0)  && (result == 'Yellow' || result == 'Orange' || result == 'Blue') &&
                         (normalizedCriteria == 'proof of use/injury' ||
                          normalizedCriteria =='proof of injury' ||
                          normalizedCriteria == 'exclusion' ||
                          normalizedCriteria == 'cancer flag' ||
                          normalizedCriteria == 'other flags' ||
                          normalizedCriteria == 'flag')) {
                    
                    System.debug('YELLOW PARTIAL MATCH CONDITIONS MET for item: ' + itemName);
                    allMatchNames.add(itemName);
                    allMatchDescriptions.add(itemDesc);
                    allCriteriaTypes.add(itemCriteriaType);

                    // Collect medical data for this Yellow match
                    if (item.containsKey('medicalData') && item.get('medicalData') != null) {
                        List<Object> itemMedicalData = (List<Object>) item.get('medicalData');
                        System.debug('  Yellow match has Medical Data. Count: ' + itemMedicalData.size());
                        for (Object medItemObj : itemMedicalData) {
                            Map<String, Object> medItem = (Map<String, Object>) medItemObj;
                            String description = (String) medItem.get('description');
                            String codeValue = (String) medItem.get('code');

                            if (String.isNotBlank(description) && String.isNotBlank(codeValue)) {
                                uniqueMedDescs.add(description + ' (' + codeValue + ')');
                                System.debug('    Added Yellow medical description: ' + description + ' (' + codeValue + ')');
                            } else if (String.isNotBlank(description)) {
                                uniqueMedDescs.add(description);
                                System.debug('    Added Yellow medical description (no code): ' + description);
                            } else {
                                System.debug('    Skipped empty Yellow medical description.');
                            }
                        }
                    } else {
                         System.debug('  Yellow match has NO Medical Data.');
                    }
                    System.debug('Current state of collections after Yellow partial match processing:');
                    System.debug('  allMatchNames: ' + allMatchNames);
                    System.debug('  allMatchDescriptions: ' + allMatchDescriptions);
                    System.debug('  allCriteriaTypes: ' + allCriteriaTypes);
                    System.debug('  uniqueMedDescs: ' + uniqueMedDescs);

					// Collect Prescription Data from this Yellow Match
					if(item.containsKey('prescriptionData') && item.get('prescriptionData') != null) {
                        List<Object> itemPrescriptionData = (List<Object>) item.get('prescriptionData');
                        System.debug('  Yellow match has Prescription Data. Count: ' + itemPrescriptionData.size());
                        for (Object presItemObj: itemPrescriptionData) {
                            Map<String, Object> presItem = (Map<String, Object>) presItemObj;
                            String drugGenericNameAndDosage = (String) presItem.get('drugGenericNameAndDosage');
                            String codeValue = (String) presItem.get('code');
                            if (String.isNotBlank(drugGenericNameAndDosage) && String.isNotBlank(codeValue)) {
                                uniquePresDescs.add(drugGenericNameAndDosage + ' (' + codeValue + ')');
                                System.debug('    Added Yellow Prescription description: ' + drugGenericNameAndDosage + ' (' + codeValue + ')');
                            } else if (String.isNotBlank(drugGenericNameAndDosage)) {
                                uniquePresDescs.add(drugGenericNameAndDosage);
                                System.debug('    Added Yellow Prescription description (no code): ' + drugGenericNameAndDosage);
                            } else {
                                System.debug('    Skipped empty Yellow Prescription description.');
                             }
                        }
                    } else {
                         System.debug('  Yellow match has NO Prescription Data.');
                    }
                    System.debug('Current state of collections after Yellow match processing:');
                    System.debug('  allMatchNames: ' + allMatchNames);
                    System.debug('  allMatchDescriptions: ' + allMatchDescriptions);
                    System.debug('  allCriteriaTypes: ' + allCriteriaTypes);
                    System.debug('  uniquePresDescs: ' + uniquePresDescs);                              
                                                    
                              
                } 
                else {
                    System.debug('Criteria did NOT match Green or Yellow conditions for item: ' + itemName);
                }
            }
           
            System.debug('--- Final Collection State Before Joining ---');
            System.debug('Final Collected Names: ' + allMatchNames);
            System.debug('Final Collected Descriptions: ' + allMatchDescriptions);
            System.debug('Final Collected Criteria Types: ' + allCriteriaTypes);
            System.debug('Final Collected Medical Descriptions (Unique): ' + uniqueMedDescs);
            System.debug('Final Collected Prescription Descriptions (Unique): ' + uniquePresDescs);


            // Determine the final overall matchingResult
            String matchingResult = 'No Match';
            if (greenMatchFound) {
                matchingResult = 'Match (GREEN)';
            } else if (!allMatchNames.isEmpty()) { // If no green, but some yellow were collected
                matchingResult = 'Partial Match (YELLOW)';
            }

            // Format all collected details for final display in Salesforce UI
            String finalMatchName = allMatchNames.isEmpty() ? 'N/A' : String.join(new List<String>(allMatchNames), ' | ');
            String finalMatchDesc = allMatchDescriptions.isEmpty() ? 'N/A' : String.join(new List<String>(allMatchDescriptions), ' | ');
            String finalCriteriaType = allCriteriaTypes.isEmpty() ? 'N/A' : String.join(new List<String>(allCriteriaTypes), ' | ');
            String finalMedDesc = uniqueMedDescs.isEmpty() ? 'None' : String.join(new List<String>(uniqueMedDescs), ' | ');
            String finalPresDesc = uniquePresDescs.isEmpty() ? 'None' : String.join(new List<String>(uniquePresDescs), ' | ');


            String finalResult = 'Case Result is - ' + matchingResult +
                '\nMatch Name: ' + finalMatchName +
                '\nDescription: ' + finalMatchDesc +
                '\nCriteria Type: ' + finalCriteriaType +
                '\nMedical Descriptions: ' + finalMedDesc +
                '\nPrescription Descriptions: ' + finalPresDesc;

            System.debug('--- Final Result Output ---');
            System.debug(finalResult);
            
            try {
               Client__c clientToUpdate = [SELECT Id, Milliman_Result__c, Medical_Match_Name__c, Medical_Criteria_Type__c, Medical_Match_Description__c,
									Prescription_Match_Description__c, Medical_Records_Description__c
                                    FROM Client__c 
                                    WHERE Id = :leadId 
                                    LIMIT 1];
               clientToUpdate.Milliman_Result__c = matchingResult;
               clientToUpdate.Medical_Match_Name__c = finalMatchName;
               clientToUpdate.Medical_Criteria_Type__c = (String.isNotBlank(finalCriteriaType) ? finalCriteriaType : 'N/A');
               clientToUpdate.Medical_Match_Description__c = finalMedDesc;
               clientToUpdate.Prescription_Match_Description__c = finalPresDesc;
               clientToUpdate.Medical_Records_Description__c = finalMatchDesc;
               
               System.debug('Attempting to update Lead: ' + leadId);
               update clientToUpdate;
               System.debug('Final result: ' + matchingResult);
           } catch (Exception ex) {
               System.debug('Lead update skipped - not found: ' + ex.getMessage());
               System.debug('Lead update failed: ' + ex.getMessage() + ' — ' + ex.getStackTraceString());
               throw new AuraHandledException('Failed to update Client record: ' + ex.getMessage());

			}   
            return finalResult;

        } else {
            System.debug('Order object is null or does not contain criteriaResult.');
            return 'Still in Progress, No criteriaResult found yet in order...';
        }

    } else {
        System.debug('HTTP Callout Error: Status Code ' + res.getStatusCode() + ', Body: ' + res.getBody());
        throw new AuraHandledException('Check status error: ' + res.getStatus() + ' - ' + res.getBody());
    }
}

//Helper function to assist with keeping a track of the IRIX_Case_ID and the leadID parallelly
    @AuraEnabled(cacheable=true)
public static String getOrderTrackingId(Id clientId) {
    Client__c client = [
        SELECT IRIX_Case_ID__c
        FROM Client__c
        WHERE Id = :clientId
        LIMIT 1
    ];
    return client.IRIX_Case_ID__c;
}

}