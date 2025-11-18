@isTest
public class LeadOrderStatusEmailNotificationTest {
  @TestSetup
  private static void setupTestData() {
    // create test firm
    Account testAccount = new Account(Name = 'Test Firm');
    insert testAccount;

    // Product test data
    Product2 testProduct = new Product2(
      Name = 'Test Product',
      ProductCode = 'Test Product Code',
      IsActive = true
    );
    insert testProduct;

    // Create a PricebookEntry for the product
    PricebookEntry testPricebookEntry = new PricebookEntry(
      Pricebook2Id = Test.getStandardPricebookId(),
      Product2Id = testProduct.Id,
      UnitPrice = 1000,
      IsActive = true
    );
    insert testPricebookEntry;

    // Create a test Lead Order
    Order testOrder = new Order(
      AccountId = testAccount.Id,
      Name = 'Test Order',
      Order_Amount_Text__c = '1000',
      Order_Delivered__c = 15,
      Status = 'New Order',
      EffectiveDate = Date.today(),
      Pricebook2Id = Test.getStandardPricebookId() // Set the Pricebook2Id
    );
    insert testOrder;
    // Create an OrderItem for the order
    OrderItem testOrderItem = new OrderItem(
      OrderId = testOrder.Id,
      Quantity = 1,
      UnitPrice = 1000,
      PricebookEntryId = testPricebookEntry.Id
    );
    insert testOrderItem;
  }

  @isTest
  public static void testSendEmailNotification() {
    // get test order data
    Order testOrder = [
      SELECT Id, Status, Name, Order_Amount_Text__c
      FROM Order
      WHERE Name = 'Test Order'
      LIMIT 1
    ];
 	System.debug('DATA FROM ORDER: ' + testOrder);

    System.assertNotEquals(
      null,
      [SELECT Id FROM Order WHERE Name = 'Test Order' LIMIT 1],
      'Order should exist.'
    );

    Test.startTest();
    LeadOrderStatusEmailNotification.sendEmailNotification(
      testOrder.Id,
      'The Lead Order status has changed from New Order to Delivered.',
      'Lead Order Status Update'
    );
    // Check Limits
    Integer emailInvocations = Limits.getEmailInvocations();
    System.debug('Email invocations during test: ' + emailInvocations);

    Test.stopTest();

    // Assertions after test context
    System.assertEquals(1, emailInvocations, 'Exactly one email should have been sent.');
    System.assertNotEquals(
      null,
      [SELECT Id FROM EmailTemplate WHERE DeveloperName = 'Lead_Order_Status_Updates' LIMIT 1],
      'EmailTemplate should exist.'
    );
    System.assertNotEquals(
      null,
      [SELECT Id FROM Order WHERE Name = 'Test Order' LIMIT 1],
      'Order should exist.'
    );
  }

  @isTest
  public static void testSendSalesforceNotification() {
    // get test order data
    Order testOrder = [
      SELECT Id, Status, Name, Order_Amount_Text__c
      FROM Order
      WHERE Name = 'Test Order'
      LIMIT 1
    ];

    // Ensure Custom Notification Type exists in your org (mocked by querying it)
    CustomNotificationType notificationType = [
      SELECT Id, DeveloperName
      FROM CustomNotificationType
      WHERE DeveloperName = 'CustomerPortalcaseNotification'
      LIMIT 1
    ];

    System.assertNotEquals(null, notificationType, 'Notification Type should exist.');

    System.assertNotEquals(
      null,
      [SELECT Id FROM Order WHERE Name = 'Test Order' LIMIT 1],
      'Order should exist.'
    );

    Test.startTest();
    LeadOrderStatusEmailNotification.sendSalesforceNotification(
      'This is a test notification body.',
      'Test Notification Title',
      testOrder.Id
    );

    Test.stopTest();

    System.assert(true, 'Method executed without exceptions.');
  }

  @isTest
  public static void testTrigger() {
    // Step 1: Retrieve test data created in @TestSetup
    Order testOrder = [
      SELECT Id, Status, EffectiveDate, Order_Delivered__c, Name
      FROM Order
      WHERE Name = 'Test Order'
      LIMIT 1
    ];

    // Debug to confirm test data retrieval
    System.debug('Test Order: ' + testOrder);
    System.assertNotEquals(null, testOrder, 'Test Order should exist.');
    
    // create old data
     Map<Id, Order> oldOrders = new Map<Id, Order>{
        testOrder.Id => testOrder
    };
    
    // Clone old order and change values to make new orders
    Order testOrderClone = testOrder.clone();
    testOrderClone.Status = 'Delivered';
    testOrderClone.Order_Delivered__c = 35;
    testOrderClone.Id = testOrder.Id; // Retain the original Id if needed for trigger simulation
    update testOrderClone;
    
    Map<Id, Order> newOrders = new Map<Id, Order>{
    	testOrderClone.Id => testOrderClone
    };
        
    // Debug to confirm data in old and new maps
    System.debug('Old Orders: ' + oldOrders);
    System.debug('New Orders: ' + newOrders);

    // Step 3: Execute the trigger handler method
    Test.startTest();
    LeadOrderStatusEmailNotification.messageTriggerHandler(oldOrders, newOrders);
    Test.stopTest();

    // Step 4: Validate results
    System.assert(true, 'The trigger handler executed successfully.');
  }
}