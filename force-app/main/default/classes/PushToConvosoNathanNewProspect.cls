public class PushToConvosoNathanNewProspect {
    @invocablemethod
    public static void ProspectPushToConvoso(List<Id> recordId)
    {   
        ProspectPushToConvosoFuture(recordId[0]);
    }
    @future (callout=true)
    public static void ProspectPushToConvosoFuture(Id recordId)
    {
        try{
            Lead createdRecordData=[select FirstName,LastName,Phone,Email from Lead where Id=:recordId];
            Http http1 = new Http();
            HttpRequest req1 = new HttpRequest();
            req1.setMethod('POST');    
            req1.setEndpoint('https://api.convoso.com/v1/leads/insert'); 
            req1.setHeader('Content-Type', 'application/json');
            String body='{"email":"'+createdRecordData.Email+'","first_name":"'+createdRecordData.FirstName+'","last_name":"'+createdRecordData.LastName+'","phone_number":"'+createdRecordData.Phone+'","list_id":"11099","auth_token":"6qi36ol6p7ch9akh62ovssh29caxr7on"}';
            req1.setBody(body);
            HttpResponse response = http1.send(req1);
            
            Integer maxSize=131072;
            Api_Log__c apiLog=new Api_Log__c();
            apiLog.Endpoint__c='https://api.convoso.com/v1/leads/insert';
            apiLog.Method_Type__c='POST';
            apiLog.Response_Code__c=String.valueOf(response.getStatusCode());
            if(body!=null){
                if(body.length()>maxSize){
                    apiLog.Body__c=body.substring(0,maxSize);
                }else{
                    apiLog.Body__c=body;
                }
            }
            if(response.getBody()!=null){
                if(response.getBody().length()>maxSize){
                    apiLog.Response_Body__c=response.getBody().substring(0,maxSize);
                }else{
                    apiLog.Response_Body__c=response.getBody();
                }
            }
            apiLog.DateTime__c=Datetime.now();
            insert apiLog;
            
        }
        
        catch(Exception e)
        {
            List<String> errorEmails=new List<String>();
            errorEmails.add('exception@logicmount.com');
            errorEmails.add('hasan.ahmed@logicmount.com');
            Email_Logger.LogError('Error in PushToConvosoNathanNewProspect - ProspectPushToConvoso','Message: '+e.getMessage()+'<br/>StackTrace: '+e.getStackTraceString(),errorEmails);
        }
        
    }
}