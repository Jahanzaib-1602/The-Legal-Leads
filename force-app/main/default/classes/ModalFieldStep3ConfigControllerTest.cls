@isTest
private class ModalFieldStep3ConfigControllerTest {

    @isTest
    static void testGetModalFields_RegularLead() {
        Lead testLead = new Lead(
            LastName = 'Regular',
            Company = 'Test Co'
        );
        insert testLead;

        Test.startTest();
        List<ModalFieldStep3ConfigController.FieldConfigWrapper> results =
            ModalFieldStep3ConfigController.getModalFieldsStep3(
                'Lead', 3, 'Birth Dates', testLead.Id
            );
        Test.stopTest();

        System.assertNotEquals(null, results);
        System.assert(results.size() >= 0);
    }

    @isTest
    static void testGetModalFields_DateDeceasedOBO() {
        Lead testLead = new Lead(
            LastName = 'Deceased',
            Company = 'Test Co',
            Date_Deceased__c = '10/06/2025'
        );
        insert testLead;

        Test.startTest();
        List<ModalFieldStep3ConfigController.FieldConfigWrapper> results =
            ModalFieldStep3ConfigController.getModalFieldsStep3(
                'Lead', 3, 'Birth Dates', testLead.Id
            );
        Test.stopTest();

        System.assertNotEquals(null, results);
    }

    @isTest
    static void testGetModalFields_CallingForSomeoneElseOBO() {
        Lead testLead = new Lead(
            LastName = 'OBO Caller',
            Company = 'Test Co',
            Calling_for_yourself_or_someone_else__c = 'Someone Else'
        );
        insert testLead;

        Test.startTest();
        List<ModalFieldStep3ConfigController.FieldConfigWrapper> results =
            ModalFieldStep3ConfigController.getModalFieldsStep3(
                'Lead', 3, 'Birth Dates', testLead.Id
            );
        Test.stopTest();

        System.assertNotEquals(null, results);
    }

    @isTest
    static void testGetModalFields_NoResultsFound() {
        Lead testLead = new Lead(LastName='NoConfig', Company='Test Co');
        insert testLead;

        Test.startTest();
        List<ModalFieldStep3ConfigController.FieldConfigWrapper> results =
            ModalFieldStep3ConfigController.getModalFieldsStep3(
                'Opportunity', 99, 'NonExistentSection', testLead.Id
            );
        Test.stopTest();

        System.assertNotEquals(null, results);
        System.assertEquals(0, results.size());
    }

    @isTest
    static void testFieldConfigWrapper_Constructor() {
        ModalFieldStep3ConfigController.FieldConfigWrapper wrapper =
            new ModalFieldStep3ConfigController.FieldConfigWrapper('Test__c', 10);

        System.assertEquals('Test__c', wrapper.fieldApiName);
        System.assertEquals(10, wrapper.order);
    }
}