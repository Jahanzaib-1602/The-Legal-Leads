@isTest
public class LeadFirmConvertControllerTest
{
	@isTest
    public static void firmLeadConvert()
    {
        Firms_Leads__c flRecord = new Firms_Leads__c(Name = 'Test Firm-Lead');
        flRecord.isConverted__c = false;
        insert flRecord;
        
        Test.startTest();
        LeadFirmConvertButtonController.createAccount(flRecord.Id);
		Test.stopTest();
        
        
      /*  flRecord.isConverted__c = true;
        update flRecord;
        List<String> emails=new list<String>();
        emails.add('test@test.com');
        Email_Logger.LogError('test', 'test', emails);
        LeadFirmConvertButtonController.createAccount(flRecord.Id);
        Test.stopTest(); */
    }
}