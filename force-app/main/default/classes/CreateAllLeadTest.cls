@isTest
public class CreateAllLeadTest
{
    private class Mock implements HttpCalloutMock
    {
        public HTTPResponse respond(HTTPRequest request)
        {
            HTTPResponse res = new HTTPResponse();
            res.setStatusCode(201);
            res.setBody('{"success":true,"leadID":"123456799"}');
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
    public static void createAllLead1()
    {
        
        Client__c currentClient = [Select Id from Client__c where name = 'Test zClient'];
        List<id> ids = new List<id>();
        ids.add(currentClient.Id);
        
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new Mock());
        CreateLeadNEC.createLeadNEC(ids);
        CreateLeadParaquat.createLeadParaquat(ids);
        CreateLeadTalcum.createLeadTalcum(ids);
        CreateLeadRoundUp.createLeadRoundUp(ids);
        CreateLeadAFFF.createLeadAFFF(ids);
        CreateLeadLAStorm.createLeadLAStorm(ids);
        CreateLeadHerniaMesh.createLeadHernia(ids);
        CreateLeadZantac.createLeadZantac(ids);
        CreateCampLejeune.createCampLejeune(ids);
        CreateLeadToxicHair.createLeadToxicHair(ids);
        CreateLeadToxicHairWH.createLeadToxicHair_WH(ids);
        CreateLeadTalcumVelawcity.CreateLeadTalcumVelawcity(ids);
        Test.stopTest();
    }
    
    @isTest
    public static void createAllLead2()
    {
        
        Client__c currentClient = [Select Id from Client__c where name = 'Test zClient'];
        currentClient.Name ='';
        update currentClient;
        List<id> ids = new List<id>();
        ids.add(currentClient.Id);
        
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new Mock());
        CreateLeadNEC.createLeadNEC(ids);
        CreateLeadParaquat.createLeadParaquat(ids);
        CreateLeadTalcum.createLeadTalcum(ids);
        CreateLeadRoundUp.createLeadRoundUp(ids);
        CreateLeadAFFF.createLeadAFFF(ids);
        CreateLeadLAStorm.createLeadLAStorm(ids);
        CreateLeadHerniaMesh.createLeadHernia(ids);
        CreateLeadZantac.createLeadZantac(ids);
        CreateCampLejeune.createCampLejeune(ids);
        CreateLeadToxicHair.createLeadToxicHair(ids);
        CreateLeadToxicHairWH.createLeadToxicHair_WH(ids);    
        CreateLeadTalcumVelawcity.CreateLeadTalcumVelawcity(ids); 
        Test.stopTest();
    }
    
    @isTest
    public static void createAllLead3()
    {
        
        Client__c currentClient = [Select Id from Client__c where name = 'Test zClient'];
        currentClient.Name_of_Claimant_if_calling_for_someone__c ='Salesforce Test';
        update currentClient;
        List<id> ids = new List<id>();
        ids.add(currentClient.Id);
        
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new Mock());
        CreateLeadRoundUp.createLeadRoundUp(ids);
        CreateLeadTalcumVelawcity.CreateLeadTalcumVelawcity(ids);         
        Test.stopTest();
    }
}