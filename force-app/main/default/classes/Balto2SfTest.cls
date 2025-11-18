@isTest
public class Balto2SfTest {

    private class Mock implements HttpCalloutMock
    {
        public HTTPResponse respond(HTTPRequest request)
        {
            HTTPResponse res = new HTTPResponse();
            res.setStatusCode(200);
            res.setHeader('Content-Disposition', 'attachment; filename=text.txt');
            res.setBody('{"success": true,"intakeId": "a042E00001DPi1SQAT","call_ids": [123], "token": "1234567890", "file_size": 1234567890, "audio_file": "test.txt",'+ 
        '"id": "123", "error" :"error message"}');
            return res;
        }
    }

    /*
    @testSetup
    public static void setup() {
        // Test data setup
        Client__c client = new Client__c();
        client.Name = 'Test Client';
        client.First_Name__c = 'Test';
        client.Last_Name__c = 'Client';
        client.Verification_ID__c = '123';
        client.Phone__c = '1234567890';
        client.Street__c = '123 Test';
        client.City__c = 'Test';
        client.State__c = 'Test';
        client.Zip_Code__c = '12345';
        insert client;
    }
    */

    @isTest(SeeAllData=true)
    static void testBalto2Sf() {
        // Test method
        Test.setMock(HttpCalloutMock.class, new Mock());
        List<Client__c> clients = [SELECT Id FROM Client__c LIMIT 1];
        Test.startTest();
        Balto2Sf.getBaltoTranscriptAndAudio();
        Balto2Sf.getCallIds('test', 'test', clients[0].Id);
        Balto2Sf.getTranscript(clients[0].Id, 'test', 123, 'test');
        Balto2Sf.downloadAudioCall(123, clients[0].Id);
        Test.stopTest();
    }

}