@isTest
public class PLMDisclaimerControllerTest {
    @isTest
    public static void testCase1()
    {
        Lead leadRecord1 = new Lead();
        leadRecord1.Company = 'Test Company';
        leadRecord1.LastName = 'TestLead';
        leadRecord1.Phone = '17485075243';
        leadRecord1.MobilePhone='(409) 998-1821';
        insert leadRecord1;
        Test.startTest();
        PLMDisclaimerController.getLeadPMLdata(leadRecord1.id);
        Test.stopTest();
    }
    @isTest
    public static void testCase2()
    {
        Lead leadRecord1 = new Lead();
        leadRecord1.Company = 'Test Company';
        leadRecord1.LastName = 'TestLead';
        leadRecord1.PLM_Disclaimer__c='11212121212';
        // leadRecord1.Phone = '17485075243';
        //   leadRecord1.MobilePhone='(409) 998-1821';
        insert leadRecord1;
        Test.startTest();
        PLMDisclaimerController.getLeadPMLdata(leadRecord1.id);
        Test.stopTest();
    }
    @isTest
    public static void testCase3()
    {
        Lead leadRecord1 = new Lead();
        leadRecord1.Company = 'Test Company';
        leadRecord1.LastName = 'TestLead';
        leadRecord1.PLM_Disclaimer__c='11212121212';
        leadRecord1.Phone = '17485075243';
        leadRecord1.PLM_Disclaimer__c='LPhkpDMJxH9wGkGcaX6GBW';
        insert leadRecord1;
        Test.startTest();
        PLMDisclaimerController.getLeadPMLdata(leadRecord1.id);
        Test.stopTest();
    }
}