/**
 * @File Name: PlaidVerificationIncompleteReminder.cls
 * @Description: This class will be used to check and send pop up reminder for agents to complete Plaid Verification.
 * @author: Alejandro Bernal
 * @modified By:
 * @modification:
 * @Last Modified On: March 21, 2025
 * @Modification Log:
 *==============================================================================
 * Ver |   Date   |      Author      |  Version
 *==============================================================================
 * 1.0 | 03/21/25 | Alejandro Bernal |  Initial Version
 **/
public with sharing class PlaidVerificationIncompleteReminder {
  @AuraEnabled
  public static Boolean triggerPlaidReminder(Id leadId) {
    Boolean showReminder = false;
    Boolean vendorRequiresPlaidVerification = false;

    // get all info we need to trigger this reminder
    Lead leadData = [
      SELECT
        ID_Verification_Status__c,
        Diagnosis__c,
        Date_Diagnosed_Injury_Date__c,
        Coached_or_incentivized__c,
        Understand_firm_will_verify_claim_dx__c,
        Where_diagnosed_name__c,
        Where_diagnosed_address__c,
        State_of_Diagnosis__c,
        Received_Treatment__c,
        When_1st_exposed_used__c,
        When_last_exposed_used__c,
        When_did_you_know_causes_cancer__c,
        How_did_you_know_causes_cancer__c,
        Vendor__c
      FROM Lead
      WHERE Id = :leadId
      LIMIT 1
    ];

    String verificationStatus = leadData.ID_Verification_Status__c;

    // base case: do not show reminder if verification is already successful
    if (verificationStatus == 'success') {
      return showReminder; // by default its false
    }

    // Check if the Lead has a related Vendor
    if (leadData.Vendor__c != null) {
      Account vendorData = [
        SELECT Requires_Plaid_Verification__c
        FROM Account
        WHERE Id = :leadData.Vendor__c
        LIMIT 1
      ];

      // Set vendor requires plaid verification
      if (vendorData.Requires_Plaid_Verification__c == true) {
        vendorRequiresPlaidVerification = true;
      }
    }

    // Do checks here to ultimately determine if we should show the reminder
    if (verificationStatus != 'success' && allFieldsPopulated(leadData) && vendorRequiresPlaidVerification) {
      showReminder = true;
    }

    System.debug('All field populated: ' + allFieldsPopulated(leadData));
    System.debug('Vendor' + leadData.Vendor__c);
    System.debug('Vendor Requires Plaid Verification: ' + vendorRequiresPlaidVerification);
    System.debug('Lead Verification Status: ' + verificationStatus);
    System.debug('Do we Show Reminder? ' + showReminder);

    // Default to false
    return showReminder;
  }

  // Helper method to check if a field is null
  private static Boolean allFieldsPopulated(Lead leadData) {
    return !(
    String.isBlank(leadData.Diagnosis__c) ||
    String.isBlank(leadData.Date_Diagnosed_Injury_Date__c) ||
    String.isBlank(leadData.Coached_or_incentivized__c) ||
    String.isBlank(leadData.Understand_firm_will_verify_claim_dx__c) ||
    String.isBlank(leadData.Where_diagnosed_name__c) ||
    String.isBlank(leadData.Where_diagnosed_address__c) ||
    String.isBlank(leadData.State_of_Diagnosis__c) ||
    String.isBlank(leadData.Received_Treatment__c) ||
    String.isBlank(leadData.When_1st_exposed_used__c) ||
    String.isBlank(leadData.When_last_exposed_used__c) ||
    String.isBlank(leadData.When_did_you_know_causes_cancer__c) ||
    String.isBlank(leadData.How_did_you_know_causes_cancer__c));
  }
}