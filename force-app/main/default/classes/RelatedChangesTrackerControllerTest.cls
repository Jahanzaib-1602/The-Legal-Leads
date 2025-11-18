@IsTest
public class RelatedChangesTrackerControllerTest {
    
    // @TestSetup
    // static void makeData(){
	// 	Lead leadRec1 = new Lead(
    //         FirstName = 'John',
    //         LastName = 'Doe',
    //         Company = 'Test Company',
    //         Email = 'test1@test.com',
    //         Phone = '1234567890',
    //         Birth_Date__c = '01/01/1800'
    //     );
    //     insert leadRec1;
        
        
        
        
        
    // }
    @isTest
    public static void setNullId(){

        List<RelatedChangesTrackerController.ClientsTableChangesWrapper> result = RelatedChangesTrackerController.getListOfTrackingChanges(null);

        System.assertEquals(null, result);
    }

    @isTest
    public static void setGoodLeadId(){
        Lead leadRec = new Lead(
            FirstName = 'John',
            LastName = 'Doe',
            Company = 'Test Company',
            Email = 'test@test.com',
            Phone = '1234567890',
            Birth_Date__c = '01/01/1800'
        );
        insert leadRec;
        
        Account acc1 = new Account();
        acc1.Name = 'Name1';
        insert acc1;
        Client__c clientRec1 = new Client__c(
            First_Name__c = 'John',
            Last_Name__c = 'Doe',
            Firm2__c = acc1.Id,
            Email__c = 'test1@test.com',
            Phone__c = '1234567890',
            Birth_Date__c = '01/01/1800',
            Retain_Date__c = Date.today()
        );
        insert clientRec1;
        Lead lead = [SELECT Id FROM Lead LIMIT 1];
        Client__c client = [SELECT Id FROM Client__c LIMIT 1];
		//Test.startTest();
        List<RelatedChangesTrackerController.ClientsTableChangesWrapper> result = RelatedChangesTrackerController.getListOfTrackingChanges(lead.Id);
		//Test.stopTest();
        System.assertEquals(result.size()>0, true);
    }

    @isTest
    public static void setGoodClientId(){

        // Account acc = new Account();
        // acc.Name = 'Name';
        // insert acc;

        // Client__c clientRec = new Client__c(
        //     First_Name__c = 'John',
        //     Last_Name__c = 'Doe',
        //     Name = 'Test',
        //     Firm2__c = acc.Id,
        //     Email__c = 'test@test.com',
        //     Phone__c = '1234567890',
        //     Birth_Date__c = '01/01/1800',
        //     Retain_Date__c = Date.today()
        // );
        // insert clientRec;

        // Account acc1 = new Account();
        // acc1.Name = 'Name1';
        // insert acc1;
        // Client__c clientRec1 = new Client__c(
        //     Name = 'Test',
        //     First_Name__c = 'John',
        //     Last_Name__c = 'Doe',
        //     Firm2__c = acc1.Id,
        //     Email__c = 'test1@test.com',
        //     Phone__c = '1234567890',
        //     Birth_Date__c = '01/01/1800',
        //     Retain_Date__c = Date.today()
        // );
        Lead leadRec1 = new Lead(
            FirstName = 'John',
            LastName = 'Doe',
            Email = 'jo1hndoe@example.com',
            Phone = '1234567890',
            Company = 'Test',
            Birth_Date__c = '01/01/1800'
        );
        insert leadRec1;
        Client__c clientRec1 = new Client__c(
            First_Name__c = 'John',
            Last_Name__c = 'Doe',
            Email__c = 'johndoe@example.com',
            Phone__c = '1234567890',
            Birth_Date__c = '01/01/1800'
        );
        insert clientRec1;
        Client__c clientRec2 = new Client__c(
            First_Name__c = 'John',
            Last_Name__c = 'Doe',
            Email__c = 'j1ohndoe@example.com',
            Phone__c = '1234567890',
            Birth_Date__c = '01/01/1800'
        );
        insert clientRec2;



        Client__c client = [SELECT Id FROM Client__c LIMIT 1];

        // Test.startTest();
        List<RelatedChangesTrackerController.ClientsTableChangesWrapper> result = RelatedChangesTrackerController.getListOfTrackingChanges(client.Id);
		// Test.stopTest();
        System.assertEquals(result.size()>0, true);
        /*System.assertEquals(1, result.size());
        System.assertEquals(client.Id, result[0].clientId);*/
    }

}