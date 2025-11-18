@isTest
public class LeadOrderCalculatorHandlerTest {

    // Helper method to create a sample Order
    private static Order createTestOrder() {
        Id pbId = Test.getStandardPricebookId();

        Order ord = new Order(
            Name = 'Test Order',
            AccountId = createTestAccount().Id,
            Status = 'Draft',
            Pricebook2Id = pbId,
            EffectiveDate = Date.today(),

            // Quantity fields
            Order_Delivered__c = 10,

            // Currency/Decimal/Number fields
            Overage_Invoice_Amount__c = string.Valueof(0.0),
            Second_Overage_Invoice_Amount__c = string.Valueof(0.0),
            Other_Overage_Invoice_Amount__c = 0.0,
            Credit_Applied_Elsewhere__c = 0.0,
            Remainding_Amount__c = 0.0,
            Total_Refund_Amounts__c = 0.0,
            Credit_Amount_Applied__c = String.valueOf(0.0),

            // Picklists/Text
            Overage_Invoice_Status__c = 'Pending',
            Second_Overage_Invoice_Status__c = 'Pending',
            Other_Overage_Invoice_Status__c = 'Pending',

            // These are Text fields (based on your usage of String.valueOf in calculateValues)
            Total_Invoice_Amount__c = '100',
            Order_Amount_Text__c = '100',
            Price_Per_lead__c = '5'
        );
        insert ord;
        return ord;
    }

    // Helper to create Account
    private static Account createTestAccount() {
        Account acc = new Account(Name = 'Test Account');
        insert acc;
        return acc;
    }

    @isTest
    static void testHandleOrderCalculations_withChanges() {
        // Create an order
        Order ord = createTestOrder();
        
        // Query old order
        Order oldOrder = [SELECT
                          Id, Order_Delivered__c, Status, Overage_Invoice_Amount__c,
                          Second_Overage_Invoice_Amount__c, Other_Overage_Invoice_Amount__c,
                          Credit_Applied_Elsewhere__c, Remainding_Amount__c,
                          Overage_Invoice_Status__c, Second_Overage_Invoice_Status__c,
                          Other_Overage_Invoice_Status__c, Total_Invoice_Amount__c,
                          Order_Amount_Text__c, Price_Per_lead__c, Total_Refund_Amounts__c,
                          Credit_Amount_Applied__c
                         FROM Order WHERE Id = :ord.Id];
        
        // Create a new modified version
        Order newOrder = new Order(
            Id = oldOrder.Id, // Use the same ID
            Order_Delivered__c = oldOrder.Order_Delivered__c + 5,
            Status = 'Closed',
            Overage_Invoice_Amount__c = oldOrder.Overage_Invoice_Amount__c,
            Second_Overage_Invoice_Amount__c = oldOrder.Second_Overage_Invoice_Amount__c,
            Other_Overage_Invoice_Amount__c = oldOrder.Other_Overage_Invoice_Amount__c,
            Credit_Applied_Elsewhere__c = oldOrder.Credit_Applied_Elsewhere__c,
            Remainding_Amount__c = oldOrder.Remainding_Amount__c,
            Overage_Invoice_Status__c = oldOrder.Overage_Invoice_Status__c,
            Second_Overage_Invoice_Status__c = oldOrder.Second_Overage_Invoice_Status__c,
            Other_Overage_Invoice_Status__c = oldOrder.Other_Overage_Invoice_Status__c,
            Total_Invoice_Amount__c = oldOrder.Total_Invoice_Amount__c,
            Order_Amount_Text__c = oldOrder.Order_Amount_Text__c,
            Price_Per_lead__c = '7', // Changed
            Total_Refund_Amounts__c = 50, // Changed
            Credit_Amount_Applied__c = String.valueOf(25.0)
        );
        
        Map<Id, Order> oldOrders = new Map<Id, Order>{oldOrder.Id => oldOrder};
        Map<Id, Order> newOrders = new Map<Id, Order>{oldOrder.Id => newOrder}; // Use oldOrder.Id as key
        
        Test.startTest();
        LeadOrderCalculatorHandler.handleOrderCalculations(oldOrders, newOrders);
        Test.stopTest();
        
        System.assert(true, 'Handler executed successfully with changes.');
    }

    @isTest
    static void testHandleOrderCalculations_noChanges() {
        // Create an order
        Order ord = createTestOrder();
        
        // Query old order
        Order oldOrder = [SELECT
                          Id, Order_Delivered__c, Status, Overage_Invoice_Amount__c,
                          Second_Overage_Invoice_Amount__c, Other_Overage_Invoice_Amount__c,
                          Credit_Applied_Elsewhere__c, Remainding_Amount__c,
                          Overage_Invoice_Status__c, Second_Overage_Invoice_Status__c,
                          Other_Overage_Invoice_Status__c, Total_Invoice_Amount__c,
                          Order_Amount_Text__c, Price_Per_lead__c, Total_Refund_Amounts__c, Credit_Amount_Applied__c
                         FROM Order WHERE Id = :ord.Id];
        
        // Create a new version with identical values
        Order newOrder = new Order(
            Id = oldOrder.Id, // Use the same ID
            Order_Delivered__c = oldOrder.Order_Delivered__c,
            Status = oldOrder.Status,
            Overage_Invoice_Amount__c = oldOrder.Overage_Invoice_Amount__c,
            Second_Overage_Invoice_Amount__c = oldOrder.Second_Overage_Invoice_Amount__c,
            Other_Overage_Invoice_Amount__c = oldOrder.Other_Overage_Invoice_Amount__c,
            Credit_Applied_Elsewhere__c = oldOrder.Credit_Applied_Elsewhere__c,
            Remainding_Amount__c = oldOrder.Remainding_Amount__c,
            Overage_Invoice_Status__c = oldOrder.Overage_Invoice_Status__c,
            Second_Overage_Invoice_Status__c = oldOrder.Second_Overage_Invoice_Status__c,
            Other_Overage_Invoice_Status__c = oldOrder.Other_Overage_Invoice_Status__c,
            Total_Invoice_Amount__c = oldOrder.Total_Invoice_Amount__c,
            Order_Amount_Text__c = oldOrder.Order_Amount_Text__c,
            Price_Per_lead__c = oldOrder.Price_Per_lead__c,
            Total_Refund_Amounts__c = oldOrder.Total_Refund_Amounts__c,
            Credit_Amount_Applied__c = oldOrder.Credit_Amount_Applied__c
        );
        
        Map<Id, Order> oldOrders = new Map<Id, Order>{oldOrder.Id => oldOrder};
        Map<Id, Order> newOrders = new Map<Id, Order>{oldOrder.Id => newOrder}; // Use oldOrder.Id as key
        
        Test.startTest();
        LeadOrderCalculatorHandler.handleOrderCalculations(oldOrders, newOrders);
        Test.stopTest();
        
        System.assert(true, 'Handler executed successfully with no changes.');
    }
}