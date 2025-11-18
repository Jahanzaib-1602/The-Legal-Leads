@isTest
public class CustomerPortalNotificationUpdateTest {
    @isTest
    static void testCustomerPortalNotificationUpdate() {
        User testUser = new User(
            FirstName = 'Test',
            LastName = 'User',
            Email = 'testtestuser@example.com',
            Username = 'testtestuser@example.com',
            Alias = 'tuser',
            TimeZoneSidKey = 'GMT',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            ProfileId = UserInfo.getProfileId(),
            LanguageLocaleKey = 'en_US'
        );
        insert testUser;

        // Set up the trigger context
        Client__c clientRecord = new Client__c();
        clientRecord.Last_Name__c = 'Test2';
        clientRecord.First_Name__c = 'Duplicate';
        clientRecord.Email__c = 'testclass1@gmail.com';
        clientRecord.Phone__c = '7778884523';
        clientRecord.Campaign_Type__c = 'Paraquat';
        clientRecord.Live_Transfer_Call_Status__c = 'Firm Unavailable for Transfer';
        insert clientRecord;

        List<Client__c> client = [select Id,Live_Transfer_Call_Status__c from Client__c where Last_Name__c = 'Test2' and First_Name__c = 'Duplicate' and Email__c = 'testclass1@gmail.com'];
        // Create a test case
        Case testCase = new Case(
            Subject = 'Test Case',
            Status = 'New',
            OwnerId = testUser.Id,
            Reason__c = 'RECONNECT REQUESTS',
            Lead_Name__c = client[0].Id
        );
        insert testCase;

        //  trigger the update
        client[0].Live_Transfer_Call_Status__c = 'Client Unavailable For Transfer';
        
        Test.startTest();
        update client[0];
        Test.stopTest();

    }
}