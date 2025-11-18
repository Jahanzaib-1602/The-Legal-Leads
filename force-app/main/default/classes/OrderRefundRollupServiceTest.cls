@isTest
private class OrderRefundRollupServiceTest {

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

        // Create a set of clients to test different rollup scenarios
        List<Client__c> clients = new List<Client__c>{
            // Client 1: Fully refunded, should be included in the sum ($100)
            new Client__c(
                Name = 'Refunded Client 1',
                Lead_Order__c = ord.Id,
                Vendor_Lead_Status__c = 'Refunded',
                Refund_Amount_Due__c = 100.00,
                Refund_Applied_to_Payout__c = true
            ),
            // Client 2: Fully refunded, should be included in the sum ($50)
            new Client__c(
                Name = 'Refunded Client 2',
                Lead_Order__c = ord.Id,
                Vendor_Lead_Status__c = 'Refunded',
                Refund_Amount_Due__c = 50.00,
                Refund_Applied_to_Payout__c = true
            ),
            // Client 3: Pending refund, should NOT be included in the sum
            new Client__c(
                Name = 'Pending Refund Client',
                Lead_Order__c = ord.Id,
                Vendor_Lead_Status__c = 'pending refund',
                Refund_Amount_Due__c = 75.00,
                Refund_Applied_to_Payout__c = false
            ),
            // Client 4: Different status, should NOT be included
            new Client__c(
                Name = 'Pending Client',
                Lead_Order__c = ord.Id,
                Vendor_Lead_Status__c = 'pending'
            )
        };
        insert clients;
    }

    @isTest
    static void testRollup_CalculatesCorrectSum() {
        // Arrange: Get the Order Id from the setup data
        Order testOrder = [SELECT Id FROM Order LIMIT 1];
        Set<Id> orderIds = new Set<Id>{ testOrder.Id };

        Test.startTest();
        // Act: Call the service method to perform the rollup
        OrderRefundRollupService.updateOrderRefundTotals(orderIds);
        Test.stopTest();

        // Assert: Verify the order's total refund amount is the sum of the two 'Refunded' clients
        Order updatedOrder = [SELECT Total_Refund_Amounts__c FROM Order WHERE Id = :testOrder.Id];
        System.assertEquals(150.00, updatedOrder.Total_Refund_Amounts__c, 'Total refund amount should be the sum of applied refunds.');
    }

    @isTest
    static void testRollup_ResetsToZeroWhenNoRefunds() {
        // Arrange: Get the test order and update the refunded clients to a non-refunded state
        Order testOrder = [SELECT Id FROM Order LIMIT 1];
        List<Client__c> refundedClients = [SELECT Id FROM Client__c WHERE Vendor_Lead_Status__c = 'Refunded'];
        
        for(Client__c c : refundedClients) {
            c.Vendor_Lead_Status__c = 'pending'; // Simulate a reversal
        }
        update refundedClients;
        
        Set<Id> orderIds = new Set<Id>{ testOrder.Id };

        Test.startTest();
        // Act: Call the service method again
        OrderRefundRollupService.updateOrderRefundTotals(orderIds);
        Test.stopTest();

        // Assert: Verify the total is now 0
        Order updatedOrder = [SELECT Total_Refund_Amounts__c FROM Order WHERE Id = :testOrder.Id];
        System.assertEquals(0, updatedOrder.Total_Refund_Amounts__c, 'Total should be 0 when no clients are in a refunded state.');
    }
    
    @isTest
    static void testRollup_HandlesEmptyAndNullInput() {
        // Arrange: Prepare empty and null sets
        Set<Id> emptySet = new Set<Id>();
        Set<Id> nullSet = null;

        Test.startTest();
        // Act: Call the method with invalid inputs. This tests the guard clause.
        OrderRefundRollupService.updateOrderRefundTotals(emptySet);
        OrderRefundRollupService.updateOrderRefundTotals(nullSet);
        Test.stopTest();

        // Assert: No assertion needed, the test passes if no exception is thrown.
        // This ensures the initial null/empty check in the method works.
    }
}