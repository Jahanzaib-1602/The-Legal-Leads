@IsTest
public  class RelatedClientsHistoricalTrackContrlTest {
    
    @TestSetup
    static void makeData(){

        Lead leadRec = new Lead(
            FirstName = 'John',
            LastName = 'Doe',
            Company = 'Test Company',
            Email = 'test@test.com',
            Phone = '1234567890'
        );
        insert leadRec;
        
        Client__c clientRec = new Client__c(
            First_Name__c = 'John',
            Last_Name__c = 'Doe',
            Email__c = 'test@test.com',
            Phone__c = '1234567890'
        );
        insert clientRec;
        
        Client_Historical_Tracking__c chtRec = new Client_Historical_Tracking__c(
            Client__c = clientRec.Id,
            Field__c = 'Test Field',
            Old_Value__c = 'Old Value',
            New_Value__c = 'New Value',
            Date_of_Change__c = System.today()
        );
        insert chtRec;
    }
    @isTest
    static void setNullId(){

        List<RelatedClientsHistoricalTrackController.ClientHistoricalTrackingWrapper> result = RelatedClientsHistoricalTrackController.getClientsHistoricalTracking(null);

        System.assertEquals(0, result.size());
    }

    @isTest
    static void setGoodLeadId(){

        Lead lead = [SELECT Id FROM Lead LIMIT 1];
        Client__c client = [SELECT Id FROM Client__c LIMIT 1];
        Client_Historical_Tracking__c cht = [SELECT Id FROM Client_Historical_Tracking__c LIMIT 1];

        List<RelatedClientsHistoricalTrackController.ClientHistoricalTrackingWrapper> result = RelatedClientsHistoricalTrackController.getClientsHistoricalTracking(lead.Id);

        System.assertEquals(1, result.size());
        System.assertEquals(cht.Id, result[0].id);
        System.assertEquals(client.Id, result[0].clientId);
    }

    @isTest
    static void setGoodClientId(){

        Client__c client = [SELECT Id FROM Client__c LIMIT 1];
        Client_Historical_Tracking__c cht = [SELECT Id FROM Client_Historical_Tracking__c LIMIT 1];

        List<RelatedClientsHistoricalTrackController.ClientHistoricalTrackingWrapper> result = RelatedClientsHistoricalTrackController.getClientsHistoricalTracking(client.Id);

        System.assertEquals(1, result.size());
        System.assertEquals(cht.Id, result[0].id);
        System.assertEquals(client.Id, result[0].clientId);
    }

}