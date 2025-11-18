/**
* @File Name : TLLPrePingCheckerV2.cls
* @Description : TLLPrePingChecker V2 for phone and email check for lead and client.
* @Author : Shrey Patel
* @Last Modified By : Shrey Patel
* @Last Modified On : September 9, 2024
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | September 9, 2024 |   | Initial Version
**/
@RestResource(urlMapping='/api/v2/preping/*')

global class TLLPrePingCheckerV2 {
	@HttpPost
	global static void createLeadEvent() {
        RestRequest req = RestContext.request;
        String jsonString = req.requestBody.toString();
        List<Api_Log__c> apilogs = new List<Api_Log__c>();
        Api_Log__c apiLog = new Api_Log__c();
        RestResponse res = RestContext.response;

        // Parse the headers
        String authorizationHeader = req.headers.get('token');
        if (authorizationHeader != Label.TLL_Pre_Ping_Token || authorizationHeader == null) {
            RestContext.response.statusCode = 401;
            Map<String, Object> returnPayload = new Map<String, Object>();
			res.addHeader('Content-Type', 'application/json');
            returnPayload.put('result', true);
            returnPayload.put('message', 'unauthorized request');
            res.statusCode = 401;
            res.responseBody = Blob.valueOf(JSON.serialize(returnPayload));
            return;
        }

        // Parse the request body
        Map<String, Object> payloadMap = (Map<String, Object>) JSON.deserializeUntyped(jsonString);
        apiLog.Body__c = jsonString;
        apiLog.Method_Type__c = 'POST';
        apiLog.Endpoint__c = '/api/v2/preping';
        apilogs.add(apiLog);
        insert apilogs;

        // Check if "match_lead" is provided
        if (!payloadMap.containsKey('match_lead')) {
            Map<String, Object> returnPayload = new Map<String, Object>();
			res.addHeader('Content-Type', 'application/json');
            returnPayload.put('result', true);
            returnPayload.put('message', 'No match_lead provided');
            res.statusCode = 400;
            res.responseBody = Blob.valueOf(JSON.serialize(returnPayload));
            return;
        }

        Map<String, Object> matchLead = (Map<String, Object>) payloadMap.get('match_lead');
        Boolean isDuplicate = false;
        List<String> matchedFields = new List<String>();
        
        // Check for duplicates on each field and collect matching fields
        if (matchLead.containsKey('phone_number') && matchLead.get('phone_number') != null) {
            String phone = (String) matchLead.get('phone_number');
            phone = phone.replaceAll('[^0-9]', '');
            if(phone.length() > 10){
                phone = phone.substring(phone.length()-10, phone.length());
            }
            List<Lead> leadByPhone = [SELECT Id FROM Lead WHERE Plain_Number__c = :phone LIMIT 1];
            List<Client__c> clientByPhone = [SELECT Id FROM Client__c WHERE Plain_Phone__c = :phone LIMIT 1];
            
            if (leadByPhone.size() > 0 || clientByPhone.size() > 0) {
                isDuplicate = true;
                matchedFields.add('phone_number');
            }
        }

        if (matchLead.containsKey('email') && matchLead.get('email') != null) {
            String email = (String) matchLead.get('email');
            List<Lead> leadByEmail = [SELECT Id FROM Lead WHERE Email = :email LIMIT 1];
            List<Client__c> clientByEmail = [SELECT Id FROM Client__c WHERE Email__c = :email LIMIT 1];
            
            if (leadByEmail.size() > 0 || clientByEmail.size() > 0) {
                isDuplicate = true;
                matchedFields.add('email');
            }
        }

        if (matchLead.containsKey('name') && matchLead.get('name') != null) {
            String name = (String) matchLead.get('name');
            List<Lead> leadByName = [SELECT Id FROM Lead WHERE Name = :name LIMIT 1];
            List<Client__c> clientByName = [SELECT Id FROM Client__c WHERE Name = :name LIMIT 1];
            
            if (leadByName.size() > 0 || clientByName.size() > 0) {
                isDuplicate = true;
                matchedFields.add('name');
            }
        }

        /*
        if (matchLead.containsKey('ip_address') && matchLead.get('ip_address') != null) {
            String ipAddress = (String) matchLead.get('ip_address');
            List<Lead> leadByIP = [SELECT Id FROM Lead WHERE IP_Address__c = :ipAddress LIMIT 1];
            List<Client__c> clientByIP = [SELECT Id FROM Client__c WHERE IP_Address__c = :ipAddress LIMIT 1];
            
            if (leadByIP.size() > 0 || clientByIP.size() > 0) {
                isDuplicate = true;
                matchedFields.add('ip_address');
            }
        }
        */

        // Build matched fields string
        String matchedFieldsStr = '';
        for (Integer i = 0; i < matchedFields.size(); i++) {
            matchedFieldsStr += matchedFields[i];
            if (i < matchedFields.size() - 1) {
                matchedFieldsStr += ', ';
            }
        }

        // If duplicate found, return all fields that caused the duplicate
        if (isDuplicate) {
            Map<String, Object> returnPayload = new Map<String, Object>();
			res.addHeader('Content-Type', 'application/json');
            returnPayload.put('result', true);
            returnPayload.put('message', 'Lead Rejected: '+matchedFieldsStr);
            // returnPayload.put('matched_fields', matchedFieldsStr); // Return all matching fields
            res.statusCode = 200;
            res.responseBody = Blob.valueOf(JSON.serialize(returnPayload));
            return;
        }

        // No duplicates found
        Map<String, Object> returnPayload = new Map<String, Object>();
		res.addHeader('Content-Type', 'application/json');
        returnPayload.put('result', false);
        returnPayload.put('message', 'Lead Accepted');
        // returnPayload.put('matched_fields', null);  // No matched fields
        res.statusCode = 200;
        res.responseBody = Blob.valueOf(JSON.serialize(returnPayload));
        return;
    }
}