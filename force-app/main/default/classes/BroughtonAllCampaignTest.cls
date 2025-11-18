@isTest
public class BroughtonAllCampaignTest
{
    
    private class Mock implements HttpCalloutMock
    {
        public HTTPResponse respond(HTTPRequest request)
        {
            HTTPResponse res = new HTTPResponse();
            res.setStatusCode(200);
            res.setBody('{"success": true,"intakeId": "a042E00001DPi1SQAT"}');
            return res;
        }
    }
    
    private class Mock1 implements HttpCalloutMock
    {
        public HTTPResponse respond(HTTPRequest request)
        {
            HTTPResponse res = new HTTPResponse();
            res.setStatusCode(201);
            res.setBody('{"success": true,"intakeId": "a042E00001DPi1SQAT"}');
            return res;
        }
    }
    
    private class Mock2 implements HttpCalloutMock
    {
        public HTTPResponse respond(HTTPRequest request)
        {
            HTTPResponse res = new HTTPResponse();
            return res;
        }
    }
    
    private class Mock3 implements HttpCalloutMock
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
        newClient.First_Visit__c = Datetime.now();
        newClient.Most_Recent_Visit__c = Datetime.now();
        newClient.Average_Time_Spent_Minutes__c = 60;
        newClient.First_Page_Visited__c = 'yes';
        newClient.Days_Visited__c = 10;
        newClient.Verification_ID__c = '123';
        newClient.Verification_ID_2__c = '456';
       	newClient.PLM_IP_Address__c = '127.06.5.67';
        insert newClient;
    }
    
    
    @isTest
    public static void case1()
    {
        Client__c currentClient = [Select Id from Client__c where name = 'Test zClient'];
        
        List<id> ids1 = new List<id>();
        ids1.add(currentClient.Id);
        
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new Mock());
        BroughtonCampaignTalcum.campaignTalcum(ids1);
        BroughtonCampaignRoundUp.campaignRoundUp(ids1);
        BroughtonCampaignZantac.campaignZantac(ids1);
        BroughtonCampaignParaquat.CampaignParaquat(ids1);
        BroughtonCampaignHairProducts.campaignHairProducts(ids1);
        BroughtonCampaignCampLejeune.campaignCampLejeune(ids1);
        BroughtonCampaignHerniaMesh.campaignHerniaMesh(ids1);
        BroughtonCampaignSemaglutide.campaignSemaglutide(ids1);
        BroughtonCampaignAFFF.campaignBroughtonAFFF(ids1);
        BroughtonCampaignPFAS.campaignBroughtonPFAS(ids1);
        BroughtonCampaignNEC.campaignBroughtonNECFuture(ids1);
        BroughtonCampaignDepoBirthControl.campaignDepoBirthControl(ids1);
        Test.stopTest();
    }
    
    @isTest
    public static void case2()
    {
        Client__c currentClient = [Select Id from Client__c where name = 'Test zClient'];
        currentClient.Name ='';
        update currentClient;
        List<id> ids2 = new List<id>();
        ids2.add(currentClient.Id);
        
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new Mock1());
        BroughtonCampaignTalcum.campaignTalcum(ids2);
        BroughtonCampaignRoundUp.campaignRoundUp(ids2);
        BroughtonCampaignZantac.campaignZantac(ids2);
        BroughtonCampaignParaquat.CampaignParaquat(ids2);
        BroughtonCampaignHairProducts.campaignHairProducts(ids2);
        BroughtonCampaignCampLejeune.campaignCampLejeune(ids2);
        BroughtonCampaignHerniaMesh.campaignHerniaMesh(ids2);
        BroughtonCampaignSemaglutide.campaignSemaglutide(ids2);
        BroughtonCampaignAFFF.campaignBroughtonAFFF(ids2);
        BroughtonCampaignPFAS.campaignBroughtonPFAS(ids2);
        BroughtonCampaignNEC.campaignBroughtonNECFuture(ids2);
        BroughtonCampaignDepoBirthControl.campaignDepoBirthControl(ids2);
        Test.stopTest();
    }
    
    @isTest
    public static void case3()
    {
        Client__c currentClient = [Select Id from Client__c where name = 'Test zClient'];
        
        List<id> ids3 = new List<id>();
        ids3.add(currentClient.Id);
        
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new Mock2());
        BroughtonCampaignTalcum.campaignTalcum(ids3);
        BroughtonCampaignRoundUp.campaignRoundUp(ids3);
        BroughtonCampaignZantac.campaignZantac(ids3);
        BroughtonCampaignParaquat.CampaignParaquat(ids3);
        BroughtonCampaignHairProducts.campaignHairProducts(ids3);
        BroughtonCampaignCampLejeune.campaignCampLejeune(ids3);
        BroughtonCampaignHerniaMesh.campaignHerniaMesh(ids3);
        BroughtonCampaignSemaglutide.campaignSemaglutide(ids3);
        BroughtonCampaignAFFF.campaignBroughtonAFFF(ids3);
        BroughtonCampaignPFAS.campaignBroughtonPFAS(ids3);
        BroughtonCampaignNEC.campaignBroughtonNECFuture(ids3);
        BroughtonCampaignDepoBirthControl.campaignDepoBirthControl(ids3);
        Test.stopTest();
    }
    
    @isTest
    public static void case4()
    {
        Client__c currentClient = [Select Id from Client__c where name = 'Test zClient'];
        
        List<id> ids4 = new List<id>();
        ids4.add(currentClient.Id);
        
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new Mock3());
        BroughtonCampaignTalcum.campaignTalcum(ids4);
        BroughtonCampaignRoundUp.campaignRoundUp(ids4);
        BroughtonCampaignZantac.campaignZantac(ids4);
        BroughtonCampaignParaquat.CampaignParaquat(ids4);
        BroughtonCampaignHairProducts.campaignHairProducts(ids4);
        BroughtonCampaignCampLejeune.campaignCampLejeune(ids4);
        BroughtonCampaignHerniaMesh.campaignHerniaMesh(ids4);
        BroughtonCampaignSemaglutide.campaignSemaglutide(ids4);
        BroughtonCampaignAFFF.campaignBroughtonAFFF(ids4);
        BroughtonCampaignPFAS.campaignBroughtonPFAS(ids4);
        BroughtonCampaignNEC.campaignBroughtonNECFuture(ids4);
        BroughtonCampaignDepoBirthControl.campaignDepoBirthControl(ids4);
        Test.stopTest();
    }
}