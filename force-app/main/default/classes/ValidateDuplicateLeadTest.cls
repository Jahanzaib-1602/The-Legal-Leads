@isTest
public class ValidateDuplicateLeadTest {
    
    private class Mock implements HttpCalloutMock
    {
        public HTTPResponse respond(HTTPRequest request)
        {
            HTTPResponse res = new HTTPResponse();
            res.setStatusCode(200);
            res.setBody('{lead_id=21253223, price=0, status=Matched}');
            res.setStatus('Matched');
            return res;
        }
        
    }
    static testMethod void test1() {
        Lead duplicatePILead = new Lead(
            LastName = 'Doe',
            Company = 'Acme Inc.',
            Phone = '3105551212',
            Type_Of_Legal_Problem__c = 'Auto Accident Injury' ,
            Campaign_Type__c = 'PI - Live Transfer'
        );
        Test.startTest();
        insert duplicatePILead;
        List<Lead> listLead = new List<Lead>();
        listLead.add(duplicatePILead);
        Test.setMock(HttpCalloutMock.class, new Mock());
        ValidateDuplicateLead.pingEndpoint(listLead);
        Test.stopTest();
    }
 
    /*
    static testMethod void test3() {
        Lead duplicatePILead = new Lead(
            LastName = 'Doe',
            Company = 'Acme Inc.',
            Phone = '5555551212',
            Type_Of_Legal_Problem__c = 'Auto Accident Injury' ,
            Campaign_Type__c = 'PI - Live Transfer'
        );
        Test.startTest();
        insert duplicatePILead;
        List<Lead> listLead = new List<Lead>();
        listLead.add(duplicatePILead);
        Test.setMock(HttpCalloutMock.class, new Mock());
        ValidateDuplicateLead.pingEndpoint(listLead);
        Test.stopTest();
    }
    */

/*
        // Create a new lead with the required fields set
        Lead newLead = new Lead(
            LastName = 'Doe',
            Company = 'Acme Inc.',
            Primary_Phone__c = '555-555-1212',
            Type_Of_Legal_Problem__c = 'Personal Injury'
        );
        insert newLead;
        
        // Test that a duplicate lead is detected
        Lead duplicatePILead = new Lead(
            LastName = 'Doe',
            Company = 'Acme Inc.',
            Primary_Phone__c = '555-555-1212',
            Type_Of_Legal_Problem__c = 'Personal Injury' ,
            Campaign_Type__c = 'PI - General'
        );

         // Test that a no duplicate lead is detected
         Lead duplicateLead = new Lead(
            LastName = 'Doe',
            Company = 'Acme Inc.',
            Primary_Phone__c = '555-555-1212',
            Type_Of_Legal_Problem__c = 'Personal Injury'       
        );
        Test.startTest();
        insert duplicatePILead;
        insert duplicateLead;

        Test.stopTest();
        
        // Verify that the duplicate lead was detected and marked as a duplicate
        duplicatePILead = [SELECT Walker_Ping_Response__c FROM Lead WHERE Id = :duplicatePILead.Id];
        System.assertEquals('Duplicate', duplicatePILead.Walker_Ping_Response__c);
        
        // Verify that the lead not marked as a duplicate
        duplicateLead = [SELECT Walker_Ping_Response__c FROM Lead WHERE Id = :duplicateLead.Id];
        System.assertEquals(null, duplicateLead.Walker_Ping_Response__c);
*/
}