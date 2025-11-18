@isTest
public class LegalCallsParaquatTest
{
    
/*    private class Mock implements HttpCalloutMock
    {
        public HTTPResponse respond(HTTPRequest request)
        {
            HTTPResponse res = new HTTPResponse();
            res.setStatusCode(200);
            return res;
        }
    } */
    
    private class Mock1 implements HttpCalloutMock
    {
        public HTTPResponse respond(HTTPRequest request)
        {
            HTTPResponse res = new HTTPResponse();
            res.setStatusCode(200);
            //res.setBody('Invalid data/parameters please review your post');
            res.setBody('{"attempt":"0190323b-5bac-42d8-89cc-d8363e598609","id":"0190323b-5bac-42d8-89cc-d8363e598609","request_id":"0190323b-5bac-42d8-89cc-d8363e598609","status":"success"}');
            return res;
        }
    }
    
    private class Mock2 implements HttpCalloutMock
    {
        public HTTPResponse respond(HTTPRequest request)
        {
            HTTPResponse res = new HTTPResponse();
            res.setBody('Success Lead #21 <br/>Lead ID:<br/>21');
            res.setStatusCode(200);
            return res;
        }
    }
   

    
    private class Mock3 implements HttpCalloutMock
    {
        public HTTPResponse respond(HTTPRequest request)
        {
            HTTPResponse res = new HTTPResponse();
            res.setStatusCode(400);
            return res;
        }
    }
    
        private class Mock4 implements HttpCalloutMock
    {
        public HTTPResponse respond(HTTPRequest request)
        {
            HTTPResponse res = new HTTPResponse();
            res.setBody('{"title": "Improper phone Format","detail": "Format needs to be either 11 digits starting with 1 or 10 digits not starting with 1. Example: 15554447777 or 5554447777"}');
            return res;
        }
    }
    
    
    @testSetup
    public static void setup()
    {
        Client__c newClient = new Client__c();
        newClient.Name = 'Test zClient';
        newClient.Birth_Date__c ='01/01/2000';
        newClient.First_Visit__c = Datetime.now();
        newClient.Most_Recent_Visit__c = Datetime.now();
        newClient.Pharmacy_Name__c = 'Test Pharma';
        newClient.How_did_you_know_causes_cancer__c= 'Test';
        newClient.Phone__c = '123456789';
        
        insert newClient;
        
        ContentVersion contentVersion = new ContentVersion(
            Title = 'Retainer',
            PathOnClient = 'retainer',
            VersionData = Blob.valueOf('Test Content'),
            IsMajorVersion = true
        );
        insert contentVersion;
        
        ContentVersion contentVersion1 = new ContentVersion(
            Title = 'Intake',
            PathOnClient = 'Intake',
            VersionData = Blob.valueOf('Test Content'),
            IsMajorVersion = true
        );
        insert contentVersion1;
        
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
        
 /*       Client__c noFileClient = new Client__c();
        noFileClient.Name = 'Test NullClient';
        noFileClient.First_Visit__c = Datetime.now();
        noFileClient.Most_Recent_Visit__c = Datetime.now();
        noFileClient.Average_Time_Spent_Minutes__c = 50;
        noFileClient.First_Page_Visited__c = 'yes';
        noFileClient.Days_Visited__c = 20;
        
        insert noFileClient; */
        
    }
    /*
    @isTest
    public static void case1()
    {
        Client__c currentClient = [Select Id from Client__c where name = 'Test NullClient'];
        List<id> ids1 = new List<id>();
        ids1.add(currentClient.Id);
        
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new Mock());
        LegalCallsParaquat.legalCallsParaquat(ids1);
        Test.stopTest();
    }
    */
    @isTest
    public static void case2()
    {
        Client__c currentClient = [Select Id from Client__c where name = 'Test zClient'];
        
        List<id> ids2 = new List<id>();
        ids2.add(currentClient.Id);
        
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new Mock1());
        LegalCallsParaquat.campaignLegalCallsParaquat(ids2);
        LegalCallsParaquatSR.legalCallsParaquatSR(ids2);
        Test.stopTest();
    }
    
    @isTest
    public static void case3()
    {
        Client__c currentClient = [Select Id from Client__c where name = 'Test zClient'];
        List<id> ids3 = new List<id>();
        ids3.add(currentClient.Id);
        
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new Mock3());
        LegalCallsParaquat.campaignLegalCallsParaquat(ids3);
        LegalCallsParaquatSR.legalCallsParaquatSR(ids3);
        Test.stopTest();
    }
    
    @isTest
    public static void case4()
    {
        Client__c currentClient = [Select Id from Client__c where name = 'Test zClient'];
        currentClient.Name_of_Claimant_if_calling_for_someone__c='Claimant Name';
        update currentClient;
        List<id> ids4 = new List<id>();
        ids4.add(currentClient.Id);
        
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new Mock2());
        LegalCallsParaquat.campaignLegalCallsParaquat(ids4);
        LegalCallsParaquatSR.legalCallsParaquatSR(ids4);
        Test.stopTest();
    }
    
    @isTest
    public static void case5()
    {
        Client__c currentClient = [Select Id from Client__c where name = 'Test zClient'];
        currentClient.Name='Name';
        update currentClient;
        List<id> ids5 = new List<id>();
        ids5.add(currentClient.Id);
        
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new Mock2());
        LegalCallsParaquat.campaignLegalCallsParaquat(ids5);
        LegalCallsParaquatSR.legalCallsParaquatSR(ids5);
        Test.stopTest();
    }
    
    
    @isTest
    public static void case6()
    {
        Client__c currentClient = [Select Id from Client__c where name = 'Test zClient'];
        currentClient.Name_of_Claimant_if_calling_for_someone__c='Claimant';
        update currentClient;
        List<id> ids4 = new List<id>();
        ids4.add(currentClient.Id);
        
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new Mock2());
        LegalCallsParaquat.campaignLegalCallsParaquat(ids4);
        LegalCallsParaquatSR.legalCallsParaquatSR(ids4);
        Test.stopTest();
    }
    
    @isTest
    public static void case7()
    {
        Client__c currentClient = [Select Id from Client__c where name = 'Test zClient'];
        currentClient.How_did_you_know_causes_cancer__c ='TV';
        update currentClient;
        List<id> ids7 = new List<id>();
        ids7.add(currentClient.Id);
        
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new Mock2());
        LegalCallsParaquat.campaignLegalCallsParaquat(ids7);
        LegalCallsParaquatSR.legalCallsParaquatSR(ids7);
        Test.stopTest();
    }
    
    
 /*    
    
    @isTest
    public static void case8()
    {
        Client__c currentClient = [Select Id from Client__c where name = 'Test zClient'];
        currentClient.Gender__c ='Male';
        update currentClient;
        List<id> ids4 = new List<id>();
        ids4.add(currentClient.Id);
        
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new Mock2());
        LegalCallsParaquat.legalCallsParaquat(ids4);
        Test.stopTest();
    }
    @isTest
    public static void case9()
    {
        Client__c currentClient = [Select Id from Client__c where name = 'Test zClient'];
        currentClient.Gender__c ='Female';
        update currentClient;
        List<id> ids5 = new List<id>();
        ids5.add(currentClient.Id);
        
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new Mock2());
        LegalCallsParaquat.legalCallsParaquat(ids5);
        Test.stopTest();
    } 
    */

}