@isTest
public class AdwireAPIPushCPAPTest
{
    
    private class Mock implements HttpCalloutMock
    {
        public HTTPResponse respond(HTTPRequest request)
        {
            HTTPResponse res = new HTTPResponse();
            res.setStatusCode(201);
            return res;
        }
    }
    
    private class Mock1 implements HttpCalloutMock
    {
        public HTTPResponse respond(HTTPRequest request)
        {
            HTTPResponse res = new HTTPResponse();
            res.setStatusCode(200);
            res.setBody('Test Lead#Lead Received');
            return res;
        }
    }
    
    private class Mock2 implements HttpCalloutMock
    {
        public HTTPResponse respond(HTTPRequest request)
        {
            HTTPResponse res = new HTTPResponse();
            res.setStatusCode(400);
            return res;
        }
    }
    
    private class Mock3 implements HttpCalloutMock
    {
        public HTTPResponse respond(HTTPRequest request)
        {
            HTTPResponse res = new HTTPResponse();
            return res;
        }
    }
    
    private class Mock4 implements HttpCalloutMock
    {
        public HTTPResponse respond(HTTPRequest request)
        {
            HTTPResponse res = new HTTPResponse();
            res.setStatusCode(200);
            res.setBody('Fail#');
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
        
        ContentVersion contentVersion1 = new ContentVersion(
            Title = 'POA',
            PathOnClient = 'POA',
            VersionData = Blob.valueOf('Test Content'),
            IsMajorVersion = true
        );
        insert contentVersion1;
        
        ContentVersion contentVersion2 = new ContentVersion(
            Title = 'Intake',
            PathOnClient = 'Intake',
            VersionData = Blob.valueOf('Test Content'),
            IsMajorVersion = true
        );
        insert contentVersion2;
        
        List<ContentDocument> documents = [SELECT Id, Title, LatestPublishedVersionId FROM ContentDocument];
        
        //create ContentDocumentLink  record 
        ContentDocumentLink cdl = New ContentDocumentLink();
        cdl.LinkedEntityId = newClient.id;
        cdl.ContentDocumentId = documents[0].Id;
        cdl.shareType = 'V';
        insert cdl;
        
        ContentDocumentLink cdl1 = New ContentDocumentLink();
        cdl1.LinkedEntityId = newClient.id;
        cdl1.ContentDocumentId = documents[1].Id;
        cdl1.shareType = 'V';
        insert cdl1;
        
        ContentDocumentLink cdl2 = New ContentDocumentLink();
        cdl2.LinkedEntityId = newClient.id;
        cdl2.ContentDocumentId = documents[2].Id;
        cdl2.shareType = 'V';
        insert cdl2;
        
        Client__c noFileClient = new Client__c();
        noFileClient.Name = 'Test NullClient';
        noFileClient.First_Visit__c = Datetime.now();
        noFileClient.Most_Recent_Visit__c = Datetime.now();
        noFileClient.Average_Time_Spent_Minutes__c = 50;
        noFileClient.First_Page_Visited__c = 'yes';
        noFileClient.Days_Visited__c = 20;
                
        insert noFileClient;
        
    }
    
    @isTest
    public static void case1()
    {
        Client__c currentClient = [Select Id from Client__c where name = 'Test NullClient'];
        List<id> ids1 = new List<id>();
        ids1.add(currentClient.Id);
        
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new Mock());
        AdwireAPIPushCPAP.adwireSend(ids1);
        Test.stopTest();
    }
    
    @isTest
    public static void case2()
    {
        Client__c currentClient = [Select Id from Client__c where name = 'Test zClient'];
        
        List<id> ids2 = new List<id>();
        ids2.add(currentClient.Id);
        
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new Mock());
        AdwireAPIPushCPAP.adwireSend(ids2);
        Test.stopTest();
    }
    
    @isTest
    public static void case3()
    {
        Client__c currentClient = [Select Id from Client__c where name = 'Test zClient'];
        
        List<id> ids3 = new List<id>();
        ids3.add(currentClient.Id);
        
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new Mock1());
        AdwireAPIPushCPAP.adwireSend(ids3);
        Test.stopTest();
    }
    
    @isTest
    public static void case4()
    {
        Client__c currentClient = [Select Id from Client__c where name = 'Test zClient'];
        
        List<id> ids4 = new List<id>();
        ids4.add(currentClient.Id);
        
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new Mock2());
        AdwireAPIPushCPAP.adwireSend(ids4);
        Test.stopTest();
    }
    
    @isTest
    public static void case5()
    {
        Client__c currentClient = [Select Id from Client__c where name = 'Test zClient'];
        
        List<id> ids5 = new List<id>();
        ids5.add(currentClient.Id);
        
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new Mock3());
        AdwireAPIPushCPAP.adwireSend(ids5);
        Test.stopTest();
    }
    
    @isTest
    public static void case6()
    {
        Client__c currentClient = [Select Id from Client__c where name = 'Test zClient'];
        currentClient.Name ='';
        update currentClient;
        List<id> ids5 = new List<id>();
        ids5.add(currentClient.Id);
        
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new Mock());
        AdwireAPIPushCPAP.adwireSend(ids5);
        Test.stopTest();
    }
    
    @isTest
    public static void case7()
    {
        Client__c noFileClient = new Client__c();
        noFileClient.Name = 'Test NullClient';
        noFileClient.First_Visit__c = Datetime.now();
        noFileClient.Most_Recent_Visit__c = Datetime.now();
        noFileClient.Average_Time_Spent_Minutes__c = 50;
        noFileClient.First_Page_Visited__c = 'yes';
        noFileClient.Days_Visited__c = 20;
        noFileClient.First_Page_Visited__c = 'yes';
        noFileClient.Days_Visited__c = 20;
                
        insert noFileClient;
        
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
        cdl.LinkedEntityId = noFileClient.id;
        cdl.ContentDocumentId = documents[0].Id;
        cdl.shareType = 'V';
        insert cdl;
        
        List<id> ids1 = new List<id>();
        ids1.add(noFileClient.Id);
        
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new Mock());
        AdwireAPIPushCPAP.adwireSend(ids1);
        Test.stopTest();
    }
    
    @isTest
    public static void case8()
    {
        Client__c currentClient = [Select Id from Client__c where name = 'Test NullClient'];
        
        List<id> ids1 = new List<id>();
        ids1.add(currentClient.Id);
        
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new Mock4());
        AdwireAPIPushCPAP.adwireSend(ids1);
        Test.stopTest();
    }

       
    @isTest
    public static void case9() {
        Boolean result = AdwireAPIPushCPAP.checkInjury('New or Worsening Asthma');
        System.assertEquals(true, result, 'Expected checkInjury to return true for accepted injury');
    }
    
    @isTest
    public static void case10() {
        Boolean result = AdwireAPIPushCPAP.checkInjury('Broken Arm');
        System.assertEquals(false, result, 'Expected checkInjury to return false for unaccepted injury');
    }
    
    @isTest
    public static void case12()
    {
        Client__c currentClient = [Select Id from Client__c where name = 'Test NullClient'];
        currentClient.Social_Security__c='569856569';
        update currentClient;
        List<id> ids12 = new List<id>();
        ids12.add(currentClient.Id);
        
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new Mock2());
        AdwireAPIPushCPAP.adwireSend(ids12);
        Test.stopTest();
    }

}