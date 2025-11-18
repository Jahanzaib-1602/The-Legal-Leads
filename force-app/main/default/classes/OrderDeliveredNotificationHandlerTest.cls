@isTest
private class OrderDeliveredNotificationHandlerTest {
    @isTest
    static void testInsert() {
        // Create test data
        Account testAccount = new Account();
        testAccount.Name = 'Test';
        insert testAccount;
        
        List<Order> orders = new List<Order>();
        for(Integer i = 0; i < 5; i++) {
            orders.add(new Order(
                AccountId = testAccount.Id,
                Status = 'Draft',
                EffectiveDate = Date.today(),
                Order_Delivered__c = 20*i,
                Order_Amount_Text__c = '100',
                Contract_Type__c = 'Partial Payment',
                Second_Invoice_Date__c = Date.today()
            ));
        }       
        // Trigger context for insert operation
        Test.startTest();
        	insert orders;
        Test.stopTest();
        
    }
    
    @isTest
    static void testUpdate() {
        // Create test data
        Account testAccount = new Account();
        testAccount.Name = 'Test';
        insert testAccount;
        
        List<Order> orders = new List<Order>();
        for(Integer i = 0; i < 5; i++) {
            orders.add(new Order(
                AccountId = testAccount.Id,
                Status = 'Draft',
                EffectiveDate = Date.today(),
                Order_Delivered__c = 20*i,
                Order_Amount_Text__c = '100',
                Contract_Type__c = 'Partial Payment',
                Second_Invoice_Date__c = Date.today()
            ));
        }
        insert orders;
        
        for(Order record: orders){
            record.Order_Delivered__c+=20;
        }
        
        // Trigger context for insert operation
        Test.startTest();
        	update orders;
        Test.stopTest();
        
    }
}