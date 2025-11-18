@isTest
public class NewCaseHandlerTest {
    @isTest
    static void testNewCaseHandler() {
        User testUser = new User(
            FirstName = 'Test',
            LastName = 'User',
            Email = 'testtestuser@example.com',
            Username = 'testtestuser1@example.com',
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
        testCase.Status = 'New';
        
        Test.startTest();
        	update testCase;
        Test.stopTest();
    }
}