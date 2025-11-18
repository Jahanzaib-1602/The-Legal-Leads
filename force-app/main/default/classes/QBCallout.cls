public class QBCallout
{
    public String accessToken{get;set;}
    public String refreshToken{get;set;}
    public Boolean updateRefreshToken{get;set;}
    public Api_Log__c apiLog{get;set;}
    public QBCallout(){
        List<String> tokens = refresh();
        
    }
    
    private List<String> refresh(){
        updateRefreshToken=false;
        //Get Custom setting data
        QBData__c QBData = [SELECT ID,
                            Name,
                            refresh_token__c,
                            client_id__c,
                            client_secret__c,
                            auth_url__c,
                            Last_Updated__c
                            FROM QBData__c];
        
        //Initialize Request data
        String url = QBData.auth_url__c;
        String clientId = QBData.client_id__c;
        String clientSecret = QBData.client_secret__c;
        String header = 'Basic ' + EncodingUtil.base64Encode(Blob.valueOf(clientId + ':' + clientSecret));
        String refresh_token = QBData.refresh_token__c;
        String body = 'grant_type=refresh_token&refresh_token=' + refresh_token;
        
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
        if(json.access_token == null){
            system.debug('Refresh Token has expired.');
        }
        List<String> tokens = new List<String>{json.access_token,json.refresh_token};
        accessToken = tokens[0];
        refreshToken = tokens[1];
        if(QBData.Refresh_Token__c!=refreshToken){
            updateRefreshToken=True;
        }
        system.debug(accessToken);
        apiLog=ApiCaller.getApiLog(url, body,res.getBody() ,String.valueOf(res.getStatusCode()), 'POST');
        return tokens;
    }
}