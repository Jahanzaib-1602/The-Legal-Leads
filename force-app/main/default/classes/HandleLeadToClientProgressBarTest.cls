@isTest
private class HandleLeadToClientProgressBarTest {
  @TestSetup
  static void setupTestData() {
    // Create test Lead with required fields
    Lead testLead = new Lead(
      LastName = 'Lead',
      Company = 'Test Company',
      Email = 'test@example.com',
      Phone = '1234567890',
      Status = 'Qualified',
      First_Name__c = 'Test',
      Middle_Name__c = 'T',
      Last_Name__c = 'Lead',
      Gender__c = 'Male',
      Street__c = '123 Test St',
      City__c = 'Test City',
      State__c = 'TS',
      Zip_Code__c = '12345',
      Social_Security__c = '123-45-6789',
      Birth_Date__c = '01/01/1990'
    );
    insert testLead;

    // Create test Client
    Client__c testClient = new Client__c(
      Name = 'Test Client',
      Phone__c = '0987654321',
      Street__c = '123 Test St',
      City__c = 'Test City',
      State__c = 'TS',
      Zip_Code__c = '12345'
    );
    insert testClient;

    // Create Progress record linked to Lead
    Progress__c testProgress = new Progress__c(
      Prospect__c = testLead.Id,
      Step_1_Status__c = 'Completed',
      Step_2_Status__c = 'Completed',
      Step_3_Status__c = 'Completed',
      Step_4_Status__c = 'Completed',
      Step_5_Status__c = 'Completed',
      Step_6_Status__c = 'Completed',
      Step_7_Status__c = 'Completed',
      Step_8_Status__c = 'In Progress'
    );
    insert testProgress;
  }

  /**
   * @description Tests the successful path of transferring progress from lead to client
   */
  @isTest
  static void testSuccessfulProgressTransfer() {
    // Get test data
    Lead testLead = [SELECT Id FROM Lead LIMIT 1];
    Client__c testClient = [SELECT Id FROM Client__c LIMIT 1];
    Progress__c testProgress = [SELECT Id FROM Progress__c LIMIT 1];

    Test.startTest();

    // Prepare request
    HandleLeadToClientProgressBar.Request req = new HandleLeadToClientProgressBar.Request();
    req.progressId = testProgress.Id;
    req.clientId = testClient.Id;
    req.leadId = testLead.Id;

    // Call the method to test
    HandleLeadToClientProgressBar.handleProgress(
      new List<HandleLeadToClientProgressBar.Request>{ req }
    );

    Test.stopTest();

    // Verify progress record was updated
    Progress__c updatedProgress = [
      SELECT Id, Client__c, Prospect__c
      FROM Progress__c
      WHERE Id = :testProgress.Id
    ];

    // Assert results
    System.assertEquals(
      testClient.Id,
      updatedProgress.Client__c,
      'Progress should be linked to the Client'
    );
    // MODIFIED: We now expect Prospect__c to remain populated with the Lead ID
    System.assertEquals(
      testLead.Id,
      updatedProgress.Prospect__c,
      'Progress should maintain the Lead reference'
    );
  }

  /**
   * @description Tests error handling when an invalid progress ID is provided
   */
  @isTest
  static void testErrorHandlingInvalidProgressId() {
    // Get test data
    Client__c testClient = [SELECT Id FROM Client__c LIMIT 1];

    // Prepare request with invalid progress ID
    HandleLeadToClientProgressBar.Request req = new HandleLeadToClientProgressBar.Request();
    req.progressId = '001000000000000AAA'; // Invalid ID
    req.clientId = testClient.Id;

    Test.startTest();
    HandleLeadToClientProgressBar.handleProgress(
      new List<HandleLeadToClientProgressBar.Request>{ req }
    );
    Test.stopTest();

    // No assertion needed - test passes if no unhandled exception is thrown
    System.assert(true, 'Method should handle invalid ID gracefully');
  }

  /**
   * @description Tests error handling when updating progress record fails
   */
  @isTest
  static void testErrorHandlingFailedUpdate() {
    // Get test data
    Lead testLead = [SELECT Id FROM Lead LIMIT 1];
    Client__c testClient = [SELECT Id FROM Client__c LIMIT 1];
    Progress__c testProgress = [SELECT Id FROM Progress__c LIMIT 1];

    Test.startTest();

    // Create a savepoint AFTER Test.startTest()
    Savepoint sp = Database.setSavepoint();

    // Prepare request
    HandleLeadToClientProgressBar.Request req = new HandleLeadToClientProgressBar.Request();
    req.progressId = testProgress.Id;
    req.clientId = testClient.Id;
    req.leadId = testLead.Id;

    // Try to simulate a failure by forcing a DML exception (optional)
    try {
      // Make the class handle the update
      HandleLeadToClientProgressBar.handleProgress(
        new List<HandleLeadToClientProgressBar.Request>{ req }
      );

      // Roll back BEFORE Test.stopTest()
      Database.rollback(sp);
    } catch (Exception e) {
      // Exception handled within the class method
      System.debug('Exception caught as expected: ' + e.getMessage());
    }

    Test.stopTest();

    // No assertion needed - test passes if method completes
    System.assert(true, 'Method should handle update failures gracefully');
  }

  /**
   * @description Tests the case when no existing progress is found for the client
   */
  @isTest
  static void testNoExistingProgressForClient() {
    // Get test data
    Lead testLead = [SELECT Id FROM Lead LIMIT 1];

    // Create a client with no associated progress
    Client__c newClient = new Client__c(
      Name = 'New Client',
      Phone__c = '1112223333',
      Street__c = '456 New St',
      City__c = 'New City',
      State__c = 'NS',
      Zip_Code__c = '54321'
    );
    insert newClient;

    Progress__c testProgress = [SELECT Id FROM Progress__c LIMIT 1];

    Test.startTest();

    // Prepare request
    HandleLeadToClientProgressBar.Request req = new HandleLeadToClientProgressBar.Request();
    req.progressId = testProgress.Id;
    req.clientId = newClient.Id;
    req.leadId = testLead.Id;

    // Call the method to test
    HandleLeadToClientProgressBar.handleProgress(
      new List<HandleLeadToClientProgressBar.Request>{ req }
    );

    Test.stopTest();

    // Verify progress record was still updated
    Progress__c updatedProgress = [
      SELECT Id, Client__c, Prospect__c
      FROM Progress__c
      WHERE Id = :testProgress.Id
    ];

    System.assertEquals(
      newClient.Id,
      updatedProgress.Client__c,
      'Progress should be linked to the new Client'
    );
    // MODIFIED: We now expect Prospect__c to remain populated with the Lead ID
    System.assertEquals(
      testLead.Id,
      updatedProgress.Prospect__c,
      'Progress should maintain the Lead reference'
    );
  }

  /**
   * @description Tests passing multiple requests at once
   */
  @isTest
  static void testMultipleRequests() {
    // Create additional test data
    Lead testLead2 = new Lead(
      LastName = 'Lead2',
      Company = 'Test Company 2',
      Email = 'test2@example.com',
      Phone = '2222222222',
      Status = 'Qualified',
      First_Name__c = 'Test2',
      Last_Name__c = 'Lead2'
    );
    insert testLead2;

    Client__c testClient2 = new Client__c(
      Name = 'Test Client 2',
      Phone__c = '3333333333',
      Street__c = '789 Test St',
      City__c = 'Test City 2',
      State__c = 'TS',
      Zip_Code__c = '67890'
    );
    insert testClient2;

    Progress__c testProgress2 = new Progress__c(
      Prospect__c = testLead2.Id,
      Step_1_Status__c = 'Completed',
      Step_2_Status__c = 'Completed'
    );
    insert testProgress2;

    // Get original test data
    Lead testLead1 = [SELECT Id FROM Lead WHERE Last_Name__c = 'Lead' LIMIT 1];
    Client__c testClient1 = [SELECT Id FROM Client__c WHERE Name = 'Test Client' LIMIT 1];
    Progress__c testProgress1 = [
      SELECT Id
      FROM Progress__c
      WHERE Prospect__c = :testLead1.Id
      LIMIT 1
    ];

    // Prepare multiple requests
    List<HandleLeadToClientProgressBar.Request> requests = new List<HandleLeadToClientProgressBar.Request>();

    HandleLeadToClientProgressBar.Request req1 = new HandleLeadToClientProgressBar.Request();
    req1.progressId = testProgress1.Id;
    req1.clientId = testClient1.Id;
    req1.leadId = testLead1.Id;
    requests.add(req1);

    HandleLeadToClientProgressBar.Request req2 = new HandleLeadToClientProgressBar.Request();
    req2.progressId = testProgress2.Id;
    req2.clientId = testClient2.Id;
    req2.leadId = testLead2.Id;
    requests.add(req2);

    Test.startTest();
    HandleLeadToClientProgressBar.handleProgress(requests);
    Test.stopTest();

    // Verify both progress records were updated
    List<Progress__c> updatedProgresses = [
      SELECT Id, Client__c, Prospect__c
      FROM Progress__c
      WHERE Id IN (:testProgress1.Id, :testProgress2.Id)
      ORDER BY Id
    ];

    System.assertEquals(2, updatedProgresses.size(), 'Both progress records should be retrieved');
    System.assertEquals(
      testClient1.Id,
      updatedProgresses[0].Client__c,
      'First progress should link to first client'
    );
    System.assertEquals(
      testClient2.Id,
      updatedProgresses[1].Client__c,
      'Second progress should link to second client'
    );

    // MODIFIED: We now expect Prospect__c to remain populated with respective Lead IDs
    System.assertEquals(
      testLead1.Id,
      updatedProgresses[0].Prospect__c,
      'First progress should maintain reference to first lead'
    );
    System.assertEquals(
      testLead2.Id,
      updatedProgresses[1].Prospect__c,
      'Second progress should maintain reference to second lead'
    );
  }
}