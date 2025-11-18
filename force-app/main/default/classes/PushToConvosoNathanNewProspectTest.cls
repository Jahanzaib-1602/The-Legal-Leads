@isTest
public class PushToConvosoNathanNewProspectTest {
    @isTest
    public static void ProspectAPI()
    {
        Lead testLead = new Lead(Company='Test Company', Email='test@gmail.com', Phone='4154442671', FirstName='Testing', LastName='Prospect API');
        insert testLead;
        List<id> TestId1 = new List<Id>();
        TestId1.add(testLead.Id);
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new ProspectPushToConvosoMock());
        PushToConvosoNathanNewProspect.ProspectPushToConvoso(TestId1);
        test.stopTest();
        
    }
    @isTest
    public static void ProspectAPI1()
    {
        Lead testLead = new Lead(Company='Test Company', Email='test@gmail.com', Phone='4154442671', FirstName='Testing', LastName='Prospect API');
        insert testLead;
        List<id> TestId1 = new List<Id>();
        TestId1.add(testLead.Id);
        Test.startTest();
        PushToConvosoNathanNewProspect.ProspectPushToConvoso(TestId1);
        test.stopTest();
        
    }
}