@IsTest
private class RecordGuidAssignerTest {

    @IsTest
    static void testAssignGuid_SuccessOnLead() {
        Lead testLead = new Lead(
            LastName = 'Test Prospect for GUID',
            Company = 'Test Company Inc.'
        );
        insert testLead;

        List<RecordGuidAssigner.Request> requests = new List<RecordGuidAssigner.Request>();
        RecordGuidAssigner.Request req = new RecordGuidAssigner.Request();
        req.recordId = testLead.Id;
        req.fieldName = 'External_Client_GUID__c';
        requests.add(req);

        Test.startTest();
            RecordGuidAssigner.assignGuid(requests);
        Test.stopTest();

        Lead updatedLead = [SELECT External_Client_GUID__c FROM Lead WHERE Id = :testLead.Id];

        System.assertNotEquals(null, updatedLead.External_Client_GUID__c, 'The GUID field should be populated.');
        System.assertEquals(36, updatedLead.External_Client_GUID__c.length(), 'The generated GUID should be 36 characters long.');
    }
    
    @IsTest
    static void testAssignGuid_BulkSuccessOnLeads() {
        List<Lead> testLeads = new List<Lead>{
            new Lead(LastName = 'Bulk Lead 1', Company = 'Test Company 1'),
            new Lead(LastName = 'Bulk Lead 2', Company = 'Test Company 2')
        };
        insert testLeads;

        List<RecordGuidAssigner.Request> requests = new List<RecordGuidAssigner.Request>();
        for (Lead lead : testLeads) {
            RecordGuidAssigner.Request req = new RecordGuidAssigner.Request();
            req.recordId = lead.Id;
            req.fieldName = 'External_Client_GUID__c';
            requests.add(req);
        }
        
        Test.startTest();
            RecordGuidAssigner.assignGuid(requests);
        Test.stopTest();

        List<Lead> updatedLeads = [SELECT External_Client_GUID__c FROM Lead WHERE Id IN :testLeads];

        System.assertEquals(2, updatedLeads.size());
        System.assertNotEquals(null, updatedLeads[0].External_Client_GUID__c, 'Lead 1 GUID should be populated.');
        System.assertNotEquals(null, updatedLeads[1].External_Client_GUID__c, 'Lead 2 GUID should be populated.');
        System.assertNotEquals(updatedLeads[0].External_Client_GUID__c, updatedLeads[1].External_Client_GUID__c, 'GUIDs for different records should be unique.');
    }

    @IsTest
    static void testAssignGuid_InvalidFieldName_ThrowsException() {
        Lead testLead = new Lead(
            LastName = 'Invalid Field Test',
            Company = 'Test Company Error'
        );
        insert testLead;

        List<RecordGuidAssigner.Request> requests = new List<RecordGuidAssigner.Request>();
        RecordGuidAssigner.Request req = new RecordGuidAssigner.Request();
        req.recordId = testLead.Id;
        req.fieldName = 'This_Field_Does_Not_Exist__c';
        requests.add(req);

        Boolean exceptionThrown = false;
        Test.startTest();
        try {
            RecordGuidAssigner.assignGuid(requests);
        } catch (SObjectException e) {
            exceptionThrown = true;
            System.assert(e.getMessage().contains('Invalid field'), 'The error message should indicate an invalid field was provided.');
        }
        Test.stopTest();

        System.assertEquals(true, exceptionThrown, 'An SObjectException should have been thrown for the invalid field name.');
    }
}