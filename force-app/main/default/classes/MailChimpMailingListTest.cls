@isTest
public class MailChimpMailingListTest {
    @isTest
    public static void optInTest()
    {
        Lead inTest1 = new Lead(Company	='AA Corporations', Email='testIn@gmail.com', Phone='1234313', FirstName='Testing1', LastName='Opt in Mail Chimp1', Add_To_Mailing_List__c='Mailing List Opt-In');
        insert inTest1;
        
        List<id> TestId1 = new List<Id>();
        TestId1.add(inTest1.Id);
        
        Lead inTest2 = new Lead(Company	='BB Corporations2', Email='', Phone='1234231213', FirstName='', LastName='Chimp2', Add_To_Mailing_List__c='Mailing List Opt-In');
        insert inTest2;
        
        List<id> TestId2 = new List<Id>();
        TestId2.add(inTest2.Id);
        
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MailChimpMailingListMock());
        MailChimpMailingList.optingMailchimp(TestId1);
        MailChimpMailingList.optingMailchimp(TestId2);
        test.stopTest();
    }
    
    @isTest
	public static void optOutTest()
    {
        Lead inTest1 = new Lead(Company	='AA Corporations', Email='testIn@gmail.com', Phone='1234313', FirstName='Testing1', LastName='Opt in Mail Chimp1', Add_To_Mailing_List__c='Mailing List Opt-Out');
        insert inTest1;
        
        List<id> TestId1 = new List<Id>();
        TestId1.add(inTest1.Id);
        
        Lead inTest2 = new Lead(Company	='BB Corporations2', Email='', Phone='1234231213', FirstName='', LastName='Chimp2', Add_To_Mailing_List__c='Mailing List Opt-Out');
        insert inTest2;
        
        List<id> TestId2 = new List<Id>();
        TestId2.add(inTest2.Id);
        
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MailChimpMailingListMock());
        MailChimpMailingList.optingMailchimp(TestId1);
        MailChimpMailingList.optingMailchimp(TestId2);
        test.stopTest();
    }
    
    @isTest
	public static void optOutExceptionTest()
    {
        Lead inTest1 = new Lead(Company	='AA Corporations', Email='testIn@gmail.com', Phone='1234313', FirstName='Testing1', LastName='Opt in Mail Chimp1', Add_To_Mailing_List__c='Mailing List Opt-Out');
        insert inTest1;
        
        List<id> TestId1 = new List<Id>();
        TestId1.add(inTest1.Id);
        
        Lead inTest2 = new Lead(Company	='BB Corporations2', Email='', Phone='1234231213', FirstName='', LastName='Chimp2', Add_To_Mailing_List__c='Mailing List Opt-Out');
        insert inTest2;
        
        List<id> TestId2 = new List<Id>();
        TestId2.add(inTest2.Id);
        
        Test.startTest();
        MailChimpMailingList.optingMailchimp(TestId1);
        MailChimpMailingList.optingMailchimp(TestId2);
        test.stopTest();
    }
    
    
    
}