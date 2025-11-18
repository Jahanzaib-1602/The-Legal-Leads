@isTest
private class DocumentVersionLinkUpdaterTest {
    @testSetup
    static void setupTestData() {
        Lead prospectRecord = new Lead();
        prospectRecord.lastName = 'Prospect';
        prospectRecord.First_Name__c = 'Duplicate';
        prospectRecord.Last_Name__c = 'Prospect';
        prospectRecord.Company = 'Test Company';
        prospectRecord.Status = 'New';
        prospectRecord.Email = 'testclass@gmail.com';
        prospectRecord.Phone = '7778884523';
        prospectRecord.Campaign_Type__c = 'Paraquat';
        prospectRecord.Plaid_ID__c = '12345';
        insert prospectRecord;
        
        Attachment testAttachment = new Attachment(
            Name = 'idv_test.pdf',
            Body = Blob.valueOf('Test PDF Content'),
            ParentId = prospectRecord.Id
        );
        insert testAttachment;

        Client__c testClient = new Client__c(
            First_Name__c = 'Duplicate',
            Last_Name__c = 'Prospect',
            Plaid_ID__c = '12345',
            Campaign_Type__c = 'Paraquat'
        );
        insert testClient;

        ContentVersion contentVersion = new ContentVersion(
            Title = 'idv_test_document',
            PathOnClient = 'test_document.pdf',
            VersionData = Blob.valueOf('Test content'),
            IsMajorVersion = true
        );
        insert contentVersion;
        ContentVersion cv = [SELECT Id, ContentDocumentId FROM ContentVersion WHERE Id = :contentVersion.Id];
        ContentDocument contentDoc = [SELECT Id FROM ContentDocument WHERE Id = :cv.ContentDocumentId LIMIT 1];
        
        
        
        // Create a ContentDocumentLink to associate the document with the Account
        ContentDocumentLink docLink = new ContentDocumentLink(
            LinkedEntityId = testClient.Id,
            ContentDocumentId = contentDoc.Id,
            ShareType = 'I' // Inferred permission
        );
        insert docLink;
    }

    @isTest
    static void testExecute_Success() {
        List<Client__c> clients = [SELECT Id FROM Client__c];
        
        Test.startTest();
        System.enqueueJob(new DocumentVersionLinkUpdater(clients, 2));
        Test.stopTest();

    }

    @isTest
    static void testExecute_WithRetries() {
        Test.startTest();
        List<Client__c> clients = [SELECT Id FROM Client__c];
        System.enqueueJob(new DocumentVersionLinkUpdater(clients, 2));
        Test.stopTest();

    }
}