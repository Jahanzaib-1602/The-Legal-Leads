@isTest
public class AdwireCPAPIntakePDFTest {
    static testMethod void testTrigger() {
       
        Client__c clientRecord = new Client__c(Firm2__c = '0018a00001vzT7QAAU', campaign_type__c = 'CPAP');
        insert clientRecord;     
        
        Test.startTest();
        update clientRecord;
        Test.stopTest();
        
      
    }
}