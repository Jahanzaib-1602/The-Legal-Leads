public class MailChimpMailingList {
    @invocablemethod 
    public static void optingMailchimp(List<Id> ProspectIDs)
    {
        mailChimpFutureApiCall(ProspectIDs);
    }
    
    @future(callout=true)
    public static void mailChimpFutureApiCall(List<Id> ProspectIDs)
    {
        try{
            system.debug(ProspectIDs[0]);
            Lead selectedRecord = [Select Id, Add_To_Mailing_List__c, FirstName, LastName, Email, Phone from Lead Where Id=:ProspectIDs[0]];
            if (selectedRecord.Email!=Null && selectedRecord.Email!='')
            {
                String fName=selectedRecord.FirstName==Null?'':selectedRecord.FirstName;
                String lName=selectedRecord.LastName==Null?'':selectedRecord.LastName;
                String phone=selectedRecord.Phone==Null?'':selectedRecord.Phone;
                system.debug('Selected record => '+ selectedRecord.Id);
                system.debug('IN');
                String url = 'https://us20.api.mailchimp.com/3.0/lists/5f877f09d5/members/'+selectedRecord.Email+'?skip_merge_validation=true';
                system.debug(url);
                JSONGenerator jsonGen = JSON.createGenerator(true);
                jsonGen.writeStartObject(); //{
                jsonGen.writeStringField('email_address', selectedRecord.Email);
                if (selectedRecord.Add_To_Mailing_List__c == 'Mailing List Opt-In')
                    jsonGen.writeStringField('status','subscribed');  
                else 
                    jsonGen.writeStringField('status','unsubscribed');      
                jsonGen.writeFieldName('merge_fields');
                jsonGen.writeStartObject(); //{
                jsonGen.writeStringField('FNAME',fName);
                jsonGen.writeStringField('LNAME',lName);
                jsonGen.writeStringField('EMAIL',selectedRecord.Email);
                jsonGen.writeStringField('PHONE',phone);
                jsonGen.writeEndObject(); //}
                jsonGen.writeEndObject(); //}
                String jsonData = jsonGen.getAsString(); 
                System.debug(jsonData);
                Http http= new Http();
                HttpRequest req = new HttpRequest();
                req.setMethod('PUT');
                req.setEndpoint(url);
                // for pushing the code to github
                req.setHeader('Authorization', 'Bearer' + + System.Label.Mailchimp_API_Key);

                req.setHeader('Content-Type','application/json');
                req.setBody(jsonData);
                HttpResponse response = http.send(req);
                system.debug(response.getBody());
                
                Integer maxSize=131072;
                Api_Log__c apiLog=new Api_Log__c();
                apiLog.Endpoint__c= url;
                apiLog.Method_Type__c='PUT';
                apiLog.Response_Code__c=String.valueOf(response.getStatusCode());
                if(jsonData!=null){
                    if(jsonData.length()>maxSize){
                        apiLog.Body__c=jsonData.substring(0,maxSize);
                    }else{
                        apiLog.Body__c=jsonData;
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
                
                if (response.getStatusCode() == 200)
                {
                    system.debug('SUCESS');
                }
                else
                {
                    system.debug('Error '+ response.getStatusCode());
                }
            }
            else 
                system.debug('Error. Email field should be filled to subscribe or unsubscribe to mailing list.');
        }
        catch(exception e)
        {
            List<String> errorEmails=new List<String>();
            errorEmails.add('exception@logicmount.com');
            errorEmails.add('hasan.ahmed@logicmount.com');
            Email_Logger.LogError('Error in MailChimpMailingList - ProspectOptingMailchimp','Message: '+e.getMessage()+'<br/>StackTrace: '+e.getStackTraceString(),errorEmails);  
        }
    }
    
}