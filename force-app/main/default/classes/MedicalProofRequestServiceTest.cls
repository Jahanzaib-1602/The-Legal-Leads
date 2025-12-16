@isTest
private class MedicalProofRequestServiceTest {

    @TestSetup
    static void makeData() {
        User u = [SELECT Id FROM User WHERE IsActive = true LIMIT 1];
        Folder publicFolder;
        System.runAs(u) {
            List<Folder> folders = [
                SELECT Id 
                FROM Folder 
                WHERE DeveloperName = 'unfiled$public' AND Type = 'Email' 
                LIMIT 1
            ];

            if (folders.isEmpty()) {
                System.debug('No unfiled$public folder exists. EmailTemplate will not be created.');
            } else {
                publicFolder = folders[0];

                EmailTemplate et = new EmailTemplate(
                    Name = 'Test Medical Proof Request',
                    DeveloperName = 'Request_for_Medical_Proof_Documentation',
                    TemplateType = 'Text',
                    FolderId = publicFolder.Id,
                    Body = 'Hello {!Lead.FirstName}, please provide your documents.',
                    Subject = 'Request for Medical Proof'
                );
                insert et;
            }
        }

        Lead testLead = new Lead(
            LastName = 'Test',
            FirstName = 'Lead',
            Company = 'Test Corp',
            Status = 'Open - Not Contacted'
        );
        insert testLead;
    }

    @isTest
    static void sendProofRequest_Success_EmailSent() {
        Lead testLead = [SELECT Id, Email FROM Lead WHERE FirstName = 'Lead' LIMIT 1];
        testLead.Email = 'testlead@example.com';
        update testLead;

        Test.startTest();
        MedicalProofRequestService.sendProofRequest(testLead.Id);
        Test.stopTest();
        Task activity = [
            SELECT Id, WhoId, Subject 
            FROM Task 
            WHERE WhoId = :testLead.Id 
            LIMIT 1
        ];
        System.assertNotEquals(null, activity, 'An activity task should have been created.');
    }

    @isTest
    static void sendProofRequest_Error_LeadHasNoEmail() {
        Lead testLead = [SELECT Id, Email FROM Lead WHERE FirstName = 'Lead' LIMIT 1];
        testLead.Email = null;
        update testLead;

        Exception caughtException = null;

        Test.startTest();
        try {
            MedicalProofRequestService.sendProofRequest(testLead.Id);
        } catch (AuraHandledException e) {
            caughtException = e;
        }
        Test.stopTest();

        System.assertNotEquals(null, caughtException, 'An AuraHandledException should have been thrown.');
    }

    @isTest
    static void sendProofRequest_Error_TemplateNotFound() {
        User u = [SELECT Id FROM User WHERE IsActive = true LIMIT 1];
        System.runAs(u) {
            EmailTemplate et = [SELECT Id, DeveloperName FROM EmailTemplate WHERE DeveloperName = 'Request_for_Medical_Proof_Documentation' LIMIT 1];
            et.DeveloperName = 'DIFFERENT_NAME';
            update et;
        }

        Lead testLead = [SELECT Id, Email FROM Lead WHERE FirstName = 'Lead' LIMIT 1];
        testLead.Email = 'testlead@example.com';
        update testLead;

        Exception caughtException = null;

        Test.startTest();
        try {
            MedicalProofRequestService.sendProofRequest(testLead.Id);
        } catch (QueryException e) {
            caughtException = e;
        }
        Test.stopTest();

        System.assertNotEquals(null, caughtException, 'A QueryException should have been thrown.');
    }
}