@isTest
public class FormatProspectTest {
	@isTest
    public static void case1()
    {
        Lead leadRecord = new Lead(Company = 'Test Company2', LastName = 'Test zLead2', When_last_exposed_used__c = '20240101',
                                   When_1st_exposed_used__c = '1800-01-01', Birth_Date__c = '01/1/1800', Date_Deceased__c = '');
        insert leadRecord;
        List<Id> idList = new List<Id>();
        idList.add(leadRecord.id);
        Test.startTest();
        
        FormatProspect.formatProspectFuture(idList[0]);
        Test.stopTest();
        Lead leadRecord1 = [SELECT Id, Birth_Date__c, When_1st_exposed_used__c, When_last_exposed_used__c, Date_Deceased__c FROM Lead WHERE Id = :idList[0]];
        System.assertEquals('01/01/1800', leadRecord1.Birth_Date__c);
        System.assertEquals('01/01/1800', leadRecord1.When_1st_exposed_used__c);
        System.assertEquals('01/01/2024', leadRecord1.When_last_exposed_used__c);
        System.assertEquals(null, leadRecord1.Date_Deceased__c);
    }
    @isTest
    public static void case2()
    {
        Lead leadRecord = new Lead(Company = 'Test Company2', LastName = 'Test zLead2', When_last_exposed_used__c = '1/1/1800',
                                   When_1st_exposed_used__c = '01/01/1800', Birth_Date__c = '01/1/1800', Date_Deceased__c = '1/01/1800');
        insert leadRecord;
        List<Id> idList = new List<Id>();
        idList.add(leadRecord.id);
        Test.startTest();
        FormatProspect.formatProspect(idList);
        Test.stopTest();
        Lead leadRecord1 = [SELECT Id, Birth_Date__c, When_1st_exposed_used__c, When_last_exposed_used__c, Date_Deceased__c FROM Lead WHERE Id = :idList[0]];
        System.assertEquals('01/01/1800', leadRecord1.Birth_Date__c);
        System.assertEquals('01/01/1800', leadRecord1.When_1st_exposed_used__c);
        System.assertEquals('01/01/1800', leadRecord1.When_last_exposed_used__c);
        System.assertEquals('01/01/1800', leadRecord1.Date_Deceased__c);
    }
    @isTest
    public static void case3()
    {
        Lead leadRecord = new Lead(Company = 'Test Company2', LastName = 'Test zLead2', When_last_exposed_used__c = '01/01/1800',
                                   When_1st_exposed_used__c = '01/01/18000', Birth_Date__c = '01/1/1800', Date_Deceased__c = '01/01/1800');
        insert leadRecord;
        List<Id> idList = new List<Id>();
        idList.add(leadRecord.id);
        Test.startTest();
        
        FormatProspect.formatProspect(idList);
        Test.stopTest();
        Lead leadRecord1 = [SELECT Id, Birth_Date__c, When_1st_exposed_used__c, When_last_exposed_used__c, Date_Deceased__c FROM Lead WHERE Id = :idList[0]];
        System.assertEquals('01/01/1800', leadRecord1.Birth_Date__c);
        System.assertEquals('Invalid input', leadRecord1.When_1st_exposed_used__c);
        System.assertEquals('01/01/1800', leadRecord1.When_last_exposed_used__c);
        System.assertEquals('01/01/1800', leadRecord.Date_Deceased__c);
    }
}