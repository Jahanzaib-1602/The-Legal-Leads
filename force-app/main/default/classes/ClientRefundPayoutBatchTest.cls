@isTest
private class ClientRefundPayoutBatchTest {

    @testSetup
    static void makeData() {
        // Create common test data
        Account acc = new Account(Name = 'Test Account');
        insert acc;

        Order ord = new Order(
            AccountId = acc.Id,
            EffectiveDate = System.today(),
            Status = 'Draft',
            Pricebook2Id = Test.getStandardPricebookId()
        );
        insert ord;

        // Calculate the upcoming Friday to use as the target payout date.
        // This logic ensures the test is not dependent on the day of the week it is run.
        Date today = System.today();
        Date payoutFriday = today.toStartofWeek().addDays(5);
        if (payoutFriday < today) {
            payoutFriday = payoutFriday.addDays(7);
        }

        // Create clients for the batch test
        List<Client__c> clients = new List<Client__c>{
            // Client 1: Ready to be processed by the batch
            new Client__c(
                Name = 'Batch Target Client',
                Lead_Order__c = ord.Id,
                Vendor_Lead_Status__c = 'pending refund',
                Refund_Amount_Due__c = 125.50,
                Refund_Applied_to_Payout__c = false,
                Refund_Deduction_Effective_Date__c = payoutFriday
            ),
            // Client 2: Wrong status, should be ignored by the batch query
            new Client__c(
                Name = 'Wrong Status Client',
                Lead_Order__c = ord.Id,
                Vendor_Lead_Status__c = 'Refunded',
                Refund_Amount_Due__c = 50.00,
                Refund_Applied_to_Payout__c = true,
                Refund_Deduction_Effective_Date__c = payoutFriday
            ),
            // Client 3: Wrong date, should be ignored by the batch query
            new Client__c(
                Name = 'Wrong Date Client',
                Lead_Order__c = ord.Id,
                Vendor_Lead_Status__c = 'pending refund',
                Refund_Amount_Due__c = 80.00,
                Refund_Applied_to_Payout__c = false,
                Refund_Deduction_Effective_Date__c = payoutFriday.addDays(7)
            )
        };
        insert clients;
    }

    @isTest
    static void testBatchExecution_ProcessesCorrectClients() {
        // Arrange: Get data and calculate the target payout date again
        Client__c targetClient = [SELECT Id FROM Client__c WHERE Name = 'Batch Target Client'];
        Order testOrder = [SELECT Id FROM Order LIMIT 1];
        
        Date today = System.today();
        Date payoutFriday = today.toStartofWeek().addDays(5);
        if (payoutFriday < today) {
            payoutFriday = payoutFriday.addDays(7);
        }

        Test.startTest();
        // Act: Instantiate and execute the batch for the specific payout date
        ClientRefundPayoutBatch batch = new ClientRefundPayoutBatch(payoutFriday);
        Database.executeBatch(batch);
        Test.stopTest();

        // Assert: Verify the results after the batch has run
        // 1. Check the client that should have been processed
        Client__c processedClient = [SELECT Vendor_Lead_Status__c, Refund_Applied_to_Payout__c, Refund_Date__c FROM Client__c WHERE Id = :targetClient.Id];
        System.assertEquals('Refunded', processedClient.Vendor_Lead_Status__c, 'Status should be updated to "Refunded".');
        System.assertEquals(true, processedClient.Refund_Applied_to_Payout__c, 'Applied flag should be set to true.');
        System.assertEquals(payoutFriday, processedClient.Refund_Date__c, 'Refund date should be set to the payout date.');

        // 2. Check that the Order's total was updated by the finish() method
        Order updatedOrder = [SELECT Total_Refund_Amounts__c FROM Order WHERE Id = :testOrder.Id];
        System.assertEquals(175.50, updatedOrder.Total_Refund_Amounts__c, 'Order total should be updated with the refunded amount.');
    }
    
    @isTest
    static void testBatchExecution_NoMatchingClients() {
        // Arrange: Use a date for which no clients are scheduled
        Date nonExistentPayoutDate = System.today().addYears(1);
        Order testOrder = [SELECT Id, Total_Refund_Amounts__c FROM Order LIMIT 1];

        Test.startTest();
        // Act: Execute the batch with a date that will find no records
        ClientRefundPayoutBatch batch = new ClientRefundPayoutBatch(nonExistentPayoutDate);
        Database.executeBatch(batch);
        Test.stopTest();

        // Assert:
        // 1. Confirm no clients were changed
        Integer updatedClients = [SELECT COUNT() FROM Client__c WHERE Vendor_Lead_Status__c = 'Refunded'];
        System.assertEquals(1, updatedClients, 'No new clients should have been changed to Refunded state.'); // The one from setup

        // 2. Confirm the order total was not touched
        Order finalOrder = [SELECT Total_Refund_Amounts__c FROM Order WHERE Id = :testOrder.Id];
        System.assertEquals(testOrder.Total_Refund_Amounts__c, finalOrder.Total_Refund_Amounts__c, 'Order total should not change when batch finds no records.');
    }
}