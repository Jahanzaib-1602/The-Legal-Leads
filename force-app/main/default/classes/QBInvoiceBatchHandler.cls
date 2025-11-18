public class QBInvoiceBatchHandler
{
    public static void getRefreshToken(List<QBData__c> QBRecord)
    {
        try
        {
            List<QBData__c> QBRecords = new List<QBData__c>();
            for(QBData__c currentQBData: QBRecord)
            {
                //Initialize Request data
                String url = currentQBData.auth_url__c;
                System.debug('Url : ' + url);
                String clientId = currentQBData.client_id__c;
                System.debug('clientId : ' + clientId);
                String clientSecret = currentQBData.client_secret__c;
                System.debug('clientSecret : ' + clientSecret);
                String header = 'Basic ' + EncodingUtil.base64Encode(Blob.valueOf(clientId + ':' + clientSecret));
                System.debug('header : ' + header);
                String refresh_token = currentQBData.refresh_token__c;
                System.debug('refresh_token : ' + refresh_token);
                String body = 'grant_type=refresh_token&refresh_token=' + refresh_token;
                System.debug('body : ' + body);
                
                //Start http request
                Http h = new Http();
                HttpRequest req = new HttpRequest();
                HttpResponse res = new HttpResponse();
                req.setEndpoint(url);
                req.setMethod('POST');
                req.setBody(body);
                req.setHeader('Authorization', header);
                req.setHeader('Content-Type', 'application/x-www-form-urlencoded');
                res = h.send(req);
                System.debug(res.getBody());
                QBRefreshJSON json = QBRefreshJSON.parse(res.getBody());
                //System.debug(json);
                if(json.access_token == null)
                {
                    system.debug('Refresh Token has expired.');
                }
                
                List<String> tokens = new List<String>{json.access_token,json.refresh_token};
                    
                String accessToken = tokens[0];
                String refreshToken = tokens[1];
                if(currentQBData.Refresh_Token__c!=refreshToken){
                    currentQBData.refresh_token__c = refreshToken;
                    System.debug('Refresh Token : '+ currentQBData.refresh_token__c);
                    currentQBData.Last_Updated__c = Datetime.now();
                    QBRecords.add(currentQBData);
                }
                
            }
            if(QBRecords.size()>0){
                system.debug('Updating Refresh Token');
                update QBRecords;
            }
        }
        catch(Exception e)
        {
            List<String> errorEmails=new List<String>();
            errorEmails.add('exception@logicmount.com');
            errorEmails.add('hasan.ahmed@logicmount.com');
            Email_Logger.LogError('Error in QBInvoiceBatchHandler - getRefreshToken','Message: '+e.getMessage()+'<br/>StackTrace: '+e.getStackTraceString(),errorEmails);
        }
        
    }
}