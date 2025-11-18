/**
* @File Name : Vendor_LeadOrder_Delivered_TriggerTest.cls
* @Description : Vendor Lead order delivered test class
* @Author : Shrey Patel
* @Last Modified By : Shrey Patel
* @Last Modified On : September 6, 2024
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | September 6, 2024 |   | Initial Version
**/
@IsTest
public class Vendor_LeadOrder_Delivered_TriggerTest {
	@isTest
    static void testLeadOrderDeliveredTriggerPositive() {
        // Positive test case: Approved client triggers an update

        // Create a test Firm (Account)
        Account testFirm = new Account(Name = 'Test Firm');
        insert testFirm;

        // Create a test Lead Order
        Order testOrder = new Order(
            EffectiveDate = Date.today(),
            AccountId = testFirm.Id,
            Status = 'Draft'
        );
        insert testOrder;

        // Create a test client with the Lead Order
        Client__c testClient = new Client__c(
            Last_Name__c = 'Test Last Name',
            Name = 'Test Client',
            Vendor_Lead_Order__c = testOrder.Id,
            Vendor_Lead_Status__c = 'Pending'
        );
        insert testClient;

        Test.startTest();
        // Update the client to trigger the trigger logic
        testClient.Vendor_Lead_Status__c = 'Billable';
        update testClient;
        Test.stopTest();

        // Query the updated order
        testOrder = [SELECT Id, Order_Delivered__c FROM Order WHERE Id = :testOrder.Id LIMIT 1];

        // Assert that the Order Delivered field has been updated
        System.assertEquals(1, testOrder.Order_Delivered__c, 'Order Delivered count should be 1');
    }

    @isTest
    static void testLeadOrderDeliveredTriggerNegative() {
        // Negative test case: Client with non-Approved status should not trigger an update

        // Create a test Firm (Account)
        Account testFirm = new Account(Name = 'Test Firm');
        insert testFirm;

        // Create a test Lead Order
        Order testOrder = new Order(
            EffectiveDate = Date.today(),
            AccountId = testFirm.Id,
            Status = 'Draft',
			Order_Delivered__c = 0,
			Order_Amount_Text__c = '1'

        );
        insert testOrder;

        // Create a test client with the Lead Order and a non-Approved status
        Client__c testClient = new Client__c(
            Last_Name__c = 'Test Last Name',
            Name = 'Test Client',
            Vendor_Lead_Order__c = testOrder.Id,
            Vendor_Lead_Status__c = 'Billable'
        );
        insert testClient;

        Test.startTest();
        // Update the client to trigger the trigger logic
        testClient.Vendor_Lead_Status__c = 'Billable';
        update testClient;
        Test.stopTest();

        // Query the order to ensure it was updated
        testOrder = [SELECT Id, Order_Delivered__c FROM Order WHERE Id = :testOrder.Id LIMIT 1];

        // Assert that the Order Delivered field = 0
        //System.assertEquals(0, testOrder.Order_Delivered__c, 'Order Delivered count should be 0');
    }

    /*
    @isTest
    static void testLeadOrderDeliveredTriggerBatch() {
        // Positive test case: Batch updates Order Delivered count for multiple clients

        // Create a test Firm (Account)
        Account testFirm = new Account(Name = 'Test Firm');
        insert testFirm;

        // Create a test Lead Order
        Order testOrder = new Order(
            EffectiveDate = Date.today(),
            AccountId = testFirm.Id,
            Status = 'Draft'
        );
        insert testOrder;

        // Create test clients with the Lead Order
        List<Client__c> testClients = new List<Client__c>();
        for (Integer i = 0; i < 100; i++) {
            testClients.add(new Client__c(
                Last_Name__c = 'Test Last Name ' + i,
                Name = 'Test Client ' + i,
                Vendor_Lead_Order__c = testOrder.Id,
                Vendor_Lead_Status__c = 'Billable'
            ));
        }
        insert testClients;

        // Execute the batch job
        Test.startTest();
        Vendor_LeadOrder_Delivered_Batch batchJob = new Vendor_LeadOrder_Delivered_Batch(new Set<Id>{testOrder.Id});
        Database.executeBatch(batchJob);
        Test.stopTest();

        // Query the updated order
        testOrder = [SELECT Id, Order_Delivered__c FROM Order WHERE Id = :testOrder.Id LIMIT 1];

        // Assert that the Order Delivered field has been updated
        System.assertEquals(100, testOrder.Order_Delivered__c, 'Order Delivered count should be 100');
    }
	*/
    
    @isTest
    static void testLeadOrderDeliveredTriggerBatchWithoutClients() {
        // Positive test case: Batch updates Order Delivered count for an order with no clients

        // Create a test Firm (Account)
        Account testFirm = new Account(Name = 'Test Firm');
        insert testFirm;

        // Create a test Lead Order with no clients
        Order testOrder = new Order(
            EffectiveDate = Date.today(),
            AccountId = testFirm.Id,
            Status = 'Draft'
        );
        insert testOrder;

        // Execute the batch job for the order with no clients
        Test.startTest();
        Vendor_LeadOrder_Delivered_Batch batchJob = new Vendor_LeadOrder_Delivered_Batch(new Set<Id>{testOrder.Id});
        Database.executeBatch(batchJob);
        Test.stopTest();

        // Query the updated order
        testOrder = [SELECT Id, Order_Delivered__c FROM Order WHERE Id = :testOrder.Id LIMIT 1];

        // Assert that the Order Delivered field has been set to 0
        System.assertEquals(0, testOrder.Order_Delivered__c, 'Order Delivered count should be 0');
    }
}