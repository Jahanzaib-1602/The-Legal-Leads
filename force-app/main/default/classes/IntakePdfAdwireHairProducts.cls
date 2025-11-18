public class IntakePdfAdwireHairProducts 
{
	 
    @invocableMethod(label='Intake_Pdf_Adwire_Hair_Products')
    public static void pdfAttachHair(List<Id> clientId)
    {
        if(System.IsBatch() == false && System.isFuture() == false)
        { 
            // make your future call here 
            pdfAttachHairFuture(clientId);
        }
        
    }
    
    
    @Future(callout=true)
    public static void pdfAttachHairFuture(List<Id> clientId)
    {
        try
        {
            Id currentClient = clientId[0];
            System.debug('Id : ' + currentClient);
            
            PageReference getPdf = page.IntakePdfAdwireHairProducts;
            getPdf.getParameters().put('id',currentClient);
            
            ContentVersion contentVersion = new ContentVersion();
            contentVersion.Title = 'intake_Hair_Products.pdf';
            contentVersion.PathOnClient = 'intake_Hair_Products.pdf';
           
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
            system.debug('CDL Print' + cdl);
            cdl.LinkedEntityId = currentClient;
            cdl.ContentDocumentId = contentVersion.ContentDocumentId ;
            cdl.shareType = 'V';
            insert cdl;
            
        }
        catch(Exception e)
        {
            System.debug('Error : ' + e.getMessage());
            List<String> errorEmails=new List<String>();
            errorEmails.add('it@expressmarketinginc.com');
            Email_Logger.LogError('Error in IntakePdfAdwireHair - pdfAttachHairFuture','Message: '+e.getMessage()+'<br/>StackTrace: '+e.getStackTraceString(),errorEmails);
        }
    }
}