@isTest
public class ClosedCaseStatusHandlerTest {

    @isTest
    static void testClosedCaseStatusHandler() {
        // Create a test user
        Date d = Date.today();
        String dt = d.format();
        User testUser = new User(
            FirstName = 'Test',
            LastName = 'User',
            Email = 'testtestuser@example.com',
            Username = dt+'@thelegalleads.com',
            Alias = 'tuser',
            TimeZoneSidKey = 'GMT',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            ProfileId = UserInfo.getProfileId(),
            LanguageLocaleKey = 'en_US'
        );
        insert testUser;

        // Create a test case
        Case testCase = new Case(
            Subject = 'Test Case',
            Status = 'New',
            OwnerId = testUser.Id,
            Reason__c = 'RECONNECT REQUESTS'
        );
        insert testCase;

        // Set up the trigger context
        testCase.Status = 'Closed';
        
        Test.startTest();
        	update testCase;
        Test.stopTest();

        // Perform assertions based on the expected behavior of your handler
        // For example, check if notifications were sent correctly
        // You may need to query the Notification records created in the handler and assert their values
        // Add assertions here
    }
    
}