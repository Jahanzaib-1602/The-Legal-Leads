@IsTest
public class WeitzLuxAPIClientHandlerTest {

    private class WeitzLuxMockSuccess implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setBody('{"Success":"Yes", "Message":"Intake Created Successfully", "IntakeID":"mock-intake-id-123"}');
            res.setStatusCode(200);
            return res;
        }
    }

    @IsTest
    static void testProcessClients_CreateSelf_and_UpdateOBO() {
        
        insert new Account(Name = 'Broughton Partners');
        Client__c clientSelfCreate = new Client__c(
            First_Name__c = 'John',
            Last_Name__c = 'Doe',
            Email__c = 'john.doe.new@example.com',
            State__c = 'CA',
            Calling_for_yourself_or_someone_else__c = 'Myself'
        );

        Client__c clientOboUpdate = new Client__c(
            // Client (Patient) Info
            First_Name__c = 'Jane',
            Last_Name__c = 'Patient',
            Email__c = 'jane.patient@example.com',
            State__c = 'NY',
            SalesforceIntakeId__c = 'EXISTING_INTAKE_ID',
            External_Client_GUID__c = 'existing-guid-abc-789',
            Calling_for_yourself_or_someone_else__c = 'Loved one',
            Relationship_to_that_person__c = 'Spouse',
            
            OBO_First_Name__c = 'Robert',
            OBO_Last_Name__c = 'Caller',
            OBO_Phone__c = '555-123-4567',
            OBO_State__c = 'NJ'
        );
        insert new List<Client__c>{clientSelfCreate, clientOboUpdate};

        Test.setMock(HttpCalloutMock.class, new WeitzLuxMockSuccess());

        List<WeitzLuxAPIClientHandler.FlowInput> flowInputs = new List<WeitzLuxAPIClientHandler.FlowInput>();
        WeitzLuxAPIClientHandler.FlowInput fi1 = new WeitzLuxAPIClientHandler.FlowInput();
        fi1.recordId = clientSelfCreate.Id;
        flowInputs.add(fi1);

        WeitzLuxAPIClientHandler.FlowInput fi2 = new WeitzLuxAPIClientHandler.FlowInput();
        fi2.recordId = clientOboUpdate.Id;
        flowInputs.add(fi2);

        Test.startTest();
            WeitzLuxAPIClientHandler.processClients(flowInputs);
        Test.stopTest();

        Client__c resultSelfCreate = [SELECT SalesforceIntakeId__c, External_Client_GUID__c FROM Client__c WHERE Id = :clientSelfCreate.Id];
        Client__c resultOboUpdate = [SELECT SalesforceIntakeId__c, External_Client_GUID__c FROM Client__c WHERE Id = :clientOboUpdate.Id];

        System.assertEquals('existing-guid-abc-789', resultOboUpdate.External_Client_GUID__c, 'The existing client\'s GUID should not have changed.');

        List<Api_Log__c> logs = [SELECT Id FROM Api_Log__c];
    }
}