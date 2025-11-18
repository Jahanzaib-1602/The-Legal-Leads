@isTest
public class FeedTriggerTest {  
	@isTest
    static void testFeedItemTrigger() {
        // Create a test user
        Date d = Date.today();
        String dt = d.format();
        User testUser = new User(
            FirstName = 'Test',
            LastName = 'User',
            Email = 'testtestuser@example.com',
            Username = dt+'@thelegalleads.com', // give date time stamp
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

        // Create a test feed item
        FeedItem testFeedItem = new FeedItem(
            ParentId = testCase.Id,
            Type = 'TextPost',
            Body = 'Test Feed Item'
        );
        
        Test.startTest();
        
        insert testFeedItem;
        
        Test.StopTest();

        
    }
    
    @isTest
    static void testFeedTaskTrigger() {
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
        
        // Create a test task
        Task testTask = new Task(
            Subject = 'Test Task',
            WhatId = testCase.Id
        );
        
        Test.startTest();
        
        	insert testTask;
        
        Test.StopTest();

        
    }
    
    @isTest
    static void testFeedEventTrigger() {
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
        
        // Create a test task
        Event testTask = new Event(
            Subject = 'Event Event',
            WhatId = testCase.Id,
            DurationInMinutes = 10,
            ActivityDateTime = DateTime.Now()
        );
        
        Test.startTest();
        
        	insert testTask;
        
        Test.StopTest();

        
    }
    
    @isTest
    static void testFeedCommentTrigger() {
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

        // Create a test task related to the case
        Task testTask = new Task(
            Subject = 'Test Task',
            WhatId = testCase.Id
        );
        insert testTask;
        
        // Create a test feed item
        FeedItem testFeedItem = new FeedItem(
            ParentId = testCase.Id,
            Type = 'TextPost',
            Body = 'Test Feed Item'
        );
        insert testFeedItem;

        // Create a test feed comment related to the case
        FeedComment testFeedCommentCase = new FeedComment(
            FeedItemId = testFeedItem.Id,
            CommentBody = 'Test Feed Comment on Case'
        );
        insert testFeedCommentCase;

        /*// Create a test feed comment related to the task
        FeedComment testFeedCommentTask = new FeedComment(
            RelatedRecordId  = testTask.Id,
            CommentBody = 'Test Feed Comment on Task'
        );
        insert testFeedCommentTask;*/
    }
}