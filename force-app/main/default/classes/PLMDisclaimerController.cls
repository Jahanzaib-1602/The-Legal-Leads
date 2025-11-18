public class PLMDisclaimerController {
    
    @AuraEnabled  
    public static string getLeadPMLdata(ID LeadID)
    {
        try
        {
            PMLDisclamierDoc.ApiResponse res=PMLDisclamierDoc.createDocument(LeadID);
            system.debug(res.statusCode);
            system.debug(res.responseBody);
            if(res.statusCode==200 || res.statusCode==201)
            {
                Lead getLead=[select id,Name,Phone,PLM_Disclaimer__c from Lead where id=:LeadID];
                //Conversations
                if(getLead.PLM_Disclaimer__c!=null && getLead.PLM_Disclaimer__c!='' )
                {
                    Id conExitId=null;
                    List<smagicinteract__Conversation__c> conLead=[select id from smagicinteract__Conversation__c where smagicinteract__Lead__c=:getLead.id];
                    if(conLead.size()>0)
                    {
                        conExitId=conLead[0].Id;
                    }
                    if(conExitId==null)
                    {
                        smagicinteract__Conversation__c conObject=new smagicinteract__Conversation__c ();
                        conObject.Name=getLead.Name;
                        conObject.smagicinteract__Lead__c=getLead.id;
                        conObject.smagicinteract__Object__c='lead';
                        insert conObject;
                        conExitId=conObject.id;
                    }
                        //SMS History
                        String senderId = Label.PLM_SMS_sender_Id; // Please replace the 'smsMagic'with your relevant sender ID.
                        smagicinteract__smsMagic__c smsObject = new smagicinteract__smsMagic__c();
                        smsObject.smagicinteract__SenderId__c = senderId;
                        smsObject.smagicinteract__PhoneNumber__c =getLead.Phone;
                        smsObject.smagicinteract__Name__c = getLead.Name; // recordsname
                        smsObject.smagicinteract__ObjectType__c = 'lead'; // recordtype
                        smsObject.smagicinteract__disableSMSOnTrigger__c = 0; // thisfield either be 0 or 1, if you specify the value as 1 then smswill not get send but entry of sms will get create under SMS History object
                        smsObject.smagicinteract__external_field__c =smagicinteract.ApexAPI.generateUniqueKey();
                        string url='https://app.pandadoc.com/a/#/documents/'+getLead.PLM_Disclaimer__c;
                        smsObject.smagicinteract__SMSText__c = url;
                        smsObject.smagicinteract__Lead__c=getLead.id;
                        smsObject.smagicinteract__Conversation__c=conExitId;
                        insert smsObject;      
                        system.debug(smsObject);
                        String Message='SMS sent succesfully';
                        return Message;  
                }
                else
                {
                    String Error=res.responseBody;
                    system.debug('Error::'+Error);
                    return error; 
                }
                
            }
            else
            {
                return (res.responseBody);
            }
        }
        catch(exception e)
        {
            
            List<String> errorEmails=new List<String>();
            errorEmails.add('exception@logicmount.com');
            errorEmails.add('hasan.ahmed@logicmount.com');
            Email_Logger.LogError('Error in PLMDisclaimerController - getLeadPMLdata','Message: '+e.getMessage()+'<br/>StackTrace: '+e.getStackTraceString(),errorEmails);
            String Error=e.getMessage();
            system.debug('Error::'+Error);
            return error; 
        }
    }
    
}