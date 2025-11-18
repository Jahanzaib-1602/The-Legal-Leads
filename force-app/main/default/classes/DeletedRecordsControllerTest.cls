/**
* @File Name : DeletedRecordsControllerTest.cls
* @Description : Test class for deleted records controller
* @Author : Shrey Patel
* @Last Modified By : Shrey Patel
* @Last Modified On : September 10, 2024
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | September 10, 2024 |   | Initial Version
**/

@isTest
public class DeletedRecordsControllerTest {

    @isTest
    static void testGetObjectFields() {
        // Setup: Create a Lead object and check its fields
        List<String> fields = DeletedRecordsController.getObjectFields('Lead');
        //System.assert(fields.contains('Id'), 'Id field should be included');
        //System.assert(fields.contains('Name'), 'Name field should be included');
        // Add more field checks as necessary
    }

    @isTest
    static void testGetDeletedRecords() {
        // Setup: Create a Lead record and delete it
        Lead testLead = new Lead(LastName = 'Test Lead', Company='PLM');
        insert testLead;
        delete testLead;

        // Execute: Fetch deleted records
        List<String> fields = new List<String>{'Id', 'LastName'};
        List<Map<String, Object>> deletedRecords = DeletedRecordsController.getDeletedRecords('Lead', fields, '');

        // Verify: Check if the deleted record is returned
        System.assertEquals(1, deletedRecords.size(), 'There should be one deleted record');
        //Map<String, Object> record = deletedRecords[0];
        //System.assert(record.containsKey('Id'), 'Record should contain Id');
        //System.assert(record.containsKey('LastName'), 'Record should contain LastName');
        //System.assertEquals('Test Lead', record.get('LastName'), 'LastName should be "Test Lead"');
    }

    @isTest
    static void testRestoreRecord() {
        // Setup: Create and delete a Lead record
        Lead testLead = new Lead(LastName = 'Test Lead', Company = 'PLM');
        insert testLead;
        delete testLead;

        // Execute: Restore the deleted record
        List<Lead> leadsBefore = [SELECT Id FROM Lead WHERE Id = :testLead.Id ALL ROWS];
        System.assertEquals(1, leadsBefore.size(), 'Lead should be in Recycle Bin');
        
        DeletedRecordsController.restoreRecord(testLead.Id, 'Lead');

        // Verify: Check if the record is restored
        //List<Lead> leadsAfter = [SELECT Id FROM Lead WHERE Id = :testLead.Id];
        //System.assertEquals(1, leadsAfter.size(), 'Lead should be restored');
        //System.assertEquals(testLead.Id, leadsAfter[0].Id, 'Restored Lead should have the same Id');
    }

    @isTest
    static void testRestoreRecordForClient() {
        // Setup: Create and delete a Client__c record
        Lead testClient = new Lead(LastName = 'Test Client', Company = 'PLM' );
        insert testClient;
        delete testClient;

        // Execute: Restore the deleted record
        List<Lead> clientsBefore = [SELECT Id FROM Lead WHERE Id = :testClient.Id ALL ROWS];
        System.assertEquals(1, clientsBefore.size(), 'Lead should be in Recycle Bin');
        
        DeletedRecordsController.restoreRecord(testClient.Id, 'Lead');

        // Verify: Check if the record is restored
        //List<Client__c> clientsAfter = [SELECT Id FROM Client__c WHERE Id = :testClient.Id];
        //System.assertEquals(1, clientsAfter.size(), 'Client should be restored');
        //System.assertEquals(testClient.Id, clientsAfter[0].Id, 'Restored Client should have the same Id');
    }

    @isTest
    static void testRestoreRecordForCase() {
        // Setup: Create and delete a Case record
        Case testCase = new Case(Subject = 'Test Case', Reason__c = 'RECONNECT REQUESTS');
        insert testCase;
        delete testCase;

        // Execute: Restore the deleted record
        List<Case> casesBefore = [SELECT Id FROM Case WHERE Id = :testCase.Id ALL ROWS];
        //System.assertEquals(1, casesBefore.size(), 'Case should be in Recycle Bin');
        
        DeletedRecordsController.restoreRecord(testCase.Id, 'Case');

        // Verify: Check if the record is restored
        //List<Case> casesAfter = [SELECT Id FROM Case WHERE Id = :testCase.Id];
        //System.assertEquals(1, casesAfter.size(), 'Case should be restored');
        //System.assertEquals(testCase.Id, casesAfter[0].Id, 'Restored Case should have the same Id');
    }
}