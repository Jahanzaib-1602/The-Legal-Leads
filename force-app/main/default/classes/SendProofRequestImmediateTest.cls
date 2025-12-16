@IsTest
private class SendProofRequestImmediateTest {

    @TestSetup
    static void setupData() {
        User u = [SELECT Id FROM User WHERE IsActive = true LIMIT 1];

        Folder publicFolder = [SELECT  Id,DeveloperName  FROM Folder WHERE  Type = 'Email' and AccessType = 'Public'  
                               LIMIT 1];

        System.runAs(u) {
          	
            	EmailTemplate et = new EmailTemplate(
                Name = 'Test Medical Proof Request',
                DeveloperName = 'Request_for_Medical_Proof',
                TemplateType = 'Text',
                FolderId = publicFolder.Id,
                Body = 'Hello {!Lead.FirstName}, please provide your documents.',
                Subject = 'Request for Medical Proof'
            );
            insert et;
        }

        // Create test Lead
        Lead testLead = new Lead(
            FirstName = 'TestLead',
            LastName = 'User',
            Company = 'Test Corp',
            Status = 'Request Sent',
            Email = 'testlead@example.com'
        );
        insert testLead;
    }

    @IsTest
    static void testSendProofRequest_Success() {
        Lead testLead = [SELECT Id, Email FROM Lead WHERE FirstName = 'TestLead' LIMIT 1];
        EmailTemplate et = [SELECT DeveloperName FROM EmailTemplate WHERE Name = 'Test Medical Proof Request' LIMIT 1];

        // Prepare RequestInput
        MedicalProofRequestService.RequestInput input = new MedicalProofRequestService.RequestInput();
        input.leadId = testLead.Id;
        input.templateDeveloperName = et.DeveloperName;

        List<MedicalProofRequestService.RequestInput> inputs = new List<MedicalProofRequestService.RequestInput>{ input };

        Test.startTest();
        SendProofRequestImmediate.sendProofRequest1(inputs);
        Test.stopTest();

        // Verify Task creation (if service creates a Task)
        List<Task> tasks = [SELECT Id, WhoId, Subject FROM Task WHERE WhoId = :testLead.Id];
        System.assert(!tasks.isEmpty(), 'A Task should have been created for the Lead.');
    }

    @IsTest
    static void testSendProofRequest_Error_NoEmail() {
        Lead testLead = [SELECT Id, Email FROM Lead WHERE FirstName = 'TestLead' LIMIT 1];
        testLead.Email = null;
        update testLead;

        EmailTemplate et = [SELECT DeveloperName FROM EmailTemplate WHERE Name = 'Test Medical Proof Request' LIMIT 1];

        MedicalProofRequestService.RequestInput input = new MedicalProofRequestService.RequestInput();
        input.leadId = testLead.Id;
        input.templateDeveloperName = et.DeveloperName;

        List<MedicalProofRequestService.RequestInput> inputs = new List<MedicalProofRequestService.RequestInput>{ input };

        Test.startTest();
        Boolean exceptionThrown = false;
        try {
            SendProofRequestImmediate.sendProofRequest1(inputs);
        } catch (Exception e) {
            exceptionThrown = true;
        }
        Test.stopTest();

        System.assert(exceptionThrown, 'Exception should be thrown if Lead has no email.');
    }

    @IsTest
    static void testSendProofRequest_Error_TemplateNotFound() {
        Lead testLead = [SELECT Id, Email FROM Lead WHERE FirstName = 'TestLead' LIMIT 1];

        MedicalProofRequestService.RequestInput input = new MedicalProofRequestService.RequestInput();
        input.leadId = testLead.Id;
        input.templateDeveloperName = 'NON_EXISTENT_TEMPLATE';

        List<MedicalProofRequestService.RequestInput> inputs = new List<MedicalProofRequestService.RequestInput>{ input };

        Test.startTest();
        Boolean exceptionThrown = false;
        try {
            SendProofRequestImmediate.sendProofRequest1(inputs);
        } catch (Exception e) {
            exceptionThrown = true;
        }
        Test.stopTest();

        System.assert(exceptionThrown, 'Exception should be thrown if template does not exist.');
    }
}