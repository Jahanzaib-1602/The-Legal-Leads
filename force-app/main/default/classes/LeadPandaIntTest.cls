@isTest
public class LeadPandaIntTest
{
    private class Mock implements HttpCalloutMock
    {
        public HTTPResponse respond(HTTPRequest request)
        {
            HTTPResponse res = new HTTPResponse();
            res.setStatusCode(200);
            if (request.getEndpoint().contains('templates?tag='))
            { 
                res.setBody('{"results": [{"id": "MfNuapTUpMMd3QuiPebbRH","name": "MCBPG Hernia Mesh retainer","date_created": "2022-02-04T22:38:47.857760Z","date_modified": "2022-04-26T20:28:13.802190Z","version": "2"}]}]}');
                
            } else if (request.getEndpoint().endsWith('details'))
            { 
                res.setBody('{"id": "QVmAP4nBdAz4cnQqk3eWGH","name": "CDL DLF Paraquat Retainer","date_created": "2022-04-12T20:19:58.101852Z","date_modified": "2022-05-27T22:28:18.251234Z","created_by": {"id": "GvuFG3WBw7CXm5gXcNQSAo","email": "client@livetransferlegal.com","first_name": "Client","last_name": "Legal","avatar": null,"membership_id": "pogEmrPKb9Hg9YftrzAfrY"},"metadata": {},"tokens": [{"name": "Lead.BirthDate","value": ""},{"name": "Lead.DateSentContract","value": ""},{"name": "Lead.FullName","value": ""},{"name": "Lead.SocialSecurity","value": ""}],"fields": [{"uuid": "276de620-961a-4cf5-bb50-58a7b1ebf45a","name": "Signature","title": "","placeholder": "Signature","value": {},"assigned_to": {"id": "kYaAptVjgb4JcKc5iojYkX","name": "Client","signing_order": null,"preassigned_person": null,"type": "role"},"field_id": "Signature1","type": "signature"},{"uuid": "c78fb778-819a-4ecf-af88-c23a3bb3db75","name": "Signature","title": "","placeholder": "Signature","value": {},"assigned_to": {"id": "kYaAptVjgb4JcKc5iojYkX","name": "Client","signing_order": null,"preassigned_person": null,"type": "role"},"field_id": "Signature2","type": "signature"},{"uuid": "e589f478-55cd-4dfe-93ef-9140b2de14c8","name": "Signature","title": "","placeholder": "Signature","value": {},"assigned_to": {"id": "kYaAptVjgb4JcKc5iojYkX","name": "Client","signing_order": null,"preassigned_person": null,"type": "role"},"field_id": "Signature3","type": "signature"},{"uuid": "76fc62c5-dec6-4ffc-938e-6653132b83b3","name": "Signature","title": "","placeholder": "Signature","value": {},"assigned_to": {"id": "kYaAptVjgb4JcKc5iojYkX","name": "Client","signing_order": null,"preassigned_person": null,"type": "role"},"field_id": "Signature4","type": "signature"}],"pricing": {},"tags": ["Carey Danis & Lowe Paraquat"], "roles": [{"id": "kYaAptVjgb4JcKc5iojYkX","name": "Client","signing_order": null,"preassigned_person": null},{"id": "ZQHEByqyYChZ7qkenmWYKB","name": "bppcreporting@gmail.com","signing_order": null,"preassigned_person": {"email": "bppcreporting@gmail.com","type": "preassigned contact" }}],"version": "2","content_placeholders": [],"images": []}');
                
            }else if(request.getMethod().equals('POST'))
            {
                res.setBody('{"id": "VwMehqhUa6NactJEicP58c","name": "MCBPG Hernia Mesh retainer","status": "document.uploaded","date_created": "2022-07-06T08:17:00.092631Z","date_modified": "2022-07-06T08:17:00.092631Z","expiration_date": null,"version": null,"uuid": "VwMehqhUa6NactJEicP58c","links": [{"rel": "status","href": "https://api.pandadoc.com/public/v1/documents/VwMehqhUa6NactJEicP58c","type": "GET"}],"info_message": "You need to poll the Document Status method until the status will be changed to document.draft"}');
                
            }
            return res;
        }
        
    }
    
    
    private class Mock1 implements HttpCalloutMock
    {
        public HTTPResponse respond(HTTPRequest request)
        {
            HTTPResponse res = new HTTPResponse();
            
            if (request.getEndpoint().contains('templates?tag='))
            { 
                res.setStatusCode(400);
                res.setBody('{"results": [{"id": "MfNuapTUpMMd3QuiPebbRH","name": "MCBPG Hernia Mesh retainer","date_created": "2022-02-04T22:38:47.857760Z","date_modified": "2022-04-26T20:28:13.802190Z","version": "2"}]}]}');
                
            } else if (request.getEndpoint().endsWith('details'))
            { 
                res.setStatusCode(400);
                res.setBody('{"id": "QVmAP4nBdAz4cnQqk3eWGH","name": "CDL DLF Paraquat Retainer","date_created": "2022-04-12T20:19:58.101852Z","date_modified": "2022-05-27T22:28:18.251234Z","created_by": {"id": "GvuFG3WBw7CXm5gXcNQSAo","email": "client@livetransferlegal.com","first_name": "Client","last_name": "Legal","avatar": null,"membership_id": "pogEmrPKb9Hg9YftrzAfrY"},"metadata": {},"tokens": [{"name": "Lead.BirthDate","value": ""},{"name": "Lead.DateSentContract","value": ""},{"name": "Lead.FullName","value": ""},{"name": "Lead.SocialSecurity","value": ""}],"fields": [{"uuid": "276de620-961a-4cf5-bb50-58a7b1ebf45a","name": "Signature","title": "","placeholder": "Signature","value": {},"assigned_to": {"id": "kYaAptVjgb4JcKc5iojYkX","name": "Client","signing_order": null,"preassigned_person": null,"type": "role"},"field_id": "Signature1","type": "signature"},{"uuid": "c78fb778-819a-4ecf-af88-c23a3bb3db75","name": "Signature","title": "","placeholder": "Signature","value": {},"assigned_to": {"id": "kYaAptVjgb4JcKc5iojYkX","name": "Client","signing_order": null,"preassigned_person": null,"type": "role"},"field_id": "Signature2","type": "signature"},{"uuid": "e589f478-55cd-4dfe-93ef-9140b2de14c8","name": "Signature","title": "","placeholder": "Signature","value": {},"assigned_to": {"id": "kYaAptVjgb4JcKc5iojYkX","name": "Client","signing_order": null,"preassigned_person": null,"type": "role"},"field_id": "Signature3","type": "signature"},{"uuid": "76fc62c5-dec6-4ffc-938e-6653132b83b3","name": "Signature","title": "","placeholder": "Signature","value": {},"assigned_to": {"id": "kYaAptVjgb4JcKc5iojYkX","name": "Client","signing_order": null,"preassigned_person": null,"type": "role"},"field_id": "Signature4","type": "signature"}],"pricing": {},"tags": ["Carey Danis & Lowe Paraquat"], "roles": [{"id": "kYaAptVjgb4JcKc5iojYkX","name": "Client","signing_order": null,"preassigned_person": null},{"id": "ZQHEByqyYChZ7qkenmWYKB","name": "bppcreporting@gmail.com","signing_order": null,"preassigned_person": {"email": "bppcreporting@gmail.com","type": "preassigned contact" }}],"version": "2","content_placeholders": [],"images": []}');
                
            }else if(request.getMethod().equals('POST'))
            {
                res.setStatusCode(400);
                res.setBody('{"id": "VwMehqhUa6NactJEicP58c","name": "MCBPG Hernia Mesh retainer","status": "document.uploaded","date_created": "2022-07-06T08:17:00.092631Z","date_modified": "2022-07-06T08:17:00.092631Z","expiration_date": null,"version": null,"uuid": "VwMehqhUa6NactJEicP58c","links": [{"rel": "status","href": "https://api.pandadoc.com/public/v1/documents/VwMehqhUa6NactJEicP58c","type": "GET"}],"info_message": "You need to poll the Document Status method until the status will be changed to document.draft"}');
                
            }
            return res;
        }
        
    }
    
    
    private class Mock2 implements HttpCalloutMock
    {
        public HTTPResponse respond(HTTPRequest request)
        {
            HTTPResponse res = new HTTPResponse();
            res.setStatusCode(200);
            if (request.getEndpoint().contains('templates?tag='))
            { 
                res.setBody('{"results": [{"id": "MfNuapTUpMMd3QuiPebbRH","name": "MCBPG Hernia Mesh retainer","date_created": "2022-02-04T22:38:47.857760Z","date_modified": "2022-04-26T20:28:13.802190Z","version": "2"}]}]}');
                
            } else if (request.getEndpoint().endsWith('details'))
            { 
                res.setStatusCode(400);
                res.setBody('{"id": "QVmAP4nBdAz4cnQqk3eWGH","name": "CDL DLF Paraquat Retainer","date_created": "2022-04-12T20:19:58.101852Z","date_modified": "2022-05-27T22:28:18.251234Z","created_by": {"id": "GvuFG3WBw7CXm5gXcNQSAo","email": "client@livetransferlegal.com","first_name": "Client","last_name": "Legal","avatar": null,"membership_id": "pogEmrPKb9Hg9YftrzAfrY"},"metadata": {},"tokens": [{"name": "Lead.BirthDate","value": ""},{"name": "Lead.DateSentContract","value": ""},{"name": "Lead.FullName","value": ""},{"name": "Lead.SocialSecurity","value": ""}],"fields": [{"uuid": "276de620-961a-4cf5-bb50-58a7b1ebf45a","name": "Signature","title": "","placeholder": "Signature","value": {},"assigned_to": {"id": "kYaAptVjgb4JcKc5iojYkX","name": "Client","signing_order": null,"preassigned_person": null,"type": "role"},"field_id": "Signature1","type": "signature"},{"uuid": "c78fb778-819a-4ecf-af88-c23a3bb3db75","name": "Signature","title": "","placeholder": "Signature","value": {},"assigned_to": {"id": "kYaAptVjgb4JcKc5iojYkX","name": "Client","signing_order": null,"preassigned_person": null,"type": "role"},"field_id": "Signature2","type": "signature"},{"uuid": "e589f478-55cd-4dfe-93ef-9140b2de14c8","name": "Signature","title": "","placeholder": "Signature","value": {},"assigned_to": {"id": "kYaAptVjgb4JcKc5iojYkX","name": "Client","signing_order": null,"preassigned_person": null,"type": "role"},"field_id": "Signature3","type": "signature"},{"uuid": "76fc62c5-dec6-4ffc-938e-6653132b83b3","name": "Signature","title": "","placeholder": "Signature","value": {},"assigned_to": {"id": "kYaAptVjgb4JcKc5iojYkX","name": "Client","signing_order": null,"preassigned_person": null,"type": "role"},"field_id": "Signature4","type": "signature"}],"pricing": {},"tags": ["Carey Danis & Lowe Paraquat"], "roles": [{"id": "kYaAptVjgb4JcKc5iojYkX","name": "Client","signing_order": null,"preassigned_person": null},{"id": "ZQHEByqyYChZ7qkenmWYKB","name": "bppcreporting@gmail.com","signing_order": null,"preassigned_person": {"email": "bppcreporting@gmail.com","type": "preassigned contact" }}],"version": "2","content_placeholders": [],"images": []}');
                
            }else if(request.getMethod().equals('POST'))
            {
                res.setBody('{"id": "VwMehqhUa6NactJEicP58c","name": "MCBPG Hernia Mesh retainer","status": "document.uploaded","date_created": "2022-07-06T08:17:00.092631Z","date_modified": "2022-07-06T08:17:00.092631Z","expiration_date": null,"version": null,"uuid": "VwMehqhUa6NactJEicP58c","links": [{"rel": "status","href": "https://api.pandadoc.com/public/v1/documents/VwMehqhUa6NactJEicP58c","type": "GET"}],"info_message": "You need to poll the Document Status method until the status will be changed to document.draft"}');
                
            }
            return res;
        }
        
    }
    
    private class Mock3 implements HttpCalloutMock
    {
        public HTTPResponse respond(HTTPRequest request)
        {
            HTTPResponse res = new HTTPResponse();
            res.setStatusCode(200);
            if (request.getEndpoint().contains('templates?tag='))
            { 
                res.setBody('{"results": [{"id": "MfNuapTUpMMd3QuiPebbRH","name": "MCBPG Hernia Mesh retainer","date_created": "2022-02-04T22:38:47.857760Z","date_modified": "2022-04-26T20:28:13.802190Z","version": "2"}]}]}');
                
            } else if (request.getEndpoint().endsWith('details'))
            { 
                
                res.setBody('{"id": "QVmAP4nBdAz4cnQqk3eWGH","name": "CDL DLF Paraquat Retainer","date_created": "2022-04-12T20:19:58.101852Z","date_modified": "2022-05-27T22:28:18.251234Z","created_by": {"id": "GvuFG3WBw7CXm5gXcNQSAo","email": "client@livetransferlegal.com","first_name": "Client","last_name": "Legal","avatar": null,"membership_id": "pogEmrPKb9Hg9YftrzAfrY"},"metadata": {},"tokens": [{"name": "Lead.BirthDate","value": ""},{"name": "Lead.DateSentContract","value": ""},{"name": "Lead.FullName","value": ""},{"name": "Lead.SocialSecurity","value": ""}],"fields": [{"uuid": "276de620-961a-4cf5-bb50-58a7b1ebf45a","name": "Signature","title": "","placeholder": "Signature","value": {},"assigned_to": {"id": "kYaAptVjgb4JcKc5iojYkX","name": "Client","signing_order": null,"preassigned_person": null,"type": "role"},"field_id": "Signature1","type": "signature"},{"uuid": "c78fb778-819a-4ecf-af88-c23a3bb3db75","name": "Signature","title": "","placeholder": "Signature","value": {},"assigned_to": {"id": "kYaAptVjgb4JcKc5iojYkX","name": "Client","signing_order": null,"preassigned_person": null,"type": "role"},"field_id": "Signature2","type": "signature"},{"uuid": "e589f478-55cd-4dfe-93ef-9140b2de14c8","name": "Signature","title": "","placeholder": "Signature","value": {},"assigned_to": {"id": "kYaAptVjgb4JcKc5iojYkX","name": "Client","signing_order": null,"preassigned_person": null,"type": "role"},"field_id": "Signature3","type": "signature"},{"uuid": "76fc62c5-dec6-4ffc-938e-6653132b83b3","name": "Signature","title": "","placeholder": "Signature","value": {},"assigned_to": {"id": "kYaAptVjgb4JcKc5iojYkX","name": "Client","signing_order": null,"preassigned_person": null,"type": "role"},"field_id": "Signature4","type": "signature"}],"pricing": {},"tags": ["Carey Danis & Lowe Paraquat"], "roles": [{"id": "kYaAptVjgb4JcKc5iojYkX","name": "Client","signing_order": null,"preassigned_person": null},{"id": "ZQHEByqyYChZ7qkenmWYKB","name": "bppcreporting@gmail.com","signing_order": null,"preassigned_person": {"email": "bppcreporting@gmail.com","type": "preassigned contact" }}],"version": "2","content_placeholders": [],"images": []}');
                
            }else if(request.getMethod().equals('POST'))
            {
                res.setStatusCode(400);
                res.setBody('{"id": "VwMehqhUa6NactJEicP58c","name": "MCBPG Hernia Mesh retainer","status": "document.uploaded","date_created": "2022-07-06T08:17:00.092631Z","date_modified": "2022-07-06T08:17:00.092631Z","expiration_date": null,"version": null,"uuid": "VwMehqhUa6NactJEicP58c","links": [{"rel": "status","href": "https://api.pandadoc.com/public/v1/documents/VwMehqhUa6NactJEicP58c","type": "GET"}],"info_message": "You need to poll the Document Status method until the status will be changed to document.draft"}');
                
            }
            return res;
        }
        
    }
    
    @isTest
    public static void testCase1()
    { 
        Lead leadRecord = new Lead(Company = 'Test Company2', LastName = 'Test zLead2', Status= 'Bypass/Dead Deal', document__c = 'Hello'); 
        insert leadRecord;
        
        Test.startTest();
        
        Test.setMock(HttpCalloutMock.class, new Mock());
        
        LeadPandaInt.createDocument(leadRecord.Id);
        
        Test.stopTest();
    }
    
    @isTest
    public static void testCase2()
    { 
        Lead leadRecord = new Lead(Company = 'Test Company2', LastName = 'Test zLead2', Status= 'Bypass/Dead Deal', MobilePhone='03070607635'); 
        insert leadRecord;
        
        Test.startTest();
        
        Test.setMock(HttpCalloutMock.class, new Mock());
        
        LeadPandaInt.createDocument(leadRecord.Id);
        
        Test.stopTest();
    }
    
    @isTest
    public static void testCase3()
    { 
        Lead leadRecord = new Lead(Company = 'Test Company2', LastName = 'Test zLead2', Status= 'Bypass/Dead Deal'); 
        insert leadRecord;
        
        Test.startTest();
        
        Test.setMock(HttpCalloutMock.class, new Mock1());
        
        LeadPandaInt.createDocument(leadRecord.Id);
        
        Test.stopTest();
    }
    
    @isTest
    public static void testCase4()
    { 
        Account firmRecord = new Account(name = 'Nourmand');
        insert firmRecord;
        Lead leadRecord = new Lead(
            Company = 'Test Company2', LastName = 'Test zLead2', Status= 'Bypass/Dead Deal',
            Law_firm_group__c= 'Nourmand', Campaign_type__c = 'PI - Live Transfer', firm__c = firmRecord.Id);
        
        insert leadRecord;
        
        Test.startTest();
        
        Test.setMock(HttpCalloutMock.class, new Mock2());
        
        LeadPandaInt.createDocument(leadRecord.Id);
        
        Test.stopTest();
    }
    
    @isTest
    public static void testCase5()
    { 
        Lead leadRecord = new Lead(Company = 'Test Company2', LastName = 'Test zLead2', Status= 'Bypass/Dead Deal'); 
        insert leadRecord;
        
        Test.startTest();
        
        Test.setMock(HttpCalloutMock.class, new Mock3());
        
        LeadPandaInt.createDocument(leadRecord.Id);
        
        Test.stopTest();
    }
    @isTest
    public static void testCase6()
    { 
        client__c clientRec= new Client__c();
        clientRec.Last_Name__c='test';
        insert clientRec;
        Test.startTest();
        
        Test.setMock(HttpCalloutMock.class, new Mock1());
        
        LeadPandaInt.createDocument(clientRec.Id);
        
        Test.stopTest();
    }
    @isTest
    public static void testCase7()
    { 
        Client__c clientRec= new Client__c();
        clientRec.Last_Name__c='test';
        clientRec.document__c='TestValue';
        
        insert clientRec;
        Test.startTest();
        
        Test.setMock(HttpCalloutMock.class, new Mock2());
        
        LeadPandaInt.createDocument(clientRec.Id);
        
        Test.stopTest();
    }
      @isTest
    public static void testCase8()
    { 
        Account firmRecord = new Account(name = 'Nourmand');
        insert firmRecord;
        Client__c clientRec = new Client__c(
            Last_Name__c = 'Test zLead2',document__c='TestValue',Law_firm_group__c= 'Nourmand',
            Campaign_type__c = 'PI - Live Transfer', firm2__c = firmRecord.Id);
        
        insert clientRec;
        Test.startTest();
        
        Test.setMock(HttpCalloutMock.class, new Mock3());
        
        LeadPandaInt.createDocument(clientRec.Id);
        
        Test.stopTest();
    }
    
    @isTest
    static void testCreateDocument1() {
        // Test data setup
        Account firmAccount = new Account(Name = 'Nourmand');
        insert firmAccount;

        // Test for Lead record
        Lead testLead = new Lead(
            Company = 'Tester',
            FirstName = 'Test',
            LastName = 'Lead',
            Birth_Date__c = String.valueOf(Date.today()),
            Social_Security__c = '123-45-6789',
            Email = 'testlead@example.com',
            City__c = 'Test City',
            State__c = 'Test State',
            Zip_Code__c = '12345',
            Street__c = '123 Test Street',
            Phone = '123-456-7890',
            Name_of_Child__c = 'Test Child',
            // Sep 8 update: In order to clear fields in Client, deleted: Fiduciary_Relationship__c
            // Fiduciary_Relationship__c = 'Test Fiduciary',
            When_1st_exposed_used__c = String.valueOf(Date.today()),
            When_last_exposed_used__c = String.valueOf(Date.today()),
            Date_Diagnosed_Injury_Date__c = String.valueOf(Date.today()),
            // Homeowners_insurance_policy_number__c = '12345',
            // Homeowners_Insurance_Claim_Number__c = 'ABC123',
            // Homeowners_insurance_company_name__c = 'Test Insurance',
            Law_Firm_Group__c = 'Nourmand',
            Campaign_Type__c = 'PI - Live Transfer',
            firm__c = firmAccount.Id
        );
        insert testLead;

        // Call the method under test
        Test.startTest();
        LeadPandaInt.ApiResponse response = LeadPandaInt.createDocument(testLead.Id);
        Test.stopTest();

        // Assertions for the response
        System.assertEquals(400, response.statusCode, 'Unexpected status code');
        System.assertNotEquals(null, response.responseBody, 'Document ID should not be null');
    }
        @isTest
    static void testCreateDocument2() {
                // Test data setup
        Account firmAccount = new Account(Name = 'Nourmand');
        insert firmAccount;

        // Test for Client record
        Client__c testClient = new Client__c(
            First_Name__c = 'Test',
            Last_Name__c = 'Client',
            Birth_Date__c = String.valueOf(Date.today()),
            Social_Security__c = '987-65-4321',
            Email__c = 'testclient@example.com',
            City__c = 'Test City',
            State__c = 'Test State',
            Zip_Code__c = '54321',
            Street__c = '456 Test Street',
            Phone__c = '987-654-3210',
            Name_of_Child__c = 'Test Child',
            // Sep 8 update: In order to clear fields in Client, deleted: Fiduciary_Relationship__c
            // Fiduciary_Relationship__c = 'Test Fiduciary',
            When_1st_exposed_used__c = String.valueOf(Date.today()),
            When_last_exposed_used__c = String.valueOf(Date.today()),
            Date_Diagnosed_Injury_Date__c = String.valueOf(Date.today()),
            Date_of_Accident__c = String.valueOf(Date.today()),
            // Homeowners_insurance_policy_number__c = '54321',
            // Homeowners_Insurance_Claim_Number__c = 'XYZ789',
            // Homeowners_insurance_company_name__c = 'Test Insurance',
            Law_Firm_Group__c = 'Nourmand',
            Campaign_Type__c = 'PI - Live Transfer',
            firm2__c = firmAccount.Id
        );
        insert testClient;

        // Call the method under test for Client record
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new Mock());
        LeadPandaInt.ApiResponse response = LeadPandaInt.createDocument(testClient.Id);
        Test.stopTest();

        // Assertions for the response
        System.assertEquals(201, response.statusCode, 'Unexpected status code for Client');
        System.assertNotEquals(null, response.responseBody, 'Document ID should not be null for Client');
    }
}