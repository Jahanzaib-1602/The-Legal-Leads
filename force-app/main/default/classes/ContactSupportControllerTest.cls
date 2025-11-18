@isTest
public class ContactSupportControllerTest {
    
    @testSetup
    static void setupTestData() {
        
         Account firm = new Account();
        firm.Name = 'test_account';
        insert firm;

        Order order = new Order();
        order.AccountId = firm.Id;
        order.Name = 'test_order';
        order.Account_Name__c = 'test_account';
        order.Law_firm_group__c = 'test_law_firm';
        order.Status = 'Draft';
        order.EffectiveDate = Date.today();
        insert order;
        
        // Create a test Client__c record
        Client__c testClient = new Client__c(Name = 'Test Client', Vendor_Lead_Order__c = order.Id, Vendor__c = firm.Id); // Replace with valid Vendor Id
        insert testClient;

        // Create a test ContentDocument and ContentVersion
        ContentVersion cv = new ContentVersion(
            Title = 'Test File',
            PathOnClient = 'TestFile.pdf',
            VersionData = Blob.valueOf('Test content')
        );
        insert cv;
        
    }
    
    @isTest
    static void testCreateSupportCaseWithoutAttachments() {
        // Fetch the Client__c record created in @testSetup
        Client__c testClient = [SELECT Id FROM Client__c LIMIT 1];
        
        // Call the createSupportCase method
        String result = ContactSupportController.createSupportCase(
            testClient.Id,
            'SUPPORT REQUEST',
            'Test support reason',
            null,
            null
        );
        
        // Assertions
        System.assertEquals('Support Case created successfully', result);

        // Query the case to assert correct creation
        Case createdCase = [SELECT Id, Reason__c, Description, Lead_Name__c, Status FROM Case WHERE Lead_Name__c = :testClient.Id LIMIT 1];
        System.assertEquals('SUPPORT REQUEST', createdCase.Reason__c);
        System.assertEquals('Test support reason', createdCase.Description);
        System.assertEquals(testClient.Id, createdCase.Lead_Name__c);
        System.assertEquals('New', createdCase.Status);
    }

    @isTest
    static void testCreateSupportCaseWithAttachments() {
        // Fetch the Client__c record created in @testSetup
        Client__c testClient = [SELECT Id FROM Client__c LIMIT 1];

        // Fetch ContentDocumentId
        ContentVersion contentVersion = [SELECT Id, ContentDocumentId FROM ContentVersion LIMIT 1];
        List<String> fileNames = new List<String>{'Test File'};
        List<Id> documentIds = new List<Id>{contentVersion.ContentDocumentId};

        // Call the createSupportCase method
        String result = ContactSupportController.createSupportCase(
            testClient.Id,
            'SUPPORT REQUEST',
            'Test support reason with attachment',
            fileNames,
            documentIds
        );

        // Assertions
        System.assertEquals('Support Case created successfully', result);

        // Query the case to assert correct creation
        Case createdCase = [SELECT Id FROM Case WHERE Lead_Name__c = :testClient.Id LIMIT 1];
        System.assertNotEquals(null, createdCase);

        // Query the ContentDocumentLink to check file association
        List<ContentDocumentLink> links = [SELECT ContentDocumentId FROM ContentDocumentLink WHERE LinkedEntityId = :createdCase.Id];
        System.assertEquals(1, links.size());
        System.assertEquals(contentVersion.ContentDocumentId, links[0].ContentDocumentId);
    }
}