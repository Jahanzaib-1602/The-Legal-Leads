@isTest
public class PlaidVerificationIncompleteReminderTest {
  @testSetup
  static void setupTestData() {
    // Create a test vendor that requires Plaid verification
    Account testVendor = new Account(Name = 'Test Vendor', Requires_Plaid_Verification__c = true);
    insert testVendor;

    // Create a lead that has incomplete verification and is associated with the vendor
    Lead testLead = new Lead(
      FirstName = 'Test',
      LastName = 'Lead',
      Company = 'Test Company',
      ID_Verification_Status__c = 'pending',
      Diagnosis__c = 'Brain Cancer',
      Date_Diagnosed_Injury_Date__c = '2024-01-01',
      Coached_or_incentivized__c = 'No',
      Understand_firm_will_verify_claim_dx__c = 'Yes',
      Where_diagnosed_name__c = 'Hospital',
      Where_diagnosed_address__c = '123 Street',
      State_of_Diagnosis__c = 'CA',
      Received_Treatment__c = 'Yes',
      When_1st_exposed_used__c = '2000',
      When_last_exposed_used__c = '2010',
      When_did_you_know_causes_cancer__c = '2015',
      How_did_you_know_causes_cancer__c = 'News',
      Vendor__c = testVendor.Id
    );
    insert testLead;
  }

  @isTest
  static void testPlaidReminderShouldShow() {
    // Get the test lead
    Lead testLead = [SELECT Id FROM Lead LIMIT 1];

    // Call the method under test
    Test.startTest();
    Boolean result = PlaidVerificationIncompleteReminder.triggerPlaidReminder(testLead.Id);
    Test.stopTest();

    // Assert that the reminder should be shown
    System.assertEquals(
      true,
      result,
      'Reminder should be shown when verification is pending and vendor requires Plaid verification.'
    );
  }

  @isTest
  static void testPlaidReminderShouldNotShowWithoutVendorRequirement() {
    // Create a new vendor that does not require Plaid verification
    Account noPlaidVendor = new Account(
      Name = 'No Plaid Vendor',
      Requires_Plaid_Verification__c = false
    );
    insert noPlaidVendor;

    // Create a new lead associated with this vendor
    Lead newLead = new Lead(
      FirstName = 'Test',
      LastName = 'No Plaid Lead',
      Company = 'Test Company',
      ID_Verification_Status__c = 'success',
      Diagnosis__c = 'Brain Cancer',
      Date_Diagnosed_Injury_Date__c = '2024-01-01',
      Coached_or_incentivized__c = 'No',
      Understand_firm_will_verify_claim_dx__c = 'Yes',
      Where_diagnosed_name__c = 'Hospital',
      Where_diagnosed_address__c = '123 Street',
      State_of_Diagnosis__c = 'CA',
      Received_Treatment__c = 'Yes',
      When_1st_exposed_used__c = '2000',
      When_last_exposed_used__c = '2010',
      When_did_you_know_causes_cancer__c = '2015',
      How_did_you_know_causes_cancer__c = 'News',
      Vendor__c = noPlaidVendor.Id
    );
    insert newLead;

    // Call the method under test
    Test.startTest();
    Boolean result = PlaidVerificationIncompleteReminder.triggerPlaidReminder(newLead.Id);
    Test.stopTest();

    // Assert that the reminder should not be shown
    System.assertEquals(
      false,
      result,
      'Reminder should not be shown when vendor does not require Plaid verification.'
    );
  }
}