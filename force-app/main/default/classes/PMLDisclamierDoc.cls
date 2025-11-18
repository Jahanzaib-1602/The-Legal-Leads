public class PMLDisclamierDoc {
    public class ApiResponse{
        @AuraEnabled
        public Integer statusCode{get;set;}
        @AuraEnabled
        public String responseBody{get;set;}
        
    }
    @AuraEnabled
    public static ApiResponse createDocument(String leadId)
    {
        try
        {
            system.debug('PMLDisclamierDoc');
            boolean clientRecordId=true;
            Lead leadRecord;
            Client__c clientRecord;
            String lName;
            String email;
            String PMLTempId=Label.PLM_Disclaimer_Template_ID;
            String fName;
            String fullName;
            String dSent=Date.today().format();
            String compare=leadId.substring(0,3);
            if(compare=='00Q')
            {
                clientRecordId=false;
            }
            List<Api_Log__c> allLogs=new List<Api_Log__c>();
            PanaDoc_Api_Key__mdt authKey=[Select Id,Key__c from PanaDoc_Api_Key__mdt limit 1];
            Map<String,String> apiHeaders=new Map<String,String>();
            apiHeaders.put('Authorization',authKey.Key__c);
            apiHeaders.put('Content-Type','application/json');
            if(clientRecordId==false)
            {
                system.debug('leadRecord');
                leadRecord=[Select Id, Name,FirstName,LastName,Email, PLM_Disclaimer__c from Lead Where Id=:leadId];
                if(leadRecord.PLM_Disclaimer__c!=null && leadRecord.PLM_Disclaimer__c!='')
                {
                    system.debug('not null');
                    ApiResponse errorRes=new ApiResponse();
                    errorRes.statusCode=200;
                    errorRes.responseBody=leadRecord.PLM_Disclaimer__c;
                    return errorRes;
                }
                fName=leadRecord.FirstName==Null?'':leadRecord.FirstName;
                lName=leadrecord.LastName==Null?'':leadRecord.LastName;
                email=leadRecord.Email==Null?'':leadRecord.Email;
                fullName=leadRecord.Name==Null?'':leadRecord.Name;
            }
            else
            {
                system.debug('clientRecord');
                clientRecord=[Select Id, Name,First_Name__c,Last_Name__c,Email__c, PLM_Disclaimer__c from Client__c Where Id=:leadId];
                if(clientRecord.PLM_Disclaimer__c!=null && clientRecord.PLM_Disclaimer__c!='')
                {
                    system.debug('not null');
                    ApiResponse errorRes=new ApiResponse();
                    errorRes.statusCode=200;
                    errorRes.responseBody=clientRecord.PLM_Disclaimer__c;
                    return errorRes;
                }
                fName=clientRecord.First_Name__c==Null?'':clientRecord.First_Name__c;
                lName=clientRecord.Last_Name__c==Null?'':clientRecord.Last_Name__c;
                email=clientRecord.Email__c	==Null?'':clientRecord.Email__c	;
                fullName=clientRecord.Name==Null?'':clientRecord.Name;
                
            }
            system.debug('full name::'+fullName);
            ApiCaller.ApiResponse templateDetailsApiCall=ApiCaller.apiCall('https://api.pandadoc.com/public/v1/templates/'+PMLTempId+'/details','GET',null,apiHeaders);
            allLogs.add(templateDetailsApiCall.apiLog);
            if(templateDetailsApiCall.statusCode==200)
            {
                PandaTempParser templateApiRes=PandaTempParser.parse(templateDetailsApiCall.responseBody);
                system.debug('Template Name: '+templateApiRes.name);
                String documentBody='{"name":"'+templateApiRes.name+'","template_uuid":"'+PMLTempId+'","recipients":[{"email":"'+email+'","first_name":"'+fName+'","last_name":"'+lName+
                    '","role":"Client"}';
                for(PandaTempParser.Roles role:templateApiRes.roles)
                {
                    if(role.preassigned_person!=Null){
                        documentBody+=',{"email":"'+role.preassigned_person.email+'"}';
                    }
                }
                documentBody+='],"tokens":[{"name":"Lead.FullName","value":"'+fullName+'"},{"name":"Lead.DateSentContract","value":"'+dSent+'"}]}';
                ApiCaller.ApiResponse finalResponse=ApiCaller.apiCall('https://api.pandadoc.com/public/v1/documents','POST',documentBody,apiHeaders);
                allLogs.add(finalResponse.apiLog);
                if(finalResponse.statusCode==200 || finalResponse.statusCode==201)
                {
                    PandaDocIdParser docIdRes=PandaDocIdParser.parse(finalResponse.responseBody);
                    ApiResponse createdDocId=new ApiResponse();
                    createdDocId.statusCode=201;
                    createdDocId.responseBody=docIdRes.id;
                    if(clientRecordId==false)
                    {
                        leadRecord.PLM_Disclaimer__c=docIdRes.id;
                        system.debug('leadRecord');
                    }
                    else
                    {
                        clientRecord.PLM_Disclaimer__c=docIdRes.id;
                        system.debug('clientRecord');
                    }
                    system.debug('docId'+docIdRes.id);
                    if(clientRecordId==false)
                    {
                        update leadRecord;
                    }
                    else
                    {
                        update clientRecord;
                    }
                    if(allLogs.size()>0)
                    {
                        insert allLogs;
                    }
                    return createdDocId;
                }
                else
                {
                    ApiResponse errorRes=new ApiResponse();
                    errorRes.statusCode=400;
                    system.debug(finalResponse.responseBody);
                    errorRes.responseBody=finalResponse.responseBody.remove('[').remove(']').remove('{').remove('}');
                    if(allLogs.size()>0)
                    {
                        insert allLogs;
                    }
                    return errorRes;
                }
            }
            else
            {
                ApiResponse errorRes=new ApiResponse();
                errorRes.statusCode=400;
                errorRes.responseBody='Error in getting Template details from PandaDoc Api.';
                if(allLogs.size()>0)
                {
                    insert allLogs;
                }
                return errorRes;
            }
        }
        catch(exception e)
        {
            List<String> errorEmails=new List<String>();
            errorEmails.add('exception@logicmount.com');
            errorEmails.add('hasan.ahmed@logicmount.com');
            errorEmails.add('laraib.fatima@logicmount.com');
            Email_Logger.LogError('Error in PMLDisclamierDoc - createDocument','Message: '+e.getMessage()+'<br/>StackTrace: '+e.getStackTraceString(),errorEmails);
            ApiResponse errorRes=new ApiResponse();
            errorRes.statusCode=400;
            errorRes.responseBody=e.getMessage();
            return errorRes;
        }
        
    }
}