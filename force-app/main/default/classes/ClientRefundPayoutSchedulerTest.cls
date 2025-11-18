@isTest
public class ClientRefundPayoutSchedulerTest {

    @isTest
    static void testRunMethod() {
        // Create a test Account or Firm (whatever your Order requires)
        Account testFirm = new Account(Name = 'Test Firm');
        insert testFirm;

        // Calculate the current payout Friday date same as scheduler logic
        Date today = Date.today();
        DateTime dtToday = DateTime.newInstance(today.year(), today.month(), today.day());
        Integer isoDayOfWeek = Integer.valueOf(dtToday.format('u')); // ISO Monday=1, Sunday=7
        Integer apexDayOfWeekToday = (isoDayOfWeek == 7) ? 1 : isoDayOfWeek + 1;
        Integer targetDayOfWeek = 6; // Friday (Apex)
        Integer daysToAdd = Math.mod(targetDayOfWeek - apexDayOfWeekToday + 7, 7);
        Date currentPayoutFriday = today.addDays(daysToAdd);

        // Insert required Order with mandatory fields
        Order testOrder = new Order(
            Name = 'Test Order',
            Status = 'Draft',
            AccountId = testFirm.Id,
            EffectiveDate = today
        );
        insert testOrder;

        // Insert a client with Refund_Deduction_Effective_Date__c exactly matching payout Friday
        Client__c client = new Client__c(
            Name = 'Test Client',
            Vendor_Lead_Status__c = 'pending refund',
            Refund_Deduction_Effective_Date__c = currentPayoutFriday,
            Refund_Applied_to_Payout__c = false,
            Lead_Order__c = testOrder.Id
        );
        insert client;

        // Run the scheduler method that launches the batch for current payout Friday
        List<String> dummyInput = new List<String>{'run'};
        Test.startTest();
        ClientRefundPayoutScheduler.run(dummyInput);
        Test.stopTest();

        // Query the updated client and assert the refund has been applied
        Client__c updatedClient = [SELECT Vendor_Lead_Status__c, Refund_Date__c, Refund_Applied_to_Payout__c
                                  FROM Client__c WHERE Id = :client.Id];

        System.assertEquals('Refunded', updatedClient.Vendor_Lead_Status__c, 'Vendor Lead Status should be Refunded');
        System.assertEquals(currentPayoutFriday, updatedClient.Refund_Date__c, 'Refund Date should match payout Friday');
        System.assertEquals(true, updatedClient.Refund_Applied_to_Payout__c, 'Refund Applied flag should be true');
    }
}