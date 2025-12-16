@isTest
private class MedicalProofInboundHandlerTest {

    @TestSetup
    static void setupData() {
        Lead l = new Lead(
            FirstName = 'Test',
            LastName = 'Lead',
            Company = 'Test Company',
            Status = 'Open - Not Contacted',
            Email = 'testlead@example.com'
        );
        insert l;
    }

    @isTest
    static void testInboundEmailWithBinaryAttachment() {
        Lead l = [SELECT Id, FirstName, LastName, Email FROM Lead WHERE Email='testlead@example.com' LIMIT 1];

        Messaging.InboundEmail email = new Messaging.InboundEmail();
        email.fromAddress = l.Email;
        email.subject = 'Medical Proof';
        
        Messaging.InboundEmail.BinaryAttachment ba = new Messaging.InboundEmail.BinaryAttachment();
        ba.fileName = 'proof.pdf';
        ba.body = Blob.valueOf('PDF content here');
        email.binaryAttachments = new Messaging.InboundEmail.BinaryAttachment[] { ba };

        MedicalProofInboundHandler handler = new MedicalProofInboundHandler();
        Test.startTest();
        Messaging.InboundEmailResult result = handler.handleInboundEmail(email, null);
        Test.stopTest();

        System.assert(result.success, 'Email should be processed successfully.');

        List<ContentVersion> cvs = [
            SELECT Id, Title, VersionData 
            FROM ContentVersion 
            WHERE Title LIKE 'Medical Record Proof%'
        ];
        System.assertEquals(1, cvs.size(), 'One ContentVersion should be created.');
        System.assert(cvs[0].Title.contains(l.FirstName), 'Title should include Lead name.');

        List<ContentDocumentLink> cdls = [
            SELECT Id, LinkedEntityId 
            FROM ContentDocumentLink 
            WHERE LinkedEntityId = :l.Id
        ];
        System.assertEquals(1, cdls.size(), 'One ContentDocumentLink should link to the Lead.');
    }

    @isTest
    static void testInboundEmailWithTextAttachment() {
        Lead l = [SELECT Id, FirstName, LastName, Email FROM Lead WHERE Email='testlead@example.com' LIMIT 1];

        Messaging.InboundEmail email = new Messaging.InboundEmail();
        email.fromAddress = l.Email;
        email.subject = 'Medical Proof';
        
        Messaging.InboundEmail.TextAttachment ta = new Messaging.InboundEmail.TextAttachment();
        ta.fileName = 'notes.txt';
        ta.body = 'Some medical notes';
        email.textAttachments = new Messaging.InboundEmail.TextAttachment[] { ta };

        MedicalProofInboundHandler handler = new MedicalProofInboundHandler();
        Test.startTest();
        Messaging.InboundEmailResult result = handler.handleInboundEmail(email, null);
        Test.stopTest();

        System.assert(result.success, 'Email should be processed successfully.');

        List<ContentVersion> cvs = [SELECT Id, Title FROM ContentVersion WHERE Title LIKE 'Medical Record Proof%'];
        System.assert(cvs.size() >= 1, 'At least one ContentVersion should exist.');
    }

    @isTest
    static void testInboundEmailNoAttachments() {
        Lead l = [SELECT Id, Email FROM Lead WHERE Email='testlead@example.com' LIMIT 1];

        Messaging.InboundEmail email = new Messaging.InboundEmail();
        email.fromAddress = l.Email;
        email.subject = 'No Attachments';

        MedicalProofInboundHandler handler = new MedicalProofInboundHandler();
        Test.startTest();
        Messaging.InboundEmailResult result = handler.handleInboundEmail(email, null);
        Test.stopTest();

        System.assert(result.success, 'Email with no attachments should still return success.');

        List<Api_Log__c> logs = [
            SELECT Id, Response_Code__c, Response_Body__c
            FROM Api_Log__c
            WHERE Response_Code__c = 'No Attachments'
        ];
        System.assert(logs.size() >= 1, 'Log for no attachments should exist.');
    }

    @isTest
    static void testInboundEmailNoMatchingLead() {
        Messaging.InboundEmail email = new Messaging.InboundEmail();
        email.fromAddress = 'nonexistent@example.com';
        email.subject = 'No Lead';

        MedicalProofInboundHandler handler = new MedicalProofInboundHandler();
        Test.startTest();
        Messaging.InboundEmailResult result = handler.handleInboundEmail(email, null);
        Test.stopTest();

        System.assert(!result.success, 'Email from unknown sender should not be marked success.');

        List<Api_Log__c> logs = [
            SELECT Id, Response_Code__c 
            FROM Api_Log__c 
            WHERE Response_Code__c = 'No Lead'
        ];
        System.assert(logs.size() >= 1, 'Log for no lead should exist.');
    }
}