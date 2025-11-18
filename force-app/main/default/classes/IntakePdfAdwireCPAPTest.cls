@isTest 
public class IntakePdfAdwireCPAPTest
{
    
    @TestSetup
    static void makeData(){
        Account firm = new Account();
        firm.Name = 'Adwire Media Inc.';

        insert firm;
    }

     @isTest
    public static void testCase1()
    {
        Client__c newClient = new Client__c();
        newClient.Name = 'Test zClient';
        newClient.First_Visit__c = Datetime.now();
        newClient.Most_Recent_Visit__c = Datetime.now();
        newClient.Average_Time_Spent_Minutes__c = 60;
        newClient.First_Page_Visited__c = 'yes';
        newClient.Days_Visited__c = 10;
        
        insert newClient;
        
        List<Id> ids = new List<Id>();
        ids.add(newClient.Id);
        
        Test.startTest();
        IntakePdfAdwireCPAP.pdfAttachPara(ids);
        Test.stopTest();
    }
    
    @isTest
    public static void testCase2()
    {     
        List<Id> ids = new List<Id>();
     
        Test.startTest();
        IntakePdfAdwireCPAP.pdfAttachPara(ids);
        Test.stopTest();
    }

    @isTest
    public static void testCase3()
    {
        Account firm = [SELECT Id FROM Account WHERE Name = 'Adwire Media Inc.'];

        Client__c newClient = new Client__c();
        newClient.Name = 'Test zClient';
        newClient.First_Visit__c = Datetime.now();
        newClient.Most_Recent_Visit__c = Datetime.now();
        newClient.Average_Time_Spent_Minutes__c = 60;
        newClient.First_Page_Visited__c = 'yes';
        newClient.Days_Visited__c = 10;
        newClient.Firm2__c = firm.Id;
        newClient.campaign_type__c = 'CPAP';
        

        Test.startTest();
        insert newClient;
        
        List<Id> ids = new List<Id>();
        ids.add(newClient.Id);
        
        
        IntakePdfAdwireCPAP.pdfAttachPara(ids);
        Test.stopTest();
    }
}