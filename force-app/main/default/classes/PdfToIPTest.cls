@isTest
public class PdfToIPTest
{
    private class Mock implements HttpCalloutMock
    {
        public HTTPResponse respond(HTTPRequest request)
        {
            HTTPResponse res = new HTTPResponse();
            res.setStatusCode(200);
            res.setBody('{"error":false,"type":"ipv6","ip":"2001:0db8:85a3:0000:0000:8a2e:0370:7334"}');
            return res;
        }
        
    }
    
    private class Mock1 implements HttpCalloutMock
    {
        public HTTPResponse respond(HTTPRequest request)
        {
            HTTPResponse res = new HTTPResponse();
            res.setStatusCode(200);
            res.setBody('{"error":true,"message":"Data is not valid base64."}');
            return res;
        }
        
    }
    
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
        Test.setMock(HttpCalloutMock.class, new Mock());
        PdfToIP.fetchIPFromFile(ids);
        Test.stopTest();
    }
    
    @isTest
    public static void case2()
    {
        
        Client__c currentClient = [Select Id from Client__c where name = 'Test zClient'];
        
        List<id> ids = new List<id>();
        ids.add(currentClient.Id);
        
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new Mock1());
        PdfToIP.fetchIPFromFile(ids);
        Test.stopTest();
    }
}