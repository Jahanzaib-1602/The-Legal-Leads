@isTest
private class ReplacementRequestControllerTest {
    /*@isTest
    static void testCreateReplacementRequestCase() {
        // Create a test Client__c record
        Client__c testClient = new Client__c(Name = 'Test Client', Last_Name__c = 'Test');
        insert testClient;
        
        Account testAccount = new Account(Name = 'Test Account');
        insert testAccount;

        // Create a test Contact record
        Contact testContact = new Contact(LastName = 'test',Email = 'standarduser@testorg.com', AccountId = testAccount.Id);
        insert testContact;

        // Set up a test user
        Profile p = [SELECT Id FROM Profile WHERE Name='Standard User']; 
        User u = new User(Alias = 'standt', Email='standarduser@testorg.com', 
            EmailEncodingKey='UTF-8', LastName='Testing', LanguageLocaleKey='en_US', 
            LocaleSidKey='en_US', ProfileId = p.Id, 
            TimeZoneSidKey='America/Los_Angeles', UserName='t_e_s_r@t.t');

        // Set the test context
        Test.startTest();
        Test.setCurrentPageReference(new PageReference('/apex/YourVisualforcePage')); // Replace 'YourVisualforcePage' with the actual page name

        System.runAs(u) {
            // Call the method being tested
            //ReplacementRequestController.createReplacementRequestCase(testClient.Id, 'Test Replacement Reason');

            // Query the created Case record
            Case createdCase = [SELECT Id, ContactId, AccountId, Reason__c, Description, SuppliedName, Status FROM Case LIMIT 1];

        }
        Test.stopTest();
    }*/
    
    //@isTest
    /*static void testCreateReplacementRequestCase() {
        // Create a test Client__c record
        Client__c testClient = new Client__c(Name = 'Test Client', Last_Name__c = 'Test');
        insert testClient;

        // Create a test Account record
        Account testAccount = new Account(Name = 'Test Account');
        insert testAccount;

        // Create a test Contact record
        Contact testContact = new Contact(LastName = 'test', Email = 'standarduser@testorg.com', AccountId = testAccount.Id);
        insert testContact;

        // Set up a test user
        Profile p = [SELECT Id FROM Profile WHERE Name='Standard User']; 
        User u = new User(Alias = 'standt', Email='standarduser@testorg.com', 
            EmailEncodingKey='UTF-8', LastName='Testing', LanguageLocaleKey='en_US', 
            LocaleSidKey='en_US', ProfileId = p.Id, 
            TimeZoneSidKey='America/Los_Angeles', UserName='t_e_s_r@t.t');
        insert u;

        // Set the test context
        Test.startTest();

        // Call the method being tested
        ReplacementRequestController.createReplacementRequestCase(testClient.Id, 'Test Replacement Reason', new List<String>(), new List<String>());

        Test.stopTest();
    }*/
    
    @isTest
    static void testCreateReplacementRequestCaseWithFiles() {
        // Create a test Client__c record
        Client__c testClient = new Client__c(Name = 'Test Client', Last_Name__c = 'Test');
        insert testClient;

        // Set up a test user
        Profile p = [SELECT Id FROM Profile WHERE Name='Standard User']; 
        User u = new User(Alias = 'standt', Email='standarduser@testorg.com', 
            EmailEncodingKey='UTF-8', LastName='Testing', LanguageLocaleKey='en_US', 
            LocaleSidKey='en_US', ProfileId = p.Id, 
            TimeZoneSidKey='America/Los_Angeles', UserName='t_e_s_r@t.t');
        insert u;

        // Set the test context
        Test.startTest();

        // Simulate the scenario where files are uploaded and ContentDocumentLink records are created
        List<String> documentIds = new List<String>();
        
        for (Integer i = 0; i < 2; i++) {
            ContentVersion testContentVersion = new ContentVersion(
                VersionData = Blob.valueOf('Test Content Data ' + i),
                Title = 'Test File ' + i,
                PathOnClient = '/TestFile' + i
            );
            insert testContentVersion;
			documentIds.add([SELECT Id, ContentDocumentId FROM ContentVersion WHERE Id = :testContentVersion.Id].ContentDocumentId);
        }

        // Call the method being tested with file-related parameters
        ReplacementRequestController.createReplacementRequestCase(
            testClient.Id,
            'RECONNECT REQUESTS',
            'Test Replacement Reason', 
            new List<String>{ 'Test File 0', 'Test File 1' },
            new List<String>{ documentIds[0], documentIds[1] }
        );

        Test.stopTest();
    }
}