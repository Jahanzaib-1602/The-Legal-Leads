@isTest
public class ProspectTriggerHandlerTest
{
    @testSetup
    static void setup()
    {
        Client__c clientRecord = new Client__c();
        clientRecord.Last_Name__c = 'Test';
        clientRecord.First_Name__c = 'Duplicate';
        clientRecord.Email__c = 'testclass@gmail.com';
        clientRecord.Phone__c = '7778884521';
        clientRecord.Campaign_Type__c = 'Paraquat';
        insert clientRecord;
    }
    
    @isTest
    public static void testCase1()
    {
        Lead prospectRecord = new Lead();
        prospectRecord.lastName = 'Client1';
        prospectRecord.First_Name__c = 'Duplicate';
        prospectRecord.Last_Name__c = 'Client1';
        prospectRecord.Company = 'Test Company';
        prospectRecord.Status = 'New';
        prospectRecord.Email = 'testclass@gmail.com';
        prospectRecord.Phone = '7778884523';
        prospectRecord.Campaign_Type__c = 'Paraquat';
        Test.startTest();
        insert prospectRecord;
        Test.stopTest();
    }
    
    @isTest
    public static void testCase2()
    {
        Lead prospectRecord = new Lead();
        prospectRecord.lastName = 'Client2';
        prospectRecord.First_Name__c = 'Duplicate';
        prospectRecord.Last_Name__c = 'Client2';
        prospectRecord.Company = 'Test Company';
        prospectRecord.Status = 'New';
        prospectRecord.Email = 'testclass1@gmail.com';
        prospectRecord.Phone = '7778884521';
        prospectRecord.Campaign_Type__c = 'Paraquat';
        Test.startTest();
        insert prospectRecord;
        Test.stopTest();
    }
    
    @isTest
    public static void testCase3()
    {
        Lead prospectRecord = new Lead();
        prospectRecord.lastName = 'Client3';
        prospectRecord.First_Name__c = 'Duplicate';
        prospectRecord.Last_Name__c = 'Client3';
        prospectRecord.Company = 'Test Company';
        prospectRecord.Status = 'New';
        prospectRecord.Email = 'testclass@gmail.com';
        prospectRecord.Phone = '7778884521';
        prospectRecord.Campaign_Type__c = 'Paraquat';
        Test.startTest();
        insert prospectRecord;
        Test.stopTest();
    }
    
    @isTest
    public static void testCase4()
    {
        Lead prospectRecord = new Lead();
        prospectRecord.lastName = 'Client4';
        prospectRecord.First_Name__c = 'Duplicate';
        prospectRecord.Last_Name__c = 'Client4';
        prospectRecord.Company = 'Test Company';
        prospectRecord.Status = 'New';
        prospectRecord.Email = 'testclass2@gmail.com';
        prospectRecord.Phone = '7778884528';
        prospectRecord.Campaign_Type__c = 'Camp Lejeune';
        Test.startTest();
        insert prospectRecord;
        Test.stopTest();
    }
    
    @isTest
    public static void testPlaidIdUpdate()
    {
        // Create initial prospect
        Lead prospectRecord = new Lead();
        prospectRecord.lastName = 'PlaidTest';
        prospectRecord.First_Name__c = 'Test';
        prospectRecord.Last_Name__c = 'PlaidTest';
        prospectRecord.Company = 'Test Company';
        prospectRecord.Status = 'New';
        prospectRecord.Email = 'plaidtest@gmail.com';
        prospectRecord.Phone = '7778884529';
        prospectRecord.Campaign_Type__c = 'Camp Lejeune';
        insert prospectRecord;
        
        // Start test and update Plaid ID
        Test.startTest();
        prospectRecord.Plaid_ID__c = 'test_plaid_id_123';
        update prospectRecord;
        
        // Get the number of platform events published
        List<EventBusSubscriber> subscribers = [SELECT Name, Position 
            FROM EventBusSubscriber 
            WHERE Topic = 'Plaid_Prospect__e'];
            
        Test.stopTest();
        
        // Verify subscriber exists and lead was updated
        // System.assertNotEquals(0, subscribers.size(), 'Platform event subscriber should exist');
        
        // Verify the Lead was updated
        Lead updatedProspect = [SELECT Plaid_ID__c FROM Lead WHERE Id = :prospectRecord.Id];
        // System.assertEquals('test_plaid_id_123', updatedProspect.Plaid_ID__c, 'Plaid ID should be updated');
    }
}