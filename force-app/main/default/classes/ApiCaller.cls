public class ApiCaller 
{
    public class ApiResponse
    {
        public Integer statusCode{get;set;}
        public String responseBody{get;set;}
        public Api_Log__c apiLog{get;set;} 
    }
    
    public static ApiResponse apiCall(String url, String method,String body,Map<String,String> header)
    {
        Http http=new http();
        HttpRequest req = new HttpRequest();
        req.setTimeout(120000);
        req.setEndpoint(url);
        req.setMethod(method);
        for(String currentHeader:header.keySet())
        {
            req.setHeader(currentHeader,header.get(currentHeader));
        }
        if(body!=null){
            req.setBody(body);
        }
        
        System.debug(req);
        HTTPResponse res = http.send(req);
        ApiResponse resWithCode=new ApiResponse();
        resWithCode.statusCode=res.getStatusCode();
        resWithCode.responseBody=res.getBody();
        resWithCode.apiLog=getApiLog(url,body,resWithCode.responseBody,String.valueOf(resWithCode.statusCode),method);
        return resWithCode;
    }

    public static ApiResponse apiCallPleaseWork(String url, String method,Blob body,Map<String,String> header)
    {
        Http http=new http();
        HttpRequest req = new HttpRequest();
        req.setTimeout(120000);
        req.setEndpoint(url);
        req.setMethod(method);
        for(String currentHeader:header.keySet())
        {
            req.setHeader(currentHeader,header.get(currentHeader));
        }
        if(body!=null){
            req.setBodyAsBlob(body);
        }
        
        System.debug(req);
        HTTPResponse res = http.send(req);
        ApiResponse resWithCode=new ApiResponse();
        resWithCode.statusCode=res.getStatusCode();
        resWithCode.responseBody=res.getBody();
        resWithCode.apiLog=getApiLog(url,EncodingUtil.base64Encode(body),resWithCode.responseBody,String.valueOf(resWithCode.statusCode),method);
        return resWithCode;
    }

    public static Api_Log__c getApiLog(String endPoint,String reqBody,String resBody,String resCode,String method){
        Integer maxSize=131072;
        Api_Log__c apiLog=new Api_Log__c();
        if(endPoint.length()>maxSize)
        {
            apiLog.Endpoint__c=endPoint.substring(0,maxSize);
        }else
        {
            apiLog.Endpoint__c=endPoint;
        }
        apiLog.Method_Type__c=method;
        apiLog.Response_Code__c=resCode;
        if(reqBody!=null){
            if(reqBody.length()>maxSize){
                apiLog.Body__c=reqBody.substring(0,maxSize);
            }else{
                apiLog.Body__c=reqBody;
            }
        }
        if(resBody!=null){
            if(resBody.length()>maxSize){
                apiLog.Response_Body__c=resBody.substring(0,maxSize);
            }else{
                apiLog.Response_Body__c=resBody;
            }
        }
        apiLog.DateTime__c=Datetime.now();
        system.debug(apiLog);
        return apiLog;
    }
}