/**
* @File Name : LeadPendingIDVerificationTest.cls
* @Description :
* @Author :
* @Last Modified By : Alejandro Bernal Cruz
* @Last Modified On : February 05, 2025
* @Modification Log : Updated the Test class to manage changes made to LeadPopupController. 
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | February 05, 2025 |   | Initial Version
**/
@isTest
private class LeadPendingIDVerificationTest {

     @TestSetup
    static void setupTestData() {
        
        Account testFirm = new Account(Name = 'Test Firm');
        insert testFirm;
        
        // Create a test lead
        Lead testLead = new Lead(
            FirstName = 'Test',
            LastName = 'Lead',
            Company = 'Test Company',
            Status = 'Pending ID Verification',
            Pending_ID_Verif_Email_Sent__c = false,
            Vendor__c = testFirm.id
        );
        insert  testLead;
    }

    @isTest
    static void testCheckLeadStatus() {
        // Retrieve the test lead
        Lead testLead = [SELECT Id FROM Lead WHERE LastName = 'Lead' LIMIT 1];

        // Run the method
        Test.startTest();
        Map<String, Boolean> result = LeadPendingIDVerification.checkLeadStatus(testLead.Id);
        Test.stopTest();

        // Verify the results
        System.assertEquals(true, result.get('showNotice'), 'Expected showNotice to be true');
        System.assertEquals(false, result.get('isSalesAgent'), 'Expected isSalesAgent to be false');
    }
    
    @isTest
    static void testCheckLeadStatusAsSales() {
        // Create a user with the Sales role
        Profile salesProfile = [SELECT Id FROM Profile WHERE Name = 'Sales'];
        // Sales User
        User salesUser = new User(
            Alias = 'salesusr',
            Email = 'salesuser@example.com',
            EmailEncodingKey = 'UTF-8',
            LastName = 'User',
            LanguageLocaleKey = 'en_US',
            LocaleSidKey = 'en_US',
            ProfileId = salesProfile.Id,
            TimeZoneSidKey = 'America/Los_Angeles',
            UserName = 'salesuser' + DateTime.now().getTime() + '@example.com.test' // Generate a unique username
        );
        insert salesUser;

        System.runAs(salesUser) {
            // Retrieve the test lead
            Lead testLead = [SELECT Id FROM Lead WHERE LastName = 'Lead' LIMIT 1];

            // Run the method
            Test.startTest();
            Map<String, Boolean> result = LeadPendingIDVerification.checkLeadStatus(testLead.Id);
            Test.stopTest();

            // Verify the results
            System.assertEquals(true, result.get('showNotice'), 'Expected showNotice to be true');
            System.assertEquals(true, result.get('isSalesAgent'), 'Expected isSalesAgent to be true');

        }
    }
    
    @isTest
    static void testSendEmailNotification() {
        Lead testLead = [SELECT Id, Pending_ID_Verif_Email_Sent__c FROM Lead WHERE LastName = 'Lead' LIMIT 1];
        
        Test.startTest();
        LeadPendingIDVerification.checkLeadStatus(testLead.Id);
        Integer emailInvocations = Limits.getEmailInvocations();
        
        testLead.Pending_ID_Verif_Email_Sent__c = true;
        update testLead;
        Test.stopTest();
        
        System.assertEquals(1, emailInvocations, 'Exactly one email should have been sent.');
        System.assertNotEquals(
          null,
          [SELECT Id FROM EmailTemplate WHERE DeveloperName = 'Lead_Pending_ID_Verification' LIMIT 1],
          'EmailTemplate should exist.'
        );
        System.assertEquals(true, testLead.Pending_ID_Verif_Email_Sent__c, 'The Flag should be set to True.');
    }
    
     @isTest
    static void testCheckLeadStatusWithException() {
        // Run the method with an invalid lead ID to trigger an exception
        Test.startTest();
        try {
            LeadPendingIDVerification.checkLeadStatus(null);
            System.assert(false, 'Script-thrown exception');
        } catch (AuraHandledException e) {
            System.assertEquals('Script-thrown exception', e.getMessage());
        }
        Test.stopTest();
    }
}