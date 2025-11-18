public class EmailAttachment
{
    @invocableMethod(label='Send_Email_Attachment')
    public static void sendEmail(List<Id> clientId)
    {
        if(System.IsBatch() == false && System.isFuture() == false)
        { 
            // make your future call here 
            sendEmailFuture(clientId);
        }
    }
    
    @Future(callout=true)
    public static void sendEmailFuture(List<Id> clientId)
    {
        try
        {
            Id currentClientId=clientId[0];
            
            List<ContentDocumentLink> contentDocumentList= [SELECT ContentDocumentId,Id,LinkedEntityId FROM ContentDocumentLink WHERE LinkedEntityId = :currentClientId];
            System.debug(contentDocumentList);
            
            List<Id> allIds = new List<Id>();
            
            for(ContentDocumentLink cdl:contentDocumentList)
            {
                Id currentId;
                currentId = cdl.ContentDocumentId;
                allIds.add(currentId);
            }
            
            List<ContentVersion> contentVersionList = [SELECT Id,Title,VersionData,FileExtension,FileType,ContentSize,ContentModifiedDate FROM ContentVersion WHERE ContentDocumentId IN :allIds AND (Title Like '%Retainer%' OR Title Like '%retainer%') ];
            System.debug(contentVersionList);
            System.debug('Content Type' + contentVersionList[0].FileType);
            
            ContentVersion currentContentVersion = contentVersionList[0];
            
            //   ,OwnerId.SenderEmail
            Client__c currentClient = [Select Id,Email__c,Name,Phone__c from Client__c where id=:currentClientId];
            
            
            System.debug('Current Client " ' + currentClient);
            String email = currentClient.Email__c;
            String phone = currentClient.Phone__c;
            
            String firstName = currentClient.Name.split(' ').get(0);
            System.debug(firstName);
            String lastName = currentClient.Name.split(' ').get(1);
            System.debug(lastName);
            
            String name = lastName;
            
            List<Messaging.EmailFileAttachment> attachments = new List<Messaging.EmailFileAttachment>();
            
            for (ContentVersion file: contentVersionList)
            {
                Messaging.EmailFileAttachment efa = new Messaging.EmailFileAttachment();
                efa.setFileName(file.Title + '.' + file.FileExtension);
                efa.setBody(file.VersionData);
                attachments.add(efa);
            }
            System.debug('File Attachment : ' + attachments);
            
            Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
            string subject = 'Subject of the email';
            string emailBody = 'Your message' + '<br>Email Adddress:' + email + '<br>Contact Name:' + name + '<br>Phone : ' + phone;
            mail.setHTMLBody(emailBody);
            List<string> toAdds = new List<string>();
            toAdds.add('zaeemabad@logicmount.com');
            toAdds.add('hasan.ahmed@logicmount.com');
            mail.setToAddresses(toAdds);
            mail.setSubject(subject);
            mail.setFileAttachments(attachments);
            List<Messaging.SingleEmailMessage> lstMail = new List<Messaging.SingleEmailMessage>();
            lstMail.add(mail);
            Messaging.sendEmail(lstMail);
            
        }
        catch(exception e)
        {
            
            List<String> errorEmails=new List<String>();
            errorEmails.add('exception@logicmount.com');
            errorEmails.add('hasan.ahmed@logicmount.com');
            Email_Logger.LogError('Error in EmailAttachment - sendEmail','Message: '+e.getMessage()+'<br/>StackTrace: '+e.getStackTraceString(),errorEmails);
            
        }
    }
}