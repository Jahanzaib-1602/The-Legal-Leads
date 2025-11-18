public class Balto2Sf {

    public static Integer count = 0;
    @InvocableMethod(label='Balto_Transcript_and_Audio' description='This method will get the transcript and audio of the call from Balto')
    public static void getBaltoTranscriptAndAudio() {
        String BALTO_USERNAME= Label.Balto_Username; //'shrey.p@thelegalleads.com';
        String BALTO_PASSWORD= Label.Balto_Password; //'TLL#balto123';
        String ORG_ID= Label.Balto_Org_ID;//'2509';
        String loginUrl = Label.Balto_Login_Url;
        HttpRequest loginRequest = new HttpRequest();
        loginRequest.setEndpoint(loginUrl);
        loginRequest.setMethod('POST');
        loginRequest.setHeader('Content-Type', 'application/json');
        loginRequest.setHeader('auth-type', 'web');
        loginRequest.setHeader('username', BALTO_USERNAME);
        loginRequest.setHeader('organizationid', ORG_ID);
        loginRequest.setBody('{"email": "' + BALTO_USERNAME + '", "password": "' + BALTO_PASSWORD + '", "token": ""}');

        Http loginHttp = new Http();
        HttpResponse loginResponse = loginHttp.send(loginRequest);

        // insert apilogs;

        Map<String, Object> loginResponseMap = (Map<String, Object>) JSON.deserializeUntyped(loginResponse.getBody());
        String token = (String) loginResponseMap.get('token');

        Map<String,Object> pingPayloadMap = new Map<String,Object>();


        String reportId =  Label.Balto_Report_Id;
        Report r = [SELECT Id FROM Report where id =:reportId LIMIT 1];
        System.debug(r);
        Reports.ReportResults results = Reports.ReportManager.runReport(r.Id, true);
        // Get the fact map from the report results
        Reports.ReportFactWithDetails factDetails = (Reports.ReportFactWithDetails)results.getFactMap().get('T!T');
        Integer resultCount = factDetails.getRows().size();
        List<Reports.ReportDetailRow> rows = factDetails.getRows();
        // System.debug('rows: ' + rows);
        System.debug('resultCount: ' + resultCount);
        // print the rows of the report
        Integer cnt = 0;
        List<CronTrigger> jobs = [SELECT Id FROM CronTrigger];
        Integer jobCount = jobs.size();
        List<Map<String,Object>> leadIds = new List<Map<String,Object>>(); 
        for (Integer i = count; i < resultCount; i++) {
            System.debug(rows[i].getDataCells()[0].getLabel() + ' ' + rows[i].getDataCells()[0].getValue());
            string leadId = rows[i].getDataCells()[0].getValue().toString();
            String phone = rows[i].getDataCells()[2].getValue().toString();
            String startDate = rows[i].getDataCells()[3].getValue().toString();
            Map<String,Object> leadIdMap = new Map<String,Object>();
            leadIdMap.put('clientId', leadId);
            leadIdMap.put('phone_number', phone);
            leadIdMap.put('find_date', startDate.split(' ')[0]);
            leadIdMap.put('token', token);
            leadIds.add(leadIdMap);
            // String cronStrGetCallIds = getScheduleTime(5+((cnt+cnt+1)*2));
            // cnt++;
            // count++;
            // jobCount = jobCount+2;
            // System.schedule('callIds_'+leadId+'_'+String.valueOf(Datetime.now()), cronStrGetCallIds, new PostBackWebhook(leadIdMap, 9)); // case 9 is for getting call ids
            //getCallIds(startDate.split(' ')[0], phone, leadId);
        }
        System.debug('leadIds: ' + leadIds);
        if(leadIds.size() > 0){
            pingPayloadMap.put('start_date', leadIds[0].get('find_date'));
            pingPayloadMap.put('clients', leadIds);
            String pingPayload = JSON.serialize(pingPayloadMap);
            System.debug('pingPayload: ' + pingPayload);
            String pingUrl = Label.Balto_Ping_Url;
            Map<String,String> headers = new Map<String,String>();
            headers.put('Authorization', 'Bearer NkZLZmpla1FjTEJUVkpyYWozMDY6Y1lXdFlCbWk2b251ekNyb00wUnRNZTFTeE04Z0xS');
            HttpRequest pingRequest = new HttpRequest();
            pingRequest.setEndpoint(pingUrl+'/process_calls');
            pingRequest.setMethod('POST');
            pingRequest.setHeader('Content-Type', 'application/json');
            pingRequest.setHeader('Authorization', 'Bearer NkZLZmpla1FjTEJUVkpyYWozMDY6Y1lXdFlCbWk2b251ekNyb00wUnRNZTFTeE04Z0xS');
            pingRequest.setBody(pingPayload);
            
            Http pingHttp = new Http();
            HttpResponse pingResponse = pingHttp.send(pingRequest);
            System.debug('pingResponse: ' + pingResponse.getBody());

            Api_Log__c apiLogPing = new Api_Log__c();
            apiLogPing.Body__c = pingResponse.getBody();
            apiLogPing.Method_Type__c = 'POST';
            apiLogPing.Endpoint__c = pingUrl+'/process_calls';
            insert apiLogPing;
            
        }
    }
     
    @future(callout=true)
    public static void getCallIds(String startDate, String phone, String clientId){
        List<Api_Log__c> apilogs = new List<Api_Log__c>();
        try{
            String baseUrl = Label.Balto_Ping_Url;
            String endpoint = baseUrl+'/call_ids?start_date='+startDate+'&end_date='+startDate+'&find_date='+startDate+'&phone_number='+phone;
            // String endpoint = 'https://balto2sf.expressmarketinginc.com/call_ids?start_date=2024-05-01&end_date=2024-05-01&find_date=2024-05-01&phone_number=3144568233';
            // ApiCaller.ApiResponse getApiCall=ApiCaller.apiCall(endpoint,'GET','',new Map<String,String>());
            HttpRequest req = new HttpRequest();
            req.setEndpoint(endpoint);
            req.setMethod('GET');
            String token = Label.Ping_Balto_Token; // NkZLZmpla1FjTEJUVkpyYWozMDY6Y1lXdFlCbWk2b251ekNyb00wUnRNZTFTeE04Z0xS
            req.setHeader('Authorization', 'Bearer ' + token);
            Http http = new Http();
            HttpResponse res = http.send(req);

            Api_Log__c apiLog=new Api_Log__c();
            apiLog.Body__c=res.getBody();
            apiLog.Method_Type__c='GET';
            apiLog.Endpoint__c=endpoint;
            apilogs.add(apiLog);
            insert apilogs;

            Map<String, Object> callIds = (Map<String, Object>) JSON.deserializeUntyped(res.getBody());
            List<Object> callIdList = (List<Object>) callIds.get('call_ids');
            for (Object callId : callIdList) {
                Integer callIdStr = (Integer) callId;
                Map<String, Object> postbackMapTranscript = new Map<String, Object>();
                postbackMapTranscript.put('clientId', clientId);
                postbackMapTranscript.put('phone', phone);
                postbackMapTranscript.put('callId', callIdStr);
                postbackMapTranscript.put('startDate', startDate);
                String cronStrTranscript = getScheduleTime(4);
                System.schedule('transcript_'+callIdStr+'_'+String.valueOf(Datetime.now()), cronStrTranscript, new PostBackWebhook(postbackMapTranscript,7)); // case 3 is for removing the lead from the list
                String cronStrAudio = getScheduleTime(9);
                Map<String,Object> postbackMapAudio = new Map<String,Object>();
                postbackMapAudio.put('callId', callIdStr);
                postbackMapAudio.put('clientId', clientId);
                System.schedule('audio_'+callIdStr+'_'+String.valueOf(Datetime.now()), cronStrAudio, new PostBackWebhook(postbackMapAudio,8)); // case 3 is for removing the lead from the list
                break;
            }
        }
        catch(Exception e){
            System.debug('Error in getCallIds: ' + e.getMessage());
        }

    }
    @future(callout=true)
    public static void getTranscript(String clientId, String phone, Integer callId, String callDate) {
        try{
            String baseUrl = Label.Balto_Ping_Url;
            String endpoint = baseUrl+'/transcript?start_date='+callDate+'&end_date='+callDate+'&find_date='+callDate+'&phone_number='+phone+'&call_id='+callId;
            // String endpoint = 'https://balto2sf.expressmarketinginc.com/transcript?start_date=2024-05-01&end_date=2024-05-01&find_date=2024-05-01&phone_number=3144568233&call_id=270608256';
            // ApiCaller.ApiResponse getApiCall=ApiCaller.apiCall(endpoint,'GET','',new Map<String,String>());
            HttpRequest req = new HttpRequest();
            req.setEndpoint(endpoint);
            req.setMethod('GET');
            String token = Label.Ping_Balto_Token; // NkZLZmpla1FjTEJUVkpyYWozMDY6Y1lXdFlCbWk2b251ekNyb00wUnRNZTFTeE04Z0xS
            req.setHeader('Authorization', 'Bearer ' + token);
            Http http = new Http();
            HttpResponse res = http.send(req);
            
            List<Api_Log__c> apilogs = new List<Api_Log__c>();
            Api_Log__c apiLog=new Api_Log__c();
            apiLog.Body__c=res.getBody();
            apiLog.Method_Type__c='GET';
            apiLog.Endpoint__c=endpoint;
            apilogs.add(apiLog);

            Map<String, Object> transcript = (Map<String, Object>) JSON.deserializeUntyped(res.getBody());
            String fileName = (String) transcript.get('transcript_file');

            System.debug('filename: '+ fileName);
            // System.debug('Response: ' + res.getBody());
            if (fileName != '') {
                String pingToken = Label.Ping_Balto_Token;
                String getFileUrl = baseUrl+'/upload/'+fileName+'/'+clientId;
                HttpRequest getFileRequest = new HttpRequest();
                getFileRequest.setEndpoint(getFileUrl);
                getFileRequest.setMethod('GET');
                getFileRequest.setHeader('Authorization', 'Bearer ' + pingToken);
                
                Http getFileHttp = new Http();
                HttpResponse getFileResponse = getFileHttp.send(getFileRequest);

                Api_Log__c apiLogGetFile = new Api_Log__c();
                apiLogGetFile.Body__c = getFileResponse.getBody();
                apiLogGetFile.Method_Type__c = 'GET';
                apiLogGetFile.Endpoint__c = getFileUrl;
                apilogs.add(apiLogGetFile);
                
                
            }
            insert apilogs;

            // TODO: Future method to create content document link
            // ContentDocumentLink contentDocumentLink = new ContentDocumentLink();
            // contentDocumentLink.ContentDocumentId = [SELECT ContentDocumentId FROM ContentVersion WHERE Id = :contentVersion.Id].ContentDocumentId;
            // contentDocumentLink.LinkedEntityId = clientId;
            // contentDocumentLink.ShareType = 'V';
            // contentDocumentLink.Visibility = 'AllUsers';
            // insert contentDocumentLink;
        }
        catch(Exception e){
            System.debug('Error in getTranscript: ' + e.getMessage());
        }
    }

    @future(callout=true)
    public static void downloadAudioCall(Integer callId, String clientId) {
        List<Api_Log__c> apilogs = new List<Api_Log__c>();

        try{
            String loginUrl = Label.Balto_Login_Url;
            // String loginUrl = 'https://web-service.baltocloud.com/api/login';
            // String audioUrl = 'https://reporting.baltocloud.com/api/calls/' + callId + '/audio';
            // String API_KEY= 'NkZLZmpla1FjTEJUVkpyYWozMDY6Y1lXdFlCbWk2b251ekNyb00wUnRNZTFTeE04Z0xS';
            // String BALTO_AUTH= 'MaNcffKvGd';
            String BALTO_USERNAME= Label.Balto_Username; //'shrey.p@thelegalleads.com';
            String BALTO_PASSWORD= Label.Balto_Password; //'TLL#balto123';
            String ORG_ID= Label.Balto_Org_ID;//'2509';
            HttpRequest loginRequest = new HttpRequest();
            loginRequest.setEndpoint(loginUrl);
            loginRequest.setMethod('POST');
            loginRequest.setHeader('Content-Type', 'application/json');
            loginRequest.setHeader('auth-type', 'web');
            loginRequest.setHeader('username', BALTO_USERNAME);
            loginRequest.setHeader('organizationid', ORG_ID);
            loginRequest.setBody('{"email": "' + BALTO_USERNAME + '", "password": "' + BALTO_PASSWORD + '", "token": ""}');
    
            Http loginHttp = new Http();
            HttpResponse loginResponse = loginHttp.send(loginRequest);

            Api_Log__c apiLogLogin = new Api_Log__c();
            apiLogLogin.Body__c = loginResponse.getBody();
            apiLogLogin.Method_Type__c = 'POST';
            apiLogLogin.Endpoint__c = loginUrl;
            apilogs.add(apiLogLogin);
            // insert apilogs;

            Map<String, Object> loginResponseMap = (Map<String, Object>) JSON.deserializeUntyped(loginResponse.getBody());
            String token = (String) loginResponseMap.get('token'); // '5346556a-42f7-4ba7-aeb3-a0c2e6f71b45'
    
            String baseUrl = Label.Balto_Ping_Url;
            String endpoint = baseUrl+'/audio/'+callId;
            HttpRequest req = new HttpRequest();
            req.setEndpoint(endpoint);
            req.setMethod('GET');
            String pingToken = Label.Ping_Balto_Token; // NkZLZmpla1FjTEJUVkpyYWozMDY6Y1lXdFlCbWk2b251ekNyb00wUnRNZTFTeE04Z0xS
            req.setHeader('Authorization', 'Bearer ' + pingToken);
            req.setHeader('token', token);
            Http http = new Http();
            HttpResponse res1 = http.send(req);

            Api_Log__c apiLogAudioCall = new Api_Log__c();
            apiLogAudioCall.Body__c = res1.getBody();
            apiLogAudioCall.Method_Type__c = 'GET';
            apiLogAudioCall.Endpoint__c = endpoint;
            apilogs.add(apiLogAudioCall);
            // insert apilogs;

            Map<String, Object> audiourlresponse = (Map<String, Object>) JSON.deserializeUntyped(res1.getBody());
            Integer file_size = (Integer) audiourlresponse.get('file_size');
            String file_name = (String) audiourlresponse.get('audio_file');

            System.debug('file_size: '+ file_size);
            System.debug('file_name: '+ file_name);

            String getFileUrl = baseUrl+'/upload/'+file_name+'/'+clientId;
            HttpRequest getFileRequest = new HttpRequest();
            getFileRequest.setEndpoint(getFileUrl);
            getFileRequest.setMethod('GET');
            getFileRequest.setHeader('Authorization', 'Bearer ' + pingToken);
            
            Http getFileHttp = new Http();
            HttpResponse getFileResponse = getFileHttp.send(getFileRequest);

            Api_Log__c apiLogGetFile = new Api_Log__c();
            apiLogGetFile.Body__c = getFileResponse.getBody();
            apiLogGetFile.Method_Type__c = 'GET';
            apiLogGetFile.Endpoint__c = getFileUrl;
            apilogs.add(apiLogGetFile);
            insert apilogs;


            Map<String, Object> fileResponse = (Map<String, Object>) JSON.deserializeUntyped(getFileResponse.getBody());
            String filId = (String) fileResponse.get('id');
            Boolean fileSuccess = (Boolean) fileResponse.get('success');
            String fileError = (String) fileResponse.get('error');

        }
        catch(Exception e){
            System.debug('Error in downloadAudioCall: ' + e.getMessage());
        }

    }

    public static string getScheduleTime(Integer givenSeconds) {
        Datetime dt = Datetime.now().addSeconds(givenSeconds);
        // Datetime dt = Datetime.now().addMinutes(2);
        String seconds = String.valueOf(dt.second());
        String minutes = String.valueOf(dt.minute());
        String hours = String.valueOf(dt.hour());
        String day = String.valueOf(dt.day());
        String month = String.valueOf(dt.month());
        String year = String.valueOf(dt.year());
        String cronStr = seconds + ' ' + minutes + ' ' + hours + ' ' + day + ' ' + month + ' ? ' + year;
        return cronStr;
    }
}