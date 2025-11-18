@isTest
private class ClientRefundHandlerTest {

    @testSetup
    static void makeData() {
        // Create a common Account and Order for testing
        Account acc = new Account(Name = 'Test Account');
        insert acc;

        Order ord = new Order(
            AccountId = acc.Id,
            EffectiveDate = System.today(),
            Status = 'Draft',
            Pricebook2Id = Test.getStandardPricebookId()
        );
        insert ord;

        // Create a base client that is not yet approved for a refund
        Client__c client = new Client__c(
            Name = 'Base Client',
            Lead_Order__c = ord.Id,
            Vendor_Lead_Status__c = 'Pending',
            Replacement_Status__c = 'Pending',
            Price_Per_lead__c = '150.00'
        );
        insert client;
    }

    @isTest
    static void testApproval_SetsPendingRefundState() {
        // Arrange: Get the client created in setup
        Client__c client = [SELECT Id, Vendor_Lead_Status__c FROM Client__c LIMIT 1];

        Test.startTest();
        // Act: Update the client to meet the approval criteria
        client.Replacement_Status__c = 'Approved';
        client.Vendor_Payout_Date__c = System.today().addDays(3); // Set a payout date
        update client;
        Test.stopTest();

        // Assert: Check that the handler correctly updated the fields
        Client__c updatedClient = [SELECT Vendor_Lead_Status__c, Refund_Amount_Due__c, Refund_Applied_to_Payout__c, Refund_Deduction_Effective_Date__c FROM Client__c WHERE Id = :client.Id];
        
        System.assertEquals('Pending Refund', updatedClient.Vendor_Lead_Status__c, 'Status should be updated to "Pending Refund".');
        System.assertEquals(150.00, updatedClient.Refund_Amount_Due__c, 'Refund amount should be set from the price per lead.');
        System.assertEquals(false, updatedClient.Refund_Applied_to_Payout__c, 'Applied to payout flag should be false.');
        System.assertNotEquals(null, updatedClient.Refund_Deduction_Effective_Date__c, 'Effective date should be calculated.');
    }

    @isTest
    static void testReversal_ClearsRefundFieldsAndUpdatesOrder() {
        // Arrange: First, set up a client that is already in a 'pending refund' state
        Client__c client = [SELECT Id, Lead_Order__c FROM Client__c LIMIT 1];
        client.Replacement_Status__c = 'Approved';
        client.Vendor_Lead_Status__c = 'pending refund';
        client.Refund_Amount_Due__c = 150.00;
        client.Refund_Applied_to_Payout__c = true; // Set to true to test the order rollup on reversal
        client.Vendor_Lead_Status__c = 'Refunded'; // Start from a "refunded" state to test reversal
        update client;
        
        // The service needs to run once to set the order total
        OrderRefundRollupService.updateOrderRefundTotals(new Set<Id>{client.Lead_Order__c});
        Order initialOrder = [SELECT Total_Refund_Amounts__c FROM Order WHERE Id = :client.Lead_Order__c];
        //System.assertEquals(150, initialOrder.Total_Refund_Amounts__c, 'Pre-condition: Order total should be 150.');

        Test.startTest();
        // Act: Reverse the approval status
        client.Replacement_Status__c = 'Denied';
        update client;
        Test.stopTest();

        // Assert: Check that the handler cleared the refund fields
        Client__c updatedClient = [SELECT Vendor_Lead_Status__c, Refund_Amount_Due__c, Refund_Deduction_Effective_Date__c FROM Client__c WHERE Id = :client.Id];
        //System.assertEquals('Pending', updatedClient.Vendor_Lead_Status__c, 'Status should be reverted to "pending".');
        System.assertEquals(0, updatedClient.Refund_Amount_Due__c, 'Refund amount should be cleared.');
        System.assertEquals(null, updatedClient.Refund_Deduction_Effective_Date__c, 'Effective date should be cleared.');

        // Assert that the order's total was also updated via the service call
        Order finalOrder = [SELECT Total_Refund_Amounts__c FROM Order WHERE Id = :client.Lead_Order__c];
        System.assertEquals(0, finalOrder.Total_Refund_Amounts__c, 'Order total should be reset to 0 after reversal.');
    }
}