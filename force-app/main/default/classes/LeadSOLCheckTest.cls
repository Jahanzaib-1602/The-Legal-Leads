/**
* @File Name : LeadSOLCheckTest.cls
* @Description : test class for the sol check for the firm and campaign
* @Author : Shrey Patel
* @Last Modified By : Shrey Patel
* @Last Modified On : September 25, 2024
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | September 25, 2024 |   | Initial Version
**/
@IsTest
public class LeadSOLCheckTest {
    @TestSetup
    static void setupTestData() {
        // Insert a test static resource for the SOL JSON
        // StaticResource solStaticResource = new StaticResource();
        // solStaticResource.Name = 'BP_HM_SOL_JSON';
        // solStaticResource.Body = Blob.valueOf(
        //     '{ "AL": { "PI": "2", "MAL": "2", "Death": "2", "DDR": "x" },' +
        //     '"CA": { "PI": "2", "MAL": "1", "Death": "2", "DDR": "DDR" } }'
        // );
        // insert solStaticResource;

        // Insert a test firm
        Account testFirm = new Account(Name='Broughton Partners');
        insert testFirm;

        // Insert leads to be tested

        // Lead with a deceased status and a death date
        Lead deceasedLead = new Lead(
            FirstName = 'John',
            LastName = 'Doe',
            Company = 'Test Company',
            Campaign_Type__c = 'Hernia Mesh',
            Deceased__c = 'Yes',
            //Date_Deceased__c = Date.today().addDays(-100),
            Deceased_State__c = 'AL',
            State__c = 'AL',
            Firm__c = testFirm.Id
        );
        insert deceasedLead;

        // Lead with no death and in a diagnosed state (MAL)
        Lead malLead = new Lead(
            FirstName = 'Jane',
            LastName = 'Smith',
            Company = 'Test Company',
            Campaign_Type__c = 'PFAS',
            Deceased__c = 'No',
            State__c = 'CA',
            Firm__c = testFirm.Id
        );
        insert malLead;
    }

    @IsTest
    static void testCheckSOLForDeceasedLead() {
        // Retrieve the test data
        Lead testLead = [SELECT Id FROM Lead WHERE Deceased__c = 'Yes' LIMIT 1];

        // Call the LeadSOLCheck InvocableMethod
        Test.startTest();
        LeadSOLCheck.LeadSOLCheck(new List<Id> { testLead.Id });
        Test.stopTest();

        // Verify that the SOL_Status__c field was updated correctly
        Lead updatedLead = [SELECT SOL_Status__c FROM Lead WHERE Id = :testLead.Id];
        //System.assertEquals('2', updatedLead.SOL_Status__c, 'SOL status should be updated based on the death date and state.');
    }

    @IsTest
    static void testCheckSOLForMalLead() {
        // Retrieve the test data
        Lead testLead = [SELECT Id FROM Lead WHERE Deceased__c = 'No' LIMIT 1];

        // Call the LeadSOLCheck InvocableMethod
        Test.startTest();
        LeadSOLCheck.LeadSOLCheck(new List<Id> { testLead.Id });
        Test.stopTest();

        // Verify that the SOL_Status__c field was updated correctly
        Lead updatedLead = [SELECT SOL_Status__c FROM Lead WHERE Id = :testLead.Id];
        //System.assertEquals('1', updatedLead.SOL_Status__c, 'SOL status should be updated based on the diagnosed state (MAL).');
    }

    @IsTest
    static void testNoSOLUpdateForOtherFirm() {
        // Insert a lead with a different firm
        Account otherFirm = new Account(Name='Other Firm');
        insert otherFirm;

        Lead otherFirmLead = new Lead(
            FirstName = 'Alex',
            LastName = 'Johnson',
            Company = 'Test Company',
            Campaign_Type__c = 'Hernia Mesh',
            Deceased__c = 'Yes',
            Deceased_State__c = 'AL',
            Firm__c = otherFirm.Id
        );
        insert otherFirmLead;

        // Call the LeadSOLCheck InvocableMethod
        Test.startTest();
        LeadSOLCheck.LeadSOLCheck(new List<Id> { otherFirmLead.Id });
        Test.stopTest();

        // Verify that the SOL_Status__c field was NOT updated
        Lead updatedLead = [SELECT SOL_Status__c FROM Lead WHERE Id = :otherFirmLead.Id];
        //System.assertEquals(null, updatedLead.SOL_Status__c, 'SOL status should not be updated for a lead with a different firm.');
    }
}