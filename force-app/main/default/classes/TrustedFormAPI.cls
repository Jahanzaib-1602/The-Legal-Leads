public class TrustedFormAPI {
	
    @InvocableMethod(label='Trusted_Form_API')
    public static void TrustedFormAPI(List<Id> prospectId) {
        if (System.IsBatch() == false && System.isFuture() == false) {  
            makePostRequest(prospectId);
        }
    }
    
    @future(callout=true)
    public static void makePostRequest(List<Id> prospectId) {
        try {
        Id leadId = prospectId[0];
        Lead currentProspect = [SELECT Id, Email,Phone,TF_Certificate_ID__c,LP_Verification_ID__c FROM Lead WHERE Id = :leadId];
        System.debug('Make Post Request TrustedFormAPI');
		System.debug('Email: ' + currentProspect.Email); 
        System.debug('Plain_Number__c: ' + currentProspect.Phone); 
        System.debug('TF_Certificate_ID__c: ' + currentProspect.TF_Certificate_ID__c); 
        Http http = new Http();
        HttpRequest req = new HttpRequest();
        String endpoint = '';
         if (String.isNotBlank(currentProspect.TF_Certificate_ID__c)) {
            endpoint = currentProspect.TF_Certificate_ID__c;
        } else if (String.isNotBlank(currentProspect.LP_Verification_ID__c)) {
            endpoint = currentProspect.LP_Verification_ID__c;
        } else {
            System.debug('Neither TF_Certificate_ID__c nor LP_Verification_ID__c is available.');
            endpoint = ''; 
        }   
        req.setEndpoint(endpoint); 
        req.setMethod('POST');
        req.setHeader('Authorization', 'Basic QUlQOmUyNmZmNmI0YTEzODE5MzBkMGU0YWFmMjQ4YjQ0Njdh'); 
        req.setHeader('Content-Type', 'application/json');
        req.setHeader('Username', 'API');
		req.setHeader('Password', 'e26ff6b4a1381930d0e4aaf248b4467a');
        req.setHeader('Api-Version', '4.0');
            
        // Construct body
        //Map<String, Object> body = new Map<String, Object>{
            //'match_lead' => new Map<String, Object>{ 'email' => currentProspect.Email, 'phone' => currentProspect.Phone},
            //'retain' => new Map<String, Object>{ 'reference' => currentProspect.Id },
            //'insights' => new Map<String, Object>{
                //'properties' => new List<String>{
                   // 'browser', 'approx_ip_geo', 'os', 'page_url', 'ip', 'seconds_on_page', 'created_at'
                //}
            //}
        //};
        
        Map<String, Object> body = new Map<String, Object>{
            'match_lead' => new Map<String, Object>{ 'email' => currentProspect.Email, 'phone' => currentProspect.Phone},
            'insights' => new Map<String, Object>{
                'properties' => new List<String>{
                    'browser', 'approx_ip_geo', 'os', 'page_url', 'ip', 'seconds_on_page', 'created_at'
                }
            }
        };

        req.setBody(JSON.serialize(body));
       
		System.debug('body is: ' + body);
        System.debug('Request is:' + req);
            
        HttpResponse res = http.send(req);
        if (res.getStatusCode() == 200) {
            Map<String, Object> fullResponse = (Map<String, Object>) JSON.deserializeUntyped(res.getBody());
            Map<String, Object> insights = (Map<String, Object>) fullResponse.get('insights');
            Map<String, Object> properties = (Map<String, Object>) insights.get('properties');

            String browser = ((Map<String, Object>) properties.get('browser')).get('full') + '';
            String os = ((Map<String, Object>) properties.get('os')).get('full') + '';
            String pageUrl = properties.get('page_url') + '';
            String remoteIp = properties.get('ip') + '';
            String timeOnPage = String.valueOf(properties.get('seconds_on_page'));
            String createdAt = properties.get('created_at') + '';
            createdAt = createdAt.replace('Z', '');
            String city = ((Map<String, Object>) properties.get('approx_ip_geo')).get('city') + '';
            String state = ((Map<String, Object>) properties.get('approx_ip_geo')).get('state') + '';
            String certificateId = endpoint;
            
            createdAt = createdAt.replace('Z', ''); // Remove 'Z' for proper parsing
            
            // Split into date and time
            List<String> parts = createdAt.split('T');
            Date visitDate = Date.valueOf(parts[0]); 
            
            // Parse time parts
            List<String> timeParts = parts[1].split(':');
            Integer hour = Integer.valueOf(timeParts[0]);
            Integer minute = Integer.valueOf(timeParts[1]);
            Integer second = Integer.valueOf(timeParts[2]);
            
            // Build UTC datetime
            Time visitTimeUtc = Time.newInstance(hour, minute, second, 0);
            DateTime dtUtc = DateTime.newInstance(visitDate, visitTimeUtc);
            
            // Adjust for PST (UTC -8 or -7)
            Integer offsetHours = -7;
            DateTime dtPst = dtUtc.addHours(offsetHours);
            
            // Format just the time part as a string
            String visitTime = dtPst.format('hh:mm a', 'en_US');
            
            System.debug('Date (Date): ' + visitDate);
            System.debug('Time (String): ' + visitTime);


            // Update lead fields
            currentProspect.Browser__c = browser;
            currentProspect.Operating_System__c = os;
            currentProspect.Landing_Page_URL__c = pageUrl;
            currentProspect.Remote_IP_Address__c = remoteIp;
            currentProspect.Time_Spent_on_Page__c = timeOnPage;
            currentProspect.Visit_Date__c = visitDate;
            currentProspect.Visit_Time__c = visitTime;
            currentProspect.Geographic_Location__c = city + ',' + state;
            
            // If shared_token URL version is provided, store value in TF_certificate_ID
            // Otherwise, store in LP_verification_ID (TF)
            if (!certificateId.contains('shared_token')) {
                currentProspect.LP_Verification_ID__c = certificateId;
            }
            else {
                currentProspect.TF_Certificate_ID__c = certificateId;
            }
            
            update currentProspect;
        } else {
            System.debug('TrustedForm API error: ' + res.getStatusCode() + ' - ' + res.getBody());
        }
    } catch (Exception e) {
        System.debug('Exception during API call: ' + e.getMessage());
    }
    }
}