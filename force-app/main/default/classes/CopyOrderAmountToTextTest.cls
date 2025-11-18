@isTest
private class CopyOrderAmountToTextTest {
    @isTest
    static void testBatchJob() {
        // Create test data
        Account acc = new Account();
        acc.Name = 'Test';
        insert acc;
        List<Order> orders = new List<Order>();
        for (Integer i = 0; i < 200; i++) {
            orders.add(new Order(
                Order_Amount__c = 100,
                Order_Amount_Zoho__c = 200,
                AccountId = acc.Id,
                EffectiveDate = Date.newInstance(1900, 01, 1),
                Status = 'Draft'
            ));
        }
        insert orders;
        // Run the batch job
        Test.startTest();
        CopyOrderAmountToText batchJob = new CopyOrderAmountToText();
        Id batchJobId = Database.executeBatch(batchJob);
        Test.stopTest();
        // Verify the results
        List<Order> updatedOrders = [SELECT Id,Order_Amount__c,Order_Amount_Zoho__c, Order_Amount_Text__c, Order_Amount_Zoho_Text__c FROM Order];
        for (Order o : updatedOrders) {
            System.assertEquals(String.valueOf(o.Order_Amount__c), o.Order_Amount_Text__c);
            System.assertEquals(String.valueOf(o.Order_Amount_Zoho__c), o.Order_Amount_Zoho_Text__c);
        }
    }
}