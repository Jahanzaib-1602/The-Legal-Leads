@isTest
public class EmailAttachmentTest
{
    @testSetup
    public static void setup()
    {
        Client__c newClient = new Client__c();
        newClient.Name = 'Test zClient';
        newClient.First_Visit__c = Datetime.now();
        newClient.Most_Recent_Visit__c = Datetime.now();
        newClient.Average_Time_Spent_Minutes__c = 60;
        newClient.First_Page_Visited__c = 'yes';
        newClient.Days_Visited__c = 10;
        
        insert newClient;
        
        ContentVersion contentVersion = new ContentVersion(
            Title = 'Retainer',
            PathOnClient = 'retainer',
            VersionData = Blob.valueOf('Test Content'),
            IsMajorVersion = true
        );
        insert contentVersion;
        
        List<ContentDocument> documents = [SELECT Id, Title, LatestPublishedVersionId FROM ContentDocument];
        
        //create ContentDocumentLink  record 
        ContentDocumentLink cdl = New ContentDocumentLink();
        cdl.LinkedEntityId = newClient.id;
        cdl.ContentDocumentId = documents[0].Id;
        cdl.shareType = 'V';
        insert cdl;
    }
    
    @isTest
    public static void case1()
    {
        
        Client__c currentClient = [Select Id from Client__c where name = 'Test zClient'];
        
        List<id> ids = new List<id>();
        ids.add(currentClient.Id);
        
        Test.startTest();
        EmailAttachment.sendEmail(ids);
        Test.stopTest();
    }
}