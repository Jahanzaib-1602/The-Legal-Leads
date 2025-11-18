@isTest
public class PMLDisclamierDocTest
{
    private class Mock3 implements HttpCalloutMock
    {
        public HTTPResponse respond(HTTPRequest request)
        {
            HTTPResponse res = new HTTPResponse();
            res.setStatusCode(200);
            if (request.getEndpoint().endsWith('details'))
            { 
                
                res.setBody('{"id": "QVmAP4nBdAz4cnQqk3eWGH","name": "CDL DLF Paraquat Retainer","date_created": "2022-04-12T20:19:58.101852Z","date_modified": "2022-05-27T22:28:18.251234Z","created_by": {"id": "GvuFG3WBw7CXm5gXcNQSAo","email": "client@livetransferlegal.com","first_name": "Client","last_name": "Legal","avatar": null,"membership_id": "pogEmrPKb9Hg9YftrzAfrY"},"metadata": {},"tokens": [{"name": "Lead.BirthDate","value": ""},{"name": "Lead.DateSentContract","value": ""},{"name": "Lead.FullName","value": ""},{"name": "Lead.SocialSecurity","value": ""}],"fields": [{"uuid": "276de620-961a-4cf5-bb50-58a7b1ebf45a","name": "Signature","title": "","placeholder": "Signature","value": {},"assigned_to": {"id": "kYaAptVjgb4JcKc5iojYkX","name": "Client","signing_order": null,"preassigned_person": null,"type": "role"},"field_id": "Signature1","type": "signature"},{"uuid": "c78fb778-819a-4ecf-af88-c23a3bb3db75","name": "Signature","title": "","placeholder": "Signature","value": {},"assigned_to": {"id": "kYaAptVjgb4JcKc5iojYkX","name": "Client","signing_order": null,"preassigned_person": null,"type": "role"},"field_id": "Signature2","type": "signature"},{"uuid": "e589f478-55cd-4dfe-93ef-9140b2de14c8","name": "Signature","title": "","placeholder": "Signature","value": {},"assigned_to": {"id": "kYaAptVjgb4JcKc5iojYkX","name": "Client","signing_order": null,"preassigned_person": null,"type": "role"},"field_id": "Signature3","type": "signature"},{"uuid": "76fc62c5-dec6-4ffc-938e-6653132b83b3","name": "Signature","title": "","placeholder": "Signature","value": {},"assigned_to": {"id": "kYaAptVjgb4JcKc5iojYkX","name": "Client","signing_order": null,"preassigned_person": null,"type": "role"},"field_id": "Signature4","type": "signature"}],"pricing": {},"tags": ["Carey Danis & Lowe Paraquat"], "roles": [{"id": "kYaAptVjgb4JcKc5iojYkX","name": "Client","signing_order": null,"preassigned_person": null},{"id": "ZQHEByqyYChZ7qkenmWYKB","name": "bppcreporting@gmail.com","signing_order": null,"preassigned_person": {"email": "bppcreporting@gmail.com","type": "preassigned contact" }}],"version": "2","content_placeholders": [],"images": []}');
                
            }
            else if(request.getMethod().equals('POST'))
            {
                res.setStatusCode(200);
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
            if (request.getEndpoint().endsWith('details'))
            { 
                
                res.setBody('{"id": "QVmAP4nBdAz4cnQqk3eWGH","name": "CDL DLF Paraquat Retainer","date_created": "2022-04-12T20:19:58.101852Z","date_modified": "2022-05-27T22:28:18.251234Z","created_by": {"id": "GvuFG3WBw7CXm5gXcNQSAo","email": "client@livetransferlegal.com","first_name": "Client","last_name": "Legal","avatar": null,"membership_id": "pogEmrPKb9Hg9YftrzAfrY"},"metadata": {},"tokens": [{"name": "Lead.BirthDate","value": ""},{"name": "Lead.DateSentContract","value": ""},{"name": "Lead.FullName","value": ""},{"name": "Lead.SocialSecurity","value": ""}],"fields": [{"uuid": "276de620-961a-4cf5-bb50-58a7b1ebf45a","name": "Signature","title": "","placeholder": "Signature","value": {},"assigned_to": {"id": "kYaAptVjgb4JcKc5iojYkX","name": "Client","signing_order": null,"preassigned_person": null,"type": "role"},"field_id": "Signature1","type": "signature"},{"uuid": "c78fb778-819a-4ecf-af88-c23a3bb3db75","name": "Signature","title": "","placeholder": "Signature","value": {},"assigned_to": {"id": "kYaAptVjgb4JcKc5iojYkX","name": "Client","signing_order": null,"preassigned_person": null,"type": "role"},"field_id": "Signature2","type": "signature"},{"uuid": "e589f478-55cd-4dfe-93ef-9140b2de14c8","name": "Signature","title": "","placeholder": "Signature","value": {},"assigned_to": {"id": "kYaAptVjgb4JcKc5iojYkX","name": "Client","signing_order": null,"preassigned_person": null,"type": "role"},"field_id": "Signature3","type": "signature"},{"uuid": "76fc62c5-dec6-4ffc-938e-6653132b83b3","name": "Signature","title": "","placeholder": "Signature","value": {},"assigned_to": {"id": "kYaAptVjgb4JcKc5iojYkX","name": "Client","signing_order": null,"preassigned_person": null,"type": "role"},"field_id": "Signature4","type": "signature"}],"pricing": {},"tags": ["Carey Danis & Lowe Paraquat"], "roles": [{"id": "kYaAptVjgb4JcKc5iojYkX","name": "Client","signing_order": null,"preassigned_person": null},{"id": "ZQHEByqyYChZ7qkenmWYKB","name": "bppcreporting@gmail.com","signing_order": null,"preassigned_person": {"email": "bppcreporting@gmail.com","type": "preassigned contact" }}],"version": "2","content_placeholders": [],"images": []}');
                
            }
            else if(request.getMethod().equals('POST'))
            {
                res.setStatusCode(400);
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
            res.setStatusCode(400);
            if (request.getEndpoint().endsWith('details'))
            { 
                
                res.setBody('{"id": "QVmAP4nBdAz4cnQqk3eWGH","name": "CDL DLF Paraquat Retainer","date_created": "2022-04-12T20:19:58.101852Z","date_modified": "2022-05-27T22:28:18.251234Z","created_by": {"id": "GvuFG3WBw7CXm5gXcNQSAo","email": "client@livetransferlegal.com","first_name": "Client","last_name": "Legal","avatar": null,"membership_id": "pogEmrPKb9Hg9YftrzAfrY"},"metadata": {},"tokens": [{"name": "Lead.BirthDate","value": ""},{"name": "Lead.DateSentContract","value": ""},{"name": "Lead.FullName","value": ""},{"name": "Lead.SocialSecurity","value": ""}],"fields": [{"uuid": "276de620-961a-4cf5-bb50-58a7b1ebf45a","name": "Signature","title": "","placeholder": "Signature","value": {},"assigned_to": {"id": "kYaAptVjgb4JcKc5iojYkX","name": "Client","signing_order": null,"preassigned_person": null,"type": "role"},"field_id": "Signature1","type": "signature"},{"uuid": "c78fb778-819a-4ecf-af88-c23a3bb3db75","name": "Signature","title": "","placeholder": "Signature","value": {},"assigned_to": {"id": "kYaAptVjgb4JcKc5iojYkX","name": "Client","signing_order": null,"preassigned_person": null,"type": "role"},"field_id": "Signature2","type": "signature"},{"uuid": "e589f478-55cd-4dfe-93ef-9140b2de14c8","name": "Signature","title": "","placeholder": "Signature","value": {},"assigned_to": {"id": "kYaAptVjgb4JcKc5iojYkX","name": "Client","signing_order": null,"preassigned_person": null,"type": "role"},"field_id": "Signature3","type": "signature"},{"uuid": "76fc62c5-dec6-4ffc-938e-6653132b83b3","name": "Signature","title": "","placeholder": "Signature","value": {},"assigned_to": {"id": "kYaAptVjgb4JcKc5iojYkX","name": "Client","signing_order": null,"preassigned_person": null,"type": "role"},"field_id": "Signature4","type": "signature"}],"pricing": {},"tags": ["Carey Danis & Lowe Paraquat"], "roles": [{"id": "kYaAptVjgb4JcKc5iojYkX","name": "Client","signing_order": null,"preassigned_person": null},{"id": "ZQHEByqyYChZ7qkenmWYKB","name": "bppcreporting@gmail.com","signing_order": null,"preassigned_person": {"email": "bppcreporting@gmail.com","type": "preassigned contact" }}],"version": "2","content_placeholders": [],"images": []}');
                
            }
            else if(request.getMethod().equals('POST'))
            {
                res.setStatusCode(200);
                res.setBody('{"id": "VwMehqhUa6NactJEicP58c","name": "MCBPG Hernia Mesh retainer","status": "document.uploaded","date_created": "2022-07-06T08:17:00.092631Z","date_modified": "2022-07-06T08:17:00.092631Z","expiration_date": null,"version": null,"uuid": "VwMehqhUa6NactJEicP58c","links": [{"rel": "status","href": "https://api.pandadoc.com/public/v1/documents/VwMehqhUa6NactJEicP58c","type": "GET"}],"info_message": "You need to poll the Document Status method until the status will be changed to document.draft"}');
                
            }
            return res;
        }
        
    }    
    @isTest
    public static void testCase1()
    { 
        Lead leadRecord = new Lead(Company = 'Test Company2', LastName = 'Test zLead2', Status= 'Bypass/Dead Deal'); 
        insert leadRecord;
        
        Test.startTest();
        
        Test.setMock(HttpCalloutMock.class, new Mock3());
        
        PMLDisclamierDoc.createDocument(leadRecord.Id);
        
        Test.stopTest();
    }
    @isTest
    public static void testCase2()
    { 
        Lead leadRecord = new Lead(Company = 'Test Company2', LastName = 'Test zLead2', Status= 'Bypass/Dead Deal'); 
        insert leadRecord;
        
        Test.startTest();
        
        Test.setMock(HttpCalloutMock.class, new Mock2());
        
        PMLDisclamierDoc.createDocument(leadRecord.Id);
        
        Test.stopTest();
    }
    @isTest
    public static void testCase3()
    { 
        Lead leadRecord = new Lead(Company = 'Test Company2', LastName = 'Test zLead2', Status= 'Bypass/Dead Deal',PLM_Disclaimer__c='LPhkpDMJxH9wGkGcaX6GBW'); 
        insert leadRecord;
        
        Test.startTest();
        
        Test.setMock(HttpCalloutMock.class, new Mock2());
        
        PMLDisclamierDoc.createDocument(leadRecord.Id);
        
        Test.stopTest();
    }
    @isTest
    public static void testCase4()
    { 
        Lead leadRecord = new Lead(Company = 'Test Company2', LastName = 'Test zLead2', Status= 'Bypass/Dead Deal'); 
        insert leadRecord;
        
        Test.startTest();
        
        Test.setMock(HttpCalloutMock.class, new Mock1());
        
        PMLDisclamierDoc.createDocument(leadRecord.Id);
        
        Test.stopTest();
    }
  @isTest
    public static void testCase7()
    { 
        Client__c clientRec= new Client__c();
        clientRec.Last_Name__c='test';
        
        insert clientRec;
        Test.startTest();
        
        Test.setMock(HttpCalloutMock.class, new Mock2());
        
        PMLDisclamierDoc.createDocument(clientRec.Id);
        
        Test.stopTest();
    }
      @isTest
    public static void testCase8()
    { 
        Client__c clientRec= new Client__c();
        clientRec.Last_Name__c='test';
        
        insert clientRec;
        Test.startTest();
        
        Test.setMock(HttpCalloutMock.class, new Mock1());
        
        PMLDisclamierDoc.createDocument(clientRec.Id);
        
        Test.stopTest();
    }
}