@isTest
public class LeadDetailExtensionTest {
    @isTest(SeeAlldata=True)
    static void testLeadExtension() {
        Account ac = new Account(
        Name = 'TEST FIRM'
        );
        insert ac;
        Order order = new Order(
        Name = 'TEST',
            AccountId = ac.id,
            EffectiveDate = Datetime.now().dateGMT(),
            Status = 'Draft'
            
        );
        insert order;
        Lead l = new Lead(
        FirstName = 'John',
            LastName = 'Doe',
            first_name__c = 'John',
            last_name__c = 'Doe',
            Phone = '1234567890',
            Email = 'test@example.com',
            Company = 'PLM',
            Vendor__c = ac.id,
            Vendor_Lead_Order__c = order.id,
            Calling_for_yourself_or_someone_else__c = 'Myself',
            LP_Verification_ID__c = 'TEST'
        );
        insert l;
        
        PageReference pageRef = Page.partnerLeadVF;
        Test.setCurrentPage(pageRef);
     pageRef.getParameters().put('Id', String.valueOf(l.Id));
         ApexPages.StandardController sc = new ApexPages.StandardController(l);
        LeadDetailExtension lde = new LeadDetailExtension(sc); 
    }
}