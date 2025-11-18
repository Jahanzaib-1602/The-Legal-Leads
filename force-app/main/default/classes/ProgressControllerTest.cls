@isTest
private class ProgressControllerTest {
  static testMethod void testCreateProgressIfNeeded_and_getExistingProgress() {
    Lead lead = new Lead(LastName = 'Test Lead', Company = 'Test Co');
    insert lead;

    Test.startTest();
    Progress__c progress = ProgressController.createProgressIfNeeded(lead.Id);
    Test.stopTest();

    System.assertNotEquals(null, progress.Id);
    System.assertEquals(lead.Id, progress.Prospect__c);

    Progress__c fetched = ProgressController.getExistingProgress(lead.Id);
    System.assertEquals(progress.Id, fetched.Id);
  }

  static testMethod void testVerifyLeadContactInformation_createNew() {
    Lead lead = new Lead(LastName = 'Verify Lead', Company = 'Test Inc');
    insert lead;

    Test.startTest();
    Map<String, Object> result = ProgressController.verifyLeadContactInformation(lead.Id);
    Test.stopTest();

    System.assertEquals(true, result.get('success'));
    System.assertEquals('leadContactSection', result.get('scrollToSection'));
    System.assertEquals(
      'Please verify all Lead Contact Information fields.',
      result.get('message')
    );
    Progress__c progress = (Progress__c) result.get('progress');
    System.assertEquals('In Progress', progress.Step_1_Status__c);
  }

  static testMethod void testUpdateStepStatus_allSteps() {
    Lead lead = new Lead(LastName = 'Update Step', Company = 'Company X');
    insert lead;

    Progress__c progress = new Progress__c(Prospect__c = lead.Id);
    insert progress;

    Test.startTest();

    // Step 1
    Progress__c updated1 = ProgressController.updateStepStatus(
      progress.Id,
      1,
      'Completed',
      'Step 1 complete'
    );
    System.assertEquals('Completed', updated1.Step_1_Status__c);
    System.assertEquals('Step 1 complete', updated1.Step_1_Notes__c);

    // Step 2
    Progress__c updated2 = ProgressController.updateStepStatus(
      progress.Id,
      2,
      'Completed',
      'Step 2 complete'
    );
    System.assertEquals('Completed', updated2.Step_2_Status__c);
    System.assertEquals('Step 2 complete', updated2.Step_2_Notes__c);

    // Step 3
    Progress__c updated3 = ProgressController.updateStepStatus(
      progress.Id,
      3,
      'Completed',
      'Step 3 complete'
    );
    System.assertEquals('Completed', updated3.Step_3_Status__c);
    System.assertEquals('Step 3 complete', updated3.Step_3_Notes__c);

    // Step 4
    Progress__c updated4 = ProgressController.updateStepStatus(
      progress.Id,
      4,
      'Completed',
      'Step 4 complete'
    );
    System.assertEquals('Completed', updated4.Step_4_Status__c);
    System.assertEquals('Step 4 complete', updated4.Step_4_Notes__c);

    Test.stopTest();
  }

  @isTest
  static void testUpdateStepStatus_InvalidStep() {
    // 1. SETUP: Create a progress record.
    Progress__c progress = new Progress__c();
    insert progress;

    Test.startTest();
    // 2. ACTION: Try to update an invalid step number.
    try {
      ProgressController.updateStepStatus(
        progress.Id,
        9, // Invalid step number
        'Completed',
        'Invalid step'
      );
      // If we get here without an exception, fail the test
      System.assert(false, 'Should throw an exception for invalid step number');
    } catch (AuraHandledException e) {
      // 3. VERIFY: Check that the exception was thrown - we don't need to check the exact message
      // since the implementation might use different wording
      System.assert(true, 'Exception was thrown as expected for invalid step number');
    }
    Test.stopTest();
  }

  @isTest
  static void testSendFailureEmail() {
    Client__c client = new Client__c(
      Name = 'Test Client',
      Email__c = 'test@example.com',
      Phone__c = '1234567890',
      Plaid_ID__c = 'PLAID123'
    );
    insert client;

    Test.startTest();
    ProgressController.sendFailureEmail(client.Id, 'Sample failure reason');
    Test.stopTest();

    // Since this is email sending, you can verify indirectly through debug logs
    System.debug('Failure email test completed.');
  }

  @isTest
  static void testPersonSearch() {
    // Fake lead
    Lead lead = new Lead(LastName = 'Search Person', Company = 'ABC Corp');
    insert lead;

    Test.startTest();
    Map<String, Object> result = ProgressController.personSearch(lead.Id);
    Test.stopTest();

    // Verify results
    System.assertEquals(true, result.get('success'), 'Person search should succeed');

    // Verify progress record
    Progress__c progress = (Progress__c) result.get('progress');
    System.assertNotEquals(null, progress, 'Progress record should be returned');
    System.assertEquals(
      'In Progress',
      progress.Step_3_Status__c,
      'Step 3 status should be In Progress'
    );
    System.assertEquals(
      'Person Search initiated',
      progress.Step_3_Notes__c,
      'Step 3 notes should be set correctly'
    );

    // Verify progress in database
    Progress__c savedProgress = [
      SELECT Step_3_Status__c, Step_3_Notes__c
      FROM Progress__c
      WHERE Id = :progress.Id
    ];
    System.assertEquals(
      'In Progress',
      savedProgress.Step_3_Status__c,
      'Step 3 status should be saved as In Progress'
    );
    System.assertNotEquals(null, savedProgress.Step_3_Notes__c, 'Step 3 notes should not be null');
  }

  @isTest
  static void testKycVerification() {
    // Create test lead
    Lead lead = new Lead(LastName = 'KYC Test', Company = 'KYC Corp');
    insert lead;

    Test.startTest();
    Map<String, Object> result = ProgressController.kycVerification(lead.Id);
    Test.stopTest();

    // Verify results
    System.assertEquals(true, result.get('success'), 'KYC verification should succeed');

    // Verify progress record
    Progress__c progress = (Progress__c) result.get('progress');
    System.assertNotEquals(null, progress, 'Progress record should be returned');
    System.assertEquals(
      'In Progress',
      progress.Step_2_Status__c,
      'Step 2 status should be In Progress'
    );
    System.assert(
      progress.Step_2_Notes__c != null &&
      progress.Step_2_Notes__c.contains('KYC verification initiated'),
      'Step 2 notes should contain verification message'
    );

    // Verify progress in database
    Progress__c savedProgress = [
      SELECT Step_2_Status__c, Step_2_Notes__c
      FROM Progress__c
      WHERE Id = :progress.Id
    ];
    System.assertEquals(
      'In Progress',
      savedProgress.Step_2_Status__c,
      'Step 2 status should be saved as In Progress'
    );
    System.assert(
      savedProgress.Step_2_Notes__c.contains('KYC verification initiated'),
      'Step 2 notes should contain verification message'
    );
  }

  @isTest
  static void testIdFraudAndCriminalVerification() {
    // Create test lead
    Lead lead = new Lead(LastName = 'Fraud Test', Company = 'Fraud Corp');
    insert lead;

    Test.startTest();
    Map<String, Object> result = ProgressController.idFraudAndCriminalVerification(lead.Id);
    Test.stopTest();

    // Verify results
    System.assertEquals(true, result.get('success'), 'ID Fraud verification should succeed');

    // Verify progress record
    Progress__c progress = (Progress__c) result.get('progress');
    System.assertNotEquals(null, progress, 'Progress record should be returned');
    System.assertEquals(
      'In Progress',
      progress.Step_5_Status__c,
      'Step 5 status should be In Progress'
    );
    System.assertEquals(
      'ID Fraud and Criminal verification initiated',
      progress.Step_5_Notes__c,
      'Step 5 notes should be set correctly'
    );

    // Verify progress in database
    Progress__c savedProgress = [
      SELECT Step_5_Status__c, Step_5_Notes__c
      FROM Progress__c
      WHERE Id = :progress.Id
    ];
    System.assertEquals(
      'In Progress',
      savedProgress.Step_5_Status__c,
      'Step 5 status should be saved as In Progress'
    );
    System.assertEquals(
      'ID Fraud and Criminal verification initiated',
      savedProgress.Step_5_Notes__c,
      'Step 5 notes should be set correctly'
    );
  }

  @isTest
  static void testPersonSearch_WithExistingProgress() {
    // Create lead and progress record
    Lead lead = new Lead(LastName = 'Person Search Existing', Company = 'Test Company');
    insert lead;

    // Create progress record manually
    Progress__c existingProgress = new Progress__c(
      Prospect__c = lead.Id,
      Step_3_Status__c = 'Not Started',
      Step_3_Notes__c = 'Initial state'
    );
    insert existingProgress;

    Test.startTest();
    Map<String, Object> result = ProgressController.personSearch(lead.Id);
    Test.stopTest();

    // Verify the same progress record was updated, not a new one created
    System.assertEquals(
      true,
      result.get('success'),
      'Person search should succeed with existing progress'
    );
    Progress__c progress = (Progress__c) result.get('progress');
    System.assertEquals(existingProgress.Id, progress.Id, 'Should use existing progress record');

    // Verify database state
    Progress__c updatedProgress = [
      SELECT Id, Step_3_Status__c
      FROM Progress__c
      WHERE Id = :existingProgress.Id
    ];
    System.assertEquals(
      'In Progress',
      updatedProgress.Step_3_Status__c,
      'Existing progress record should be updated'
    );

    // Verify count of progress records hasn't changed
    Integer progressCount = [SELECT COUNT() FROM Progress__c WHERE Prospect__c = :lead.Id];
    System.assertEquals(1, progressCount, 'Should not create additional progress records');
  }

  @isTest
  static void testKycVerification_ExceptionHandling() {
    // Create a real Lead but then delete it to force a record-not-found exception
    Lead testLead = new Lead(LastName = 'Exception Test', Company = 'Test Co');
    insert testLead;
    Id leadId = testLead.Id; // Store the ID before deleting
    delete testLead; // Delete to force the exception

    Test.startTest();
    Map<String, Object> result = ProgressController.kycVerification(leadId);
    Test.stopTest();

    // Verify error handling
    System.assertEquals(false, result.get('success'), 'Should return failure for invalid ID');
    System.assertNotEquals(null, result.get('error'), 'Should contain error message');
  }

  @isTest
  static void testIdFraudAndCriminalVerification_ExceptionHandling() {
    // Create a real Lead but then delete it to force a record-not-found exception
    Lead testLead = new Lead(LastName = 'Exception Test', Company = 'Test Co');
    insert testLead;
    Id leadId = testLead.Id; // Store the ID before deleting
    delete testLead; // Delete to force the exception

    Test.startTest();
    Map<String, Object> result = ProgressController.idFraudAndCriminalVerification(leadId);
    Test.stopTest();

    // Verify error handling
    System.assertEquals(false, result.get('success'), 'Should return failure for invalid ID');
    System.assertNotEquals(null, result.get('error'), 'Should contain error message');
  }

  @isTest
  static void testPersonSearch_ExceptionHandling() {
    // Create a real Lead but then delete it to force a record-not-found exception
    Lead testLead = new Lead(LastName = 'Exception Test', Company = 'Test Co');
    insert testLead;
    Id leadId = testLead.Id; // Store the ID before deleting
    delete testLead; // Delete to force the exception

    Test.startTest();
    Map<String, Object> result = ProgressController.personSearch(leadId);
    Test.stopTest();

    // Verify error handling
    System.assertEquals(false, result.get('success'), 'Should return failure for invalid ID');
    System.assertNotEquals(null, result.get('error'), 'Should contain error message');
  }

  @isTest
  static void testGetExistingProgress_NotFound() {
    // 1. SETUP: Create a lead that does not have a progress record.
    Lead lead = new Lead(LastName = 'NoProgress Lead', Company = 'Test Co');
    insert lead;

    Test.startTest();
    // 2. ACTION: Attempt to fetch a progress record that doesn't exist.
    Progress__c progress = ProgressController.getExistingProgress(lead.Id);
    Test.stopTest();

    // 3. VERIFY: The result should be null.
    System.assertEquals(null, progress, 'Should return null when no progress record is found.');
  }

  @isTest
  static void testCheckForSignedHIPAADoc_Found() {
    // 1. SETUP: Create a lead and a signed document linked to it.
    Lead lead = new Lead(LastName = 'HIPAA Found', Company = 'Health Inc.');
    insert lead;

    // Create a test document
    ContentVersion cv = new ContentVersion(
      Title = 'Signed HIPAA Authorization Form',
      PathOnClient = 'hipaa.pdf',
      VersionData = Blob.valueOf('Test Document Body'),
      IsMajorVersion = true
    );
    insert cv;

    // Get the ContentDocument ID after the ContentVersion is inserted
    Id contentDocId = [SELECT ContentDocumentId FROM ContentVersion WHERE Id = :cv.Id]
    .ContentDocumentId;

    // Link the document to the lead record
    ContentDocumentLink cdl = new ContentDocumentLink(
      ContentDocumentId = contentDocId,
      LinkedEntityId = lead.Id,
      ShareType = 'V'
    );
    insert cdl;

    Test.startTest();
    // 2. ACTION: Check for the document using a partial title.
    Map<String, Object> result = ProgressController.checkForSignedHIPAADoc(
      lead.Id,
      'HIPAA Authorization'
    );
    Test.stopTest();

    // 3. VERIFY: The result should indicate the document was found.
    System.assertEquals(true, result.get('found'), 'Should have found the linked HIPAA document.');
    System.assertEquals(
      'Signed HIPAA Authorization Form',
      result.get('documentTitle'),
      'Should return the correct document title.'
    );
  }

  @isTest
  static void testCheckForSignedHIPAADoc_NotFound() {
    // 1. SETUP: Create a lead with no documents.
    Lead lead = new Lead(LastName = 'HIPAA Not Found', Company = 'Health Inc.');
    insert lead;

    Test.startTest();
    // 2. ACTION: Check for a document that doesn't exist.
    Map<String, Object> result = ProgressController.checkForSignedHIPAADoc(
      lead.Id,
      'HIPAA Authorization'
    );
    Test.stopTest();

    // 3. VERIFY: The result should indicate the document was not found.
    System.assertEquals(
      false,
      result.get('found'),
      'Should not find a document that is not linked.'
    );
  }

  @isTest
  static void testCreateProgressIfNeeded_ForClient() {
    // 1. SETUP: Create a Client__c record.
    Client__c client = new Client__c(Name = 'Test Client');
    insert client;

    Test.startTest();
    // 2. ACTION: Create a progress record for the Client.
    Progress__c progress = ProgressController.createProgressIfNeeded(client.Id);
    Test.stopTest();

    // 3. VERIFY: The progress record should be linked to the Client, not a Prospect.
    System.assertNotEquals(null, progress.Id, 'A progress record should have been created.');
    System.assertEquals(
      client.Id,
      progress.Client__c,
      'Progress record should be linked to the Client__c record.'
    );
    System.assertEquals(null, progress.Prospect__c, 'Prospect__c lookup should be null.');
  }

  @isTest
  static void testUpdateStepStatus_Step5() {
    // 1. SETUP: Create a progress record.
    Progress__c progress = new Progress__c();
    insert progress;

    Test.startTest();
    // 2. ACTION: Update the status for Step 5.
    Progress__c updatedProgress = ProgressController.updateStepStatus(
      progress.Id,
      5,
      'Completed',
      'Step 5 is done'
    );
    Test.stopTest();

    // 3. VERIFY: The fields for Step 5 should be updated correctly.
    System.assertEquals(
      'Completed',
      updatedProgress.Step_5_Status__c,
      'Step 5 status should be updated.'
    );
    System.assertEquals(
      'Step 5 is done',
      updatedProgress.Step_5_Notes__c,
      'Step 5 notes should be updated.'
    );
  }

  @isTest
  static void testSendFailureEmail_NoPlaidId() {
    // 1. SETUP: Create a client without a Plaid ID.
    Client__c client = new Client__c(
      Name = 'No Plaid Client',
      Email__c = 'test2@example.com',
      Phone__c = '9876543210'
    );
    insert client;

    Test.startTest();
    try {
      // 2. ACTION: Call the email sending method.
      ProgressController.sendFailureEmail(client.Id, 'Failure reason for no plaid id');

      // 3. VERIFY: The primary goal is to ensure no exception is thrown.
      // If the code reaches this line, it means the method executed successfully.
      System.assert(true, 'Method should complete without throwing an exception.');
    } catch (Exception e) {
      // If any exception occurs, fail the test and report the error.
      System.assert(
        false,
        'The sendFailureEmail method threw an unexpected exception: ' + e.getMessage()
      );
    }
    Test.stopTest();
  }

  @isTest
  static void testUpdateStepStatus_Steps6Through8() {
    // 1. SETUP: Create a progress record.
    Progress__c progress = new Progress__c();
    insert progress;

    Test.startTest();
    // 2. ACTION: Update the status for Steps 6, 7, and 8.
    Progress__c updated6 = ProgressController.updateStepStatus(
      progress.Id,
      6,
      'Completed',
      'Step 6 is done'
    );

    Progress__c updated7 = ProgressController.updateStepStatus(
      progress.Id,
      7,
      'In Progress',
      'Step 7 is in progress'
    );

    Progress__c updated8 = ProgressController.updateStepStatus(
      progress.Id,
      8,
      'Not Started',
      'Step 8 is not started'
    );
    Test.stopTest();

    // 3. VERIFY: The fields for all steps should be updated correctly.
    System.assertEquals('Completed', updated6.Step_6_Status__c, 'Step 6 status should be updated.');
    System.assertEquals(
      'Step 6 is done',
      updated6.Step_6_Notes__c,
      'Step 6 notes should be updated.'
    );

    System.assertEquals(
      'In Progress',
      updated7.Step_7_Status__c,
      'Step 7 status should be updated.'
    );
    System.assertEquals(
      'Step 7 is in progress',
      updated7.Step_7_Notes__c,
      'Step 7 notes should be updated.'
    );

    System.assertEquals(
      'Not Started',
      updated8.Step_8_Status__c,
      'Step 8 status should be updated.'
    );
    System.assertEquals(
      'Step 8 is not started',
      updated8.Step_8_Notes__c,
      'Step 8 notes should be updated.'
    );
  }
}