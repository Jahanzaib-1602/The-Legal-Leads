/**
* @File Name : LeadPopupControllerTest.cls
* @Description :
* @Author :
* @Last Modified By : Alejandro Bernal Cruz
* @Last Modified On : December 09, 2024
* @Modification Log : Updated the Test class to manage changes made to LeadPopupController. 
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | December 09, 2024 |   | Updated Version
**/
@IsTest
public class LeadPopupControllerTest {

    @TestSetup
    static void setupTestData() {
        
        Account testFirm = new Account(Name = 'Test Firm');
        insert testFirm;
        
        // Create a test lead that is more than 90 days old
        Lead oldLead = new Lead(
            LastName = 'Old Lead', 
            Company = 'Test Company',
            Visit_Date__c = Date.today().addDays(-95),
            Vendor__c = testFirm.id
        );
        insert oldLead;
        

        // Create a test lead that is less than 90 days old
        Lead recentLead = new Lead(
            LastName = 'Recent Lead', 
            Company = 'Test Company',
            Visit_Date__c = Date.today().addDays(-30),
            Source_Inquiry_Date__c =Date.today().addDays(-30),
            Vendor__c = testFirm.id
        );
        insert recentLead;

        // Create a test lead without a Source Inquiry Date or Visit Date
        Lead missingSourceInquiryDateLead = new Lead(
            LastName = 'No Inquiry Date Lead', 
            Company = 'Test Company',
            Vendor__c = testFirm.id
        );
        insert missingSourceInquiryDateLead;
    }

    @IsTest
    static void testOldLead() {
        // Get the test lead that is more than 90 days old
        Lead testLead = [SELECT Id FROM Lead WHERE LastName = 'Old Lead' LIMIT 1];

        Test.startTest();
        Map<String, Boolean> result = LeadPopupController.checkLeadInfo(testLead.Id);
        Test.stopTest();

        // Verify that the lead is 90 days old or more
        System.assertEquals(true, result.get('showCreationNotice'), 'The lead should show a creation notice.');
    }

    @IsTest
    static void testRecentLead() {
        // Get the test lead that is less than 90 days old
        Lead testLead = [SELECT Id FROM Lead WHERE LastName = 'Recent Lead' LIMIT 1];

        Test.startTest();
        Map<String, Boolean> result = LeadPopupController.checkLeadInfo(testLead.Id);
        Test.stopTest();

        // Verify that the lead is less than 90 days old
        System.assertEquals(false, result.get('showCreationNotice'), 'The lead should not show a creation notice.');
    }

    @IsTest
    static void testMissingSourceInquiryDate() {
        // Get the test lead with missing Source Inquiry Date
        Lead testLead = [SELECT Id FROM Lead WHERE LastName = 'No Inquiry Date Lead' LIMIT 1];

        Test.startTest();
        Map<String, Boolean> result = LeadPopupController.checkLeadInfo(testLead.Id);
        Test.stopTest();

        // Verify that the lead does not show a creation notice (since the date is missing)
        System.assertEquals(true, result.get('missingDates'), 'The lead with missing Source Inquiry Date and Visit Date: should not show a creation notice.');
    }
}