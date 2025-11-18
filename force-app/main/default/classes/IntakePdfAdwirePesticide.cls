public class IntakePdfAdwirePesticide
{
    
    @invocableMethod(label='Intake_Pdf_Adwire_Pesticide')
    public static void pdfAttachPara(List<Id> clientId)
    {
        if(System.IsBatch() == false && System.isFuture() == false)
        { 
            // make your future call here 
            pdfAttachParaFuture(clientId);
        }
        
    }
    
    
    @Future(callout=true)
    public static void pdfAttachParaFuture(List<Id> clientId)
    {
        try
        {
            Id currentClient = clientId[0];
            System.debug('Id : ' + currentClient);
            
            PageReference getPdf = page.IntakePdfAdwirePesticide;
            getPdf.getParameters().put('id',currentClient);
            
            ContentVersion contentVersion = new ContentVersion();
            contentVersion.Title = 'intake_Pesticide.pdf';
            contentVersion.PathOnClient = 'intake_Pesticide.pdf';
            if(Test.isRunningTest())
            { 
                contentVersion.VersionData = blob.valueOf('Unit.Test');
            } else
            {
                contentVersion.VersionData = getPdf.getContentAsPDF();
            }
            contentVersion.IsMajorVersion = true;
            insert contentVersion;
            
            contentVersion = [SELECT ContentDocumentId FROM ContentVersion WHERE Id = :contentVersion.Id];
            
            //create ContentDocumentLink  record 
            ContentDocumentLink cdl = New ContentDocumentLink();
            cdl.LinkedEntityId = currentClient;
            cdl.ContentDocumentId = contentVersion.ContentDocumentId ;
            cdl.shareType = 'V';
            insert cdl;
            
        }
        catch(Exception e)
        {
            System.debug('Error : ' + e.getMessage());
            List<String> errorEmails=new List<String>();
            errorEmails.add('exception@logicmount.com');
            errorEmails.add('hasan.ahmed@logicmount.com');
            Email_Logger.LogError('Error in IntakePdfAdwirePesticide - pdfAttachParaFuture','Message: '+e.getMessage()+'<br/>StackTrace: '+e.getStackTraceString(),errorEmails);
        }
    }
}