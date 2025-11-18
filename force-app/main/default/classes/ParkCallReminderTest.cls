@isTest
private class ParkCallReminderTest {
    @isTest
    static void testIsVendorSet_WithVendor() {
        // Create a Vendor (if Vendor__c is a lookup field to another object, like Account)
        Account testVendor = new Account(
            Name = 'Test Vendor'
        );
        insert testVendor;

        // Create a Lead with a valid Vendor__c value
        Lead testLead = new Lead(
            FirstName = 'Test',
            LastName = 'User',
            Company = 'Test Company',
            Vendor__c = testVendor.Id // Assign the Vendor Id here
        );
        insert testLead;

        // Test the method when Vendor__c is set
        Test.startTest();
        Boolean result = ParkCallReminder.isVendorSet(testLead.Id);
        Test.stopTest();

        // Print the result value to the debug log
        System.debug('Result with Vendor__c populated: ' + result);

        // Assert that the result is true since Vendor__c is populated
        System.assertEquals(true, result, 'The Vendor__c field should be populated');
    }

    @isTest
    static void testIsVendorSet_WithoutVendor() {
        // Create a Lead without a Vendor__c value
        Lead testLead = new Lead(
            FirstName = 'Test',
            LastName = 'User',
            Company = 'Test Company'
        );
        insert testLead;

        // Test the method when Vendor__c is not set
        Test.startTest();
        Boolean result = ParkCallReminder.isVendorSet(testLead.Id);
        Test.stopTest();

        // Print the result value to the debug log
        System.debug('Result with Vendor__c not populated: ' + result);

        // Assert that the result is false since Vendor__c is not populated
        System.assertEquals(false, result, 'The Vendor__c field should not be populated');
    }

    @isTest
    static void testIsVendorSet_WithInvalidLeadId() {
        // Simulate an invalid Lead Id (intentionally invalid format)
        Id invalidLeadId = '00Q000000000000'; // This is a valid format but not an actual Lead Id.

        Test.startTest();
        try {
            // This should throw an exception since the Lead doesn't exist
            ParkCallReminder.isVendorSet(invalidLeadId);
            System.assert(false, 'An exception should have been thrown for an invalid Lead Id');
        } catch (AuraHandledException e) {
            // Print the error message to the debug log
            System.debug('Error with invalid Lead Id: ' + e.getMessage());

            // Assert that the exception is thrown
            System.assert(e.getMessage().contains('Script-thrown exception'), 'The error message should contain "Error retrieving lead information"');
        }
        Test.stopTest();
    }
}