@isTest
private class ModalFieldConfigControllerTest {

    @isTest
    static void testGetModalFields_Success() {

        String objectApiName = 'Lead';
        Integer step = 1;
        String section = 'Lead Contact Information';

        Test.startTest();
        List<ModalFieldConfigController.FieldConfigWrapper> results = ModalFieldConfigController.getModalFields(
            objectApiName,
            step,
            section
        );
        Test.stopTest();

        System.assertNotEquals(null, results, 'The returned list should not be null.');
        System.assertEquals(10, results.size(), 'Expected to find 10 matching configuration records.');
    }

    @isTest
    static void testGetModalFields_NoResultsFound() {
        String objectApiName = 'Opportunity';
        Integer step = 99;
        String section = 'NonExistentSection';
        Test.startTest();
        List<ModalFieldConfigController.FieldConfigWrapper> results = ModalFieldConfigController.getModalFields(
            objectApiName,
            step,
            section
        );
        Test.stopTest();
        System.assertNotEquals(null, results, 'The returned list should not be null, even if empty.');
        System.assertEquals(0, results.size(), 'Expected to find 0 matching configuration records.');
    }
    
    @isTest
    static void testFieldConfigWrapper_Constructor() {

        String fieldApi = 'Test__c';
        Integer order = 10;
        ModalFieldConfigController.FieldConfigWrapper wrapper = new ModalFieldConfigController.FieldConfigWrapper(fieldApi, order);
        System.assertEquals(fieldApi, wrapper.fieldApiName, 'The fieldApiName property was not set correctly.');
        System.assertEquals(order, wrapper.order, 'The order property was not set correctly.');
    }
}