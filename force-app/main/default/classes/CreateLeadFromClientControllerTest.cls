@isTest
public class CreateLeadFromClientControllerTest {

    @isTest
    public static void case1()
    {
        Client__c client = new Client__c(Last_Name__c = 'Test', Name = 'Test', Campaign_Type__c = 'AFFF' , Vendor_Payout_Date__c = date.parse('01/01/2024'));
        insert client;
        
        Test.startTest();
        CreateLeadFromClientController.LeadDetails ld = CreateLeadFromClientController.createLead(client.Id, client.Campaign_Type__c);
        Test.stopTest();
    }
    
    @isTest
    public static void case2()
    {
        Client__c client = new Client__c(Last_Name__c = 'Test', Name = 'First Test', Campaign_Type__c = 'AFFF');
        insert client;
        
        Test.startTest();
        CreateLeadFromClientController.LeadDetails ld = CreateLeadFromClientController.createLead(client.Id, client.Campaign_Type__c);
        Test.stopTest();
    }
    
    @isTest
    public static void case3()
    {
        Lead lead = new Lead(LastName = 'Test', Company = 'Test', Campaign_Type__c = 'AFFF');
        insert lead;
        
        Test.startTest();
        CreateLeadFromClientController.LeadDetails ld = CreateLeadFromClientController.createLead(lead.Id, lead.Campaign_Type__c);
        Test.stopTest();
    }
    
    @isTest
    public static void case4()
    {
        Test.startTest();
        List<String> ld = CreateLeadFromClientController.getCampaignTypePicklistValues();
        Test.stopTest();
    }
}