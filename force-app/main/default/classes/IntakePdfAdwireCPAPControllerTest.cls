@isTest
public class IntakePdfAdwireCPAPControllerTest
{
    @isTest
    public static void testCase1()
    {
        Client__c newClient = new Client__c();
        newClient.Name = 'Test zClient';
        newClient.First_Visit__c = Datetime.now();
        newClient.Most_Recent_Visit__c = Datetime.now();
        newClient.Average_Time_Spent_Minutes__c = 60;
        newClient.First_Page_Visited__c = 'yes';
        newClient.Days_Visited__c = 10;
        
        insert newClient;
        
        List<Id> ids = new List<Id>();
        ids.add(newClient.Id);
        
        Test.startTest();
        PageReference tpageRef = Page.IntakePdfAdwireCPAP;
        Test.setCurrentPage(tpageRef);
        tpageRef.getParameters().put('id', ids[0]);
        IntakePdfAdwireCPAPController controller = new IntakePdfAdwireCPAPController();
        Test.stopTest();
        
    }
    
    @isTest
    public static void testCase2()
    {
        Client__c newClient = new Client__c();
        newClient.Name = '';
        newClient.First_Visit__c = Datetime.now();
        newClient.Most_Recent_Visit__c = Datetime.now();
        newClient.Average_Time_Spent_Minutes__c = 60;
        newClient.First_Page_Visited__c = 'yes';
        newClient.Days_Visited__c = 10;
        
        insert newClient;
        
        List<Id> ids = new List<Id>();
        ids.add(newClient.Id);
        
        Test.startTest();
        PageReference tpageRef = Page.IntakePdfAdwireCPAP;
        Test.setCurrentPage(tpageRef);
        tpageRef.getParameters().put('id', ids[0]);
        IntakePdfAdwireCPAPController controller = new IntakePdfAdwireCPAPController();
        Test.stopTest();
        
    }
    
    @isTest
    public static void testCase3()
    { 
        List<Id> ids = new List<Id>();
        
        Test.startTest();
        PageReference tpageRef = Page.IntakePdfAdwireCPAP;
        Test.setCurrentPage(tpageRef);
        IntakePdfAdwireCPAPController controller = new IntakePdfAdwireCPAPController();
        Test.stopTest();
        
    }
}