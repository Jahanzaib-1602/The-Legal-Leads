public class TrustedFormScraper {
	
    @InvocableMethod(label='Trusted_Form_Scraper')
    public static void TrustedFormScraper(List<Id> prospectId) {
        if (System.IsBatch() == false && System.isFuture() == false) {  
            makeGetRequest(prospectId);
        }
    }
    
    @future(callout=true)
    public static void makeGetRequest(List<Id> prospectId) {
        try {
        Id currentId = prospectId[0];
        System.debug('current id is' + currentId);
        // Tf CERTIFICATE ID, 
        Lead currentProspect = [Select id, TF_Certificate_ID__c from Lead where id=:currentId];
		HttpRequest req = new HttpRequest();
        //String trustedForm = 'https://cert.trustedform.com/ff1b4fc6ca8ea4cc71c7615e9b810c3a712ada87';
        //String sharedToken = 'WjBkVFFtSmpSR1Z3UW5VeVkzb3JXa3BIYmtzelkxZEhXVmxDTkZSNVFqZGxMMDB3YmtkNFYzQlBabXhsU1hsYVozaFFlVEl3V0c1M2VUZzVWVmRNYVd4RVdrd3JNbnBhTkRnNFozRTBSMWRpU0VabU5GTXJVMEpJZVVKVllsaFpjVFY1Um1KemExZzVkelE5TFMxTk4xY3phR2x0Wkd0R1ZHbEpjRzVzWm1wU2FscEJQVDA9LS04OTRhYjE5NDY5Zjc0NmNlNTdhYzdlNTBhNTczZmRiZGQ2M2YxOTJj';
        //String trustedForm = 'https://cert.trustedform.com/bccc6f88a76aa028b481c378ff0456043c93bf74';
        //String sharedToken = 'Y0ZaMlZVNUZTblp5WjBoSlVEVkZNRGcwZVhaMlNWazVXVzFWY1RoMU1taGpNV1pMTWtzeFFteEJWR0ZJYVdKQlNrNW9SRXhEUWxodWVUUTFlRkk1VG1WUmJtNU9PR3BWU0VsWWJVNHZablJ4YVRoV1dFTjFlUzkzY1RsNWJYQkJkRTlCVWxOdlRHdzNNMnM5TFMxcGVsaHphbEY2T1RFM1MyTTRWMWhXWWtSa1lURm5QVDA9LS0yNzMzOGRjNGNhZGZlOWUxZmQxYzY1ZDFhMmE3Yzk5ZDI4ODY2MWU2';
        //req.setEndpoint('https://aps.expressmarketinginc.com/scrape?url='+trustedForm+'?shared_token='+sharedToken);
        String sharedToken = currentProspect.TF_Certificate_ID__c;
        req.setEndpoint('https://aps.expressmarketinginc.com/scrape?url='+sharedToken);
        req.setMethod('GET');
        
        // Set the authorization header
        req.setHeader('Authorization', 'johnnytestkey');
        
        // Increase the timeout to 30 seconds (default is 10)
        req.setTimeout(30000); // Timeout in milliseconds (30 seconds)
        
        // Send the request and capture the response
        Http http = new Http();
        HttpResponse res = http.send(req);
        
        // Process the response
        if (res.getStatusCode() == 200) {
            System.debug('Response: ' + res.getBody());
            
            String jsonResponse = res.getBody();
            
            Map<String, Object> responseMap = (Map<String, Object>) JSON.deserializeUntyped(jsonResponse);
            
            if (responseMap.containsKey('data')){
                Map<String, Object> data = (Map<String, Object>) responseMap.get('data');
                String browser = (String) data.get('browser');
                String certificateId = (String) data.get('certificate_id');
                String geographicLocation = (String) data.get('geographic_location');
                String operatingSystem = (String) data.get('operating_system');
                String pageUrl = (String) data.get('page_url');
                String remoteIp = (String) data.get('remote_ip');
                String timeOnPage = (String) data.get('time_on_page');
                String visitDate = (String) data.get('visit_date');
                String visitTime = (String) data.get('visit_time');
                
                System.debug('Browser: ' + browser);
                System.debug('Certificate ID: ' + certificateId);
                System.debug('Geographic Location: ' + geographicLocation);
                System.debug('Operating System: ' + operatingSystem);
                System.debug('Page URL: ' + pageUrl);
                System.debug('Remote IP: ' + remoteIp);
                System.debug('Time on Page: ' + timeOnPage);
                System.debug('Visit Date: ' + visitDate);
                System.debug('Visit Time: ' + visitTime);
                
                Map<String, String> monthNames = new Map<String, String>{
                            'January' => '01',
                            'February' => '02',
                            'March' => '03',
                            'April' => '04',
                            'May' => '05',
                            'June' => '06',
                            'July' => '07',
                            'August' => '08',
                            'September' => '09',
                            'October' => '10',
                            'November' => '11',
                            'December' => '12'
                        };
                            
                String[] dateParts = visitDate.split(',')[0].split(' ');
                String month = dateParts[0];
                String day = dateParts[1];
                String year = visitDate.split(',')[1].trim();
                if (day.length() == 1) { day = '0' + day;}
                
                String monthNum = monthNames.get(month);
                String formattedDateString = year + '-' + monthNum + '-' + day;
                
                System.debug('Formated date is' + formattedDateString);
                Date parsedDate = Date.valueOf(formattedDateString);
                
                currentProspect.Browser__c = browser;
                currentProspect.LP_Verification_ID__c = certificateId;
                currentProspect.Geographic_Location__c = geographicLocation;
                currentProspect.Operating_System__c = operatingSystem;
                currentProspect.Landing_Page_URL__c = pageUrl;
                currentProspect.Remote_IP_Address__c = remoteIp;
                currentProspect.Time_Spent_on_Page__c = timeOnPage;
                currentProspect.Visit_Date__c = parsedDate;
                currentProspect.Visit_Time__c = visitTime;
                
                update currentProspect;
            }
        } else {
            System.debug('Request failed. Status code: ' + res.getStatusCode() + ', Response: ' + res.getBody());
        }
        } catch (Exception e) {
            System.debug('Exception occurred: ' + e.getMessage());
        }
    }

}