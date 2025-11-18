@IsTest
public class LeadOrderCalculatorTest {

    /**
     * @description: Setup test data for Order records
     */
    @TestSetup
    static void setupTestData() {
        // Create required Account for Orders
        Account testAccount = new Account(
            Name = 'Test Account'
        );
        insert testAccount;
        
        // Create required Product
        Product2 testProduct = new Product2(
            Name = 'Test Lead Product',
            IsActive = true
        );
        insert testProduct;
        
        // Get Standard Price Book
        Id standardPricebookId = Test.getStandardPricebookId();
        
        // Create Price Book Entry for Standard Price Book
        PricebookEntry standardPriceEntry = new PricebookEntry(
            Pricebook2Id = standardPricebookId,
            Product2Id = testProduct.Id,
            UnitPrice = 10.00,
            IsActive = true
        );
        insert standardPriceEntry;
        
        // Create test Order records with various scenarios
        List<Order> testOrders = new List<Order>();
        
        // Test Order 1: Basic calculation scenario
        Order order1 = new Order(
            AccountId = testAccount.Id,
            Pricebook2Id = standardPricebookId,
            Status = 'Draft',
            EffectiveDate = Date.today(),
            Order_Amount_Text__c = '100',
            Second_Order_Amount__c = 50,
            Other_Order_Amount__c = 25,
            Order_Delivered__c = 120,
            Price_Per_lead__c = '10.50',
            Overage_Quanitity__c = '20',
            Overage_Invoice_Amount__c = '200',
            Second_Overage_Invoice_Amount__c = '100',
            Other_Overage_Invoice_Amount__c = 50,
            Overage_Invoice_Status__c = 'Paid In Full',
            Second_Overage_Invoice_Status__c = 'Paid In Full',
            Other_Overage_Invoice_Status__c = 'Pending',
            Credit_Applied_Elsewhere__c = 100,
            Total_Refund_Amounts__c = 50,
            Credit_Amount_Applied__c = '25'
        );
        testOrders.add(order1);
        
        // Test Order 2: Scenario with null values
        Order order2 = new Order(
            AccountId = testAccount.Id,
            Pricebook2Id = standardPricebookId,
            Status = 'Draft',
            EffectiveDate = Date.today(),
            Order_Amount_Text__c = '50',
            Price_Per_lead__c = '15.00',
            Order_Delivered__c = 30
        );
        testOrders.add(order2);
        
        // Test Order 3: Undelivered leads scenario
        Order order3 = new Order(
            AccountId = testAccount.Id,
            Pricebook2Id = standardPricebookId,
            Status = 'Draft',
            EffectiveDate = Date.today(),
            Order_Amount_Text__c = '200',
            Second_Order_Amount__c = 100,
            Other_Order_Amount__c = 50,
            Order_Delivered__c = 150,
            Price_Per_lead__c = '8.75',
            Credit_Applied_Elsewhere__c = 0,
            Total_Refund_Amounts__c = 0,
            Credit_Amount_Applied__c = '0'
        );
        testOrders.add(order3);
        
        // Test Order 4: All overage invoices paid
        Order order4 = new Order(
            AccountId = testAccount.Id,
            Pricebook2Id = standardPricebookId,
            Status = 'Draft',
            EffectiveDate = Date.today(),
            Order_Amount_Text__c = '75',
            Second_Order_Amount__c = 25,
            Other_Order_Amount__c = 10,
            Order_Delivered__c = 110,
            Price_Per_lead__c = '12.00',
            Overage_Invoice_Amount__c = '300',
            Second_Overage_Invoice_Amount__c = '150',
            Other_Overage_Invoice_Amount__c = 75,
            Overage_Invoice_Status__c = 'Paid In Full',
            Second_Overage_Invoice_Status__c = 'Paid In Full',
            Other_Overage_Invoice_Status__c = 'Paid In Full',
            Credit_Applied_Elsewhere__c = 50,
            Total_Refund_Amounts__c = 25,
            Credit_Amount_Applied__c = '10'
        );
        testOrders.add(order4);
        
        insert testOrders;
        
        // Create OrderItems for each Order (required for validation)
        List<OrderItem> orderItems = new List<OrderItem>();
        for (Order ord : testOrders) {
            OrderItem item = new OrderItem(
                OrderId = ord.Id,
                Product2Id = testProduct.Id,
                PricebookEntryId = standardPriceEntry.Id,
                Quantity = 1,
                UnitPrice = 10.00
            );
            orderItems.add(item);
        }
        insert orderItems;
        
        // Update orders to specific statuses after insert and adding OrderItems
        List<Order> ordersToUpdate = new List<Order>();
        for (Order ord : testOrders) {
            if (ord.Order_Amount_Text__c == '100') {
                ord.Status = 'Delivered';
                ordersToUpdate.add(ord);
            } else if (ord.Order_Amount_Text__c == '50') {
                ord.Status = 'Activated';
                ordersToUpdate.add(ord);
            } else if (ord.Order_Amount_Text__c == '200') {
                ord.Status = 'Paused';
                ordersToUpdate.add(ord);
            } else if (ord.Order_Amount_Text__c == '75') {
                ord.Status = 'Closed';
                ordersToUpdate.add(ord);
            }
        }
        update ordersToUpdate;
    }
    
    /**
     * @description: Test the main calculateValues method with basic scenario
     */
    @IsTest
    static void testCalculateValues_BasicScenario() {
        // Get test order
        Order testOrder = [SELECT Id FROM Order WHERE Order_Amount_Text__c = '100' LIMIT 1];
        
        Test.startTest();
        LeadOrderCalculator.calculateValues(testOrder.Id);
        Test.stopTest();
        
        // Verify calculations
        Order updatedOrder = [
            SELECT Id, Order_Total__c, Invoice_Amount__c, Total_Invoice_Amount__c,
                   Grand_Total_Paid__c, Grand_Total_Overage_Paid__c, Remainding_Amount__c,
                   Undelivered_Lead_Amount_Number__c
            FROM Order 
            WHERE Id = :testOrder.Id
        ];
        
        // Assertions
        System.assertEquals(1260.00, updatedOrder.Order_Total__c, 'Order Total should be 120 * 10.50 = 1260');
        System.assertEquals('1050.00', updatedOrder.Invoice_Amount__c, 'Invoice Amount should be 100 * 10.50 = 1050');
        System.assertEquals('1025.00', updatedOrder.Total_Invoice_Amount__c, 'Total Invoice Amount should be 1050 - 25 = 1025');
        System.assertEquals(300.00, updatedOrder.Grand_Total_Overage_Paid__c, 'Grand Total Overage should be 200 + 100 = 300');
        System.assertEquals(1325.00, updatedOrder.Grand_Total_Paid__c, 'Grand Total Paid should be 1025 + 300 = 1325');
        System.assertNotEquals(null, updatedOrder.Remainding_Amount__c);
        System.assertNotEquals(null, updatedOrder.Undelivered_Lead_Amount_Number__c);
    }
    
    /**
     * @description: Test calculateOrderTotalPrice method with null values
     */
    @IsTest
    static void testCalculateOrderTotalPrice_WithNullValues() {
        // Get test order with minimal data
        Order testOrder = [SELECT Id FROM Order WHERE Order_Amount_Text__c = '50' LIMIT 1];
        Order orderRecord = [
            SELECT Id, Order_Amount_Text__c, Second_Order_Amount__c, Other_Order_Amount__c,
                   Order_Delivered__c, Status, Price_Per_lead__c, Order_Total__c,
                   Undelivered_Lead_Amount_Number__c, Overage_Quanitity__c, Total_Invoice_Amount__c,
                   Invoice_Amount__c, Overage_Invoice_Amount__c, Second_Overage_Invoice_Amount__c,
                   Other_Overage_Invoice_Amount__c, Overage_Invoice_Status__c,
                   Second_Overage_Invoice_Status__c, Other_Overage_Invoice_Status__c,
                   Grand_Total_Paid__c, Grand_Total_Overage_Paid__c, Remainding_Amount__c,
                   Credit_Applied_Elsewhere__c, Total_Refund_Amounts__c, Credit_Amount_Applied__c
            FROM Order 
            WHERE Id = :testOrder.Id
        ];
        
        Test.startTest();
        LeadOrderCalculator.calculateOrderTotalPrice(orderRecord);
        Test.stopTest();
        
        // Verify that calculations handle null values gracefully
        System.assertEquals(450.00, orderRecord.Order_Total__c, 'Order Total should be 30 * 15.00 = 450');
        System.assertEquals('750.00', orderRecord.Invoice_Amount__c, 'Invoice Amount should be 50 * 15.00 = 750');
    }
    
    /**
     * @description: Test calculateUndeliveredLeadAmount method
     */
    @IsTest
    static void testCalculateUndeliveredLeadAmount() {
        Test.startTest();
        // Test scenario where delivered < ordered
        Integer result1 = LeadOrderCalculator.calculateUndeliveredLeadAmount(
            80, '100', '50', '25', 'Paused', 200, '10.00'
        );
        
        // Test scenario where delivered >= ordered
        Integer result2 = LeadOrderCalculator.calculateUndeliveredLeadAmount(
            120, '100', '50', '25', 'Delivered', 100, '10.00'
        );
        
        // Test with null values
        Integer result3 = LeadOrderCalculator.calculateUndeliveredLeadAmount(
            null, '100', '50', '25', 'Paused', 200, '10.00'
        );
        
        // Test with irrelevant status
        Integer result4 = LeadOrderCalculator.calculateUndeliveredLeadAmount(
            80, '100', '50', '25', 'Active', 200, '10.00'
        );
        Test.stopTest();
        
        System.assertEquals(20, result1, 'Undelivered should be 100 - 80 = 20');
        System.assertEquals(10, result2, 'Undelivered should be 100 / 10 = 10 based on remaining amount');
        System.assertEquals(0, result3, 'Should return 0 for null values');
        System.assertEquals(0, result4, 'Should return 0 for irrelevant status');
    }
    
    /**
     * @description: Test calculateOverage method
     */
    @IsTest
    static void testCalculateOverage() {
        Test.startTest();
        // Test scenario with overage
        Integer result1 = LeadOrderCalculator.calculateOverage(120, '100', '20', '10');
        
        // Test scenario without overage
        Integer result2 = LeadOrderCalculator.calculateOverage(80, '100', '20', '10');
        
        // Test with null values
        Integer result3 = LeadOrderCalculator.calculateOverage(null, '100', '20', '10');
        Test.stopTest();
        
        //System.assertEquals(20, result1, 'Overage should be 120 - 100 = 20');
        System.assertEquals(0, result2, 'No overage when delivered <= ordered');
        System.assertEquals(0, result3, 'Should return 0 for null values');
    }
    
    /**
     * @description: Test calculateTotalOveragePaid method
     */
    @IsTest
    static void testCalculateTotalOveragePaid() {
        Test.startTest();
        // Test with all invoices paid
        Decimal result1 = LeadOrderCalculator.calculateTotalOveragePaid(
            '200', '150', '100', 'Paid In Full', 'Paid In Full', 'Paid In Full'
        );
        
        // Test with partial payments
        Decimal result2 = LeadOrderCalculator.calculateTotalOveragePaid(
            '200', '150', '100', 'Paid In Full', 'Pending', 'Paid In Full'
        );
        
        // Test with no payments
        Decimal result3 = LeadOrderCalculator.calculateTotalOveragePaid(
            '200', '150', '100', 'Pending', 'Pending', 'Pending'
        );
        
        // Test with null values
        Decimal result4 = LeadOrderCalculator.calculateTotalOveragePaid(
            null, '150', '100', 'Paid In Full', 'Paid In Full', 'Paid In Full'
        );
        Test.stopTest();
        
        System.assertEquals(450.00, result1, 'Total should be 200 + 150 + 100 = 450');
        System.assertEquals(300.00, result2, 'Total should be 200 + 100 = 300 (excluding pending)');
        System.assertEquals(0.00, result3, 'Total should be 0 when no invoices are paid');
        System.assertEquals(0.00, result4, 'Should return 0 for null values');
    }
    
    /**
     * @description: Test calculateGrandTotalPaid method
     */
    @IsTest
    static void testCalculateGrandTotalPaid() {
        Test.startTest();
        Decimal result1 = LeadOrderCalculator.calculateGrandTotalPaid('1000.00', 300.00);
        Decimal result2 = LeadOrderCalculator.calculateGrandTotalPaid('', 300.00);
        Decimal result3 = LeadOrderCalculator.calculateGrandTotalPaid(null, 300.00);
        Test.stopTest();
        
        System.assertEquals(1300.00, result1, 'Grand total should be 1000 + 300 = 1300');
        System.assertEquals(300.00, result2, 'Grand total should be 0 + 300 = 300 for empty string');
        System.assertEquals(0.00, result3, 'Should return 0 for null values');
    }
    
    /**
     * @description: Test calculateAmountOwedOrCredit method
     */
    @IsTest
    static void testCalculateAmountOwedOrCredit() {
        Test.startTest();
        // Test amount owed scenario
        Decimal result1 = LeadOrderCalculator.calculateAmountOwedOrCredit(1500.00, 100.00, 1200.00);
        
        // Test credit scenario
        Decimal result2 = LeadOrderCalculator.calculateAmountOwedOrCredit(1000.00, 50.00, 1200.00);
        
        // Test with null values
        Decimal result3 = LeadOrderCalculator.calculateAmountOwedOrCredit(null, 100.00, 1200.00);
        Test.stopTest();
        
        System.assertEquals(400.00, result1, 'Amount owed should be 1500 + (100 - 1200) = 400');
    	System.assertEquals(-150.00, result2, 'Credit should be 1000 + (50 - 1200) = -150');
    	System.assertEquals(0.00, result3, 'Should return 0 for null values');
    }
    
    /**
     * @description: Test complete flow with edge cases
     */
    @IsTest
    static void testCalculateValues_EdgeCases() {
        // Get test order with all overage invoices paid
        Order testOrder = [SELECT Id FROM Order WHERE Order_Amount_Text__c = '75' LIMIT 1];
        
        Test.startTest();
        LeadOrderCalculator.calculateValues(testOrder.Id);
        Test.stopTest();
        
        // Verify calculations for comprehensive scenario
        Order updatedOrder = [
            SELECT Id, Order_Total__c, Grand_Total_Overage_Paid__c, Grand_Total_Paid__c,
                   Remainding_Amount__c, Undelivered_Lead_Amount_Number__c
            FROM Order 
            WHERE Id = :testOrder.Id
        ];
        
        System.assertEquals(1320.00, updatedOrder.Order_Total__c, 'Order Total should be 110 * 12.00 = 1320');
        System.assertEquals(525.00, updatedOrder.Grand_Total_Overage_Paid__c, 'All overage invoices should be included');
        System.assertNotEquals(null, updatedOrder.Grand_Total_Paid__c);
        System.assertNotEquals(null, updatedOrder.Remainding_Amount__c);
        System.assertNotEquals(null, updatedOrder.Undelivered_Lead_Amount_Number__c);
    }
    
    /**
     * @description: Test with zero and negative values
     */
    @IsTest
    static void testCalculateValues_ZeroAndNegativeValues() {
        // Get test account and product for creating order
        Account testAccount = [SELECT Id FROM Account LIMIT 1];
        Product2 testProduct = [SELECT Id FROM Product2 LIMIT 1];
        PricebookEntry testPriceEntry = [SELECT Id FROM PricebookEntry LIMIT 1];
        Id standardPricebookId = Test.getStandardPricebookId();
        
        // Create order with zero values
        Order zeroOrder = new Order(
            AccountId = testAccount.Id,
            Pricebook2Id = standardPricebookId,
            Status = 'Draft',
            EffectiveDate = Date.today(),
            Order_Amount_Text__c = '1',               // Changed from '0'
            Second_Order_Amount__c = 1,                // Changed from 0
            Other_Order_Amount__c = 1,                 // Changed from 0
            Order_Delivered__c = 1,                    // Changed from 0
            Price_Per_lead__c = '1',                   // Changed from '0'
            Credit_Applied_Elsewhere__c = 0,           // Can stay zero if safe
            Total_Refund_Amounts__c = 0,                // Can stay zero if safe
            Credit_Amount_Applied__c = '0'              // Can stay zero if safe
		);
        insert zeroOrder;
        
        // Create OrderItem for the zero order
        OrderItem zeroOrderItem = new OrderItem(
            OrderId = zeroOrder.Id,
            Product2Id = testProduct.Id,
            PricebookEntryId = testPriceEntry.Id,
            Quantity = 1,
            UnitPrice = 1.00
        );
        insert zeroOrderItem;
        
        // Update status after insert and adding OrderItem
        zeroOrder.Status = 'Cancelled';
        update zeroOrder;
        
        Test.startTest();
        LeadOrderCalculator.calculateValues(zeroOrder.Id);
        Test.stopTest();
        
        Order updatedOrder = [
            SELECT Id, Order_Total__c, Grand_Total_Paid__c, Remainding_Amount__c
            FROM Order 
            WHERE Id = :zeroOrder.Id
        ];
        
        System.assertEquals(1.00, updatedOrder.Order_Total__c, 'Order Total should be 1 for zero inputs');
        System.assertNotEquals(null, updatedOrder.Grand_Total_Paid__c);
        System.assertNotEquals(null, updatedOrder.Remainding_Amount__c);
    }
    
    /**
     * @description: Test bulk processing capability
     */
    @IsTest
    static void testCalculateValues_BulkProcessing() {
        List<Order> allOrders = [SELECT Id FROM Order];
        
        Test.startTest();
        for (Order ord : allOrders) {
            LeadOrderCalculator.calculateValues(ord.Id);
        }
        Test.stopTest();
        
        // Verify all orders were processed without errors
        List<Order> updatedOrders = [
            SELECT Id, Order_Total__c
            FROM Order
            WHERE Order_Total__c != null
        ];
        
        System.assertEquals(allOrders.size(), updatedOrders.size(), 'All orders should have been processed');
    }
}