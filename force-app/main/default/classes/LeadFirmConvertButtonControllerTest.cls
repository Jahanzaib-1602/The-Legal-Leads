@isTest(SeeAllData=False)
public class LeadFirmConvertButtonControllerTest {
    @testSetup
    public static void setup()
    {
        // Create test data for Firms_Leads__c object
        Firms_Leads__c testFirmLead = new Firms_Leads__c();
        testFirmLead.Name = 'Test Firm Lead';
        testFirmLead.Practice_Area__c='LA';
		testFirmLead.POC_First_Name__c = 'test';
        testFirmLead.Prospect_Status__c = 'Contact Attempt';
        testFirmLead.Title_Department__c = 'IT';
        
        insert testFirmLead;
    }
    
    // Test method to cover the positive scenario
@isTest
public static void testCreateAccountPositive() {
    // Create test data for Firms_Leads__c object
    Firms_Leads__c testFirmLead = new Firms_Leads__c();
    testFirmLead.Name = 'Test Firm Lead';
    testFirmLead.Practice_Area__c = 'LA';
    testFirmLead.POC_First_Name__c = 'test';
    testFirmLead.Prospect_Status__c = 'Contact Attempt';
    testFirmLead.Title_Department__c = 'IT';

    insert testFirmLead;

    // Call the createAccount method from the controller
    test.startTest();
    LeadFirmConvertButtonController.AccountDetails result = LeadFirmConvertButtonController.createAccount(testFirmLead.Id);
    test.stopTest();

    // Ensure the result is not null
    System.assertNotEquals(null, result);

    // Query for the Account record created during conversion
    Account newFirm = [SELECT Id, Name, Prospect_Status__c FROM Account WHERE Name = 'Test Firm Lead'];

    // Perform assertions to validate the result
    System.assertNotEquals(null, newFirm);
    System.assertEquals('Test Firm Lead', newFirm.Name);
    //System.assertEquals('Contact Attempt', newFirm.Prospect_Status__c);
    // Add additional assertion statements if necessary based on Account properties.
}

@isTest
public static void testBulkCreateAccountPositive() {
    List<Firms_Leads__c> prospectList = new List<Firms_Leads__c>();
    for (Integer i = 0; i < 5; i++) {
        Firms_Leads__c newProspect = new Firms_Leads__c();
        newProspect.Name = 'TestCase' + i;
        newProspect.Email__c = 'testcase' + i + '@gmail.com';
        newProspect.Phone__c = '555123011' + i;
        prospectList.add(newProspect);
    }

    insert prospectList;

    // Call the createAccount method from the controller
    test.startTest();
    List<LeadFirmConvertButtonController.AccountDetails> resultList = new List<LeadFirmConvertButtonController.AccountDetails>();
    for (Firms_Leads__c prospect : prospectList) {
        LeadFirmConvertButtonController.AccountDetails result = LeadFirmConvertButtonController.createAccount(prospect.Id);
        if (result != null) {
            resultList.add(result);
        }
    }
    test.stopTest();

    // Ensure the resultList is not empty and contains AccountDetails
    System.assertNotEquals(0, resultList.size());
    for (LeadFirmConvertButtonController.AccountDetails accountDetails : resultList) {
        System.assertNotEquals(null, accountDetails);
        // Add additional assertion statements if necessary based on AccountDetails properties.
    }
}


    // Test method to cover the exception scenario
    @isTest
    public static void testCreateAccountException() {
        // Create test data for Firms_Leads__c object
		Firms_Leads__c testFirmLead = new Firms_Leads__c();
		
        
		test.startTest();
        // Call the createAccount method from the controller
        LeadFirmConvertButtonController.AccountDetails result = LeadFirmConvertButtonController.createAccount(testFirmLead.id);
        test.stopTest();


    }
        // Test method to cover the negative scenario of a missing required field in Firms_Leads__c
    @isTest
    public static void testCreateAccountNegativeMissingFields() {
        // Create a Firms_Leads__c record without required fields
        Firms_Leads__c testFirmLead = new Firms_Leads__c();
        testFirmLead.Name = 'Test Firm Lead';

        test.startTest();
        // Call the createAccount method from the controller
        LeadFirmConvertButtonController.AccountDetails result = LeadFirmConvertButtonController.createAccount(testFirmLead.Id);
        test.stopTest();

        // Ensure the result is null because the Firms_Leads__c record is missing required fields
        System.assertEquals(null, result);
    }
    
    // Test method to cover boundary testing for createAccount method
    @isTest
    public static void testBoundaryCreateAccount() {
        // Create test data for Firms_Leads__c object with maximum field values
        Firms_Leads__c testFirmLead = new Firms_Leads__c();
        testFirmLead.Name = 'X'.repeat(80); // Maximum length for Name field
        testFirmLead.Practice_Area__c = 'LA';
        testFirmLead.POC_First_Name__c = 'test';
        testFirmLead.Prospect_Status__c = 'Contact Attempt';
        testFirmLead.Title_Department__c = 'IT';
        // Set other required fields and mappings accordingly

        insert testFirmLead;

        // Call the createAccount method from the controller
        test.startTest();
        LeadFirmConvertButtonController.AccountDetails result = LeadFirmConvertButtonController.createAccount(testFirmLead.Id);
        test.stopTest();

       // Ensure the result is not null
        System.assertNotEquals(null, result);

        // Query for the created Account record
        Account newFirm = [SELECT Id, Name, Prospect_Status__c, Practice_Area__c, POC_First_Name__c, Title_Department__c FROM Account WHERE Name = :testFirmLead.Name];

        // Perform assertions to validate the expected results for maximum field values
        System.assertEquals(testFirmLead.Name, newFirm.Name);
        System.assertEquals(testFirmLead.Practice_Area__c, newFirm.Practice_Area__c);
        System.assertEquals(testFirmLead.POC_First_Name__c, newFirm.POC_First_Name__c);
        //System.assertEquals(testFirmLead.Prospect_Status__c, newFirm.Prospect_Status__c);
        System.assertEquals(testFirmLead.Title_Department__c, newFirm.Title_Department__c);
    }
    
}