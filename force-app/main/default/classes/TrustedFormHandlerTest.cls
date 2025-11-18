/**
* @File Name : TrustedFormHandlerTest.cls
* @Description : trusted form handler test class
* @Author : Shrey Patel
* @Last Modified By : Shrey Patel
* @Last Modified On : September 5, 2024
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | September 5, 2024 |   | Initial Version
**/

@isTest
public class TrustedFormHandlerTest {
	@isTest
    public static void testTrustedFormHandler() {
        // Create a test Client record
        Client__c clientRec = new Client__c(
            Name = 'Alejandro TEST',
            Email__c = 'mommyof4.td@gmail.com',
            Phone__c = '2675145224',
            LP_Verification_ID__c = 'https://cert.trustedform.com/fa21a37bd4d721f9da847ef24c010b3cacd16d80', // Replace with a valid mock URL
            Verification_ID__c = 'https://cert.trustedform.com/03d7937c4c67c4a80aad9cb6900dc70ae6d9f9b5', // Replace with a valid mock URL
            TF_Certificate_ID__c = ''
        );
        insert clientRec;

        // Test the Invocable Method
        List<Id> recordIds = new List<Id>{clientRec.Id};

        Test.startTest();
        TrustedFormHandler.TrustedFormHandler(recordIds);
        Test.stopTest();

        // Verify that Api_Log__c records were created
        // List<Api_Log__c> apiLogs = [SELECT Id, Response_Status__c, Request_URL__c FROM Api_Log__c WHERE Client__c = :clientRec.Id];
        // System.assert(apiLogs.size() > 0, 'Api logs should have been created.');

        // Verify that notifications are sent if any of the certifications failed
        // Since we are simulating an actual callout, you can mock the API response here
        // Example: assert no SMS notifications are needed if cert1 and cert2 succeeded
    }

    // Mocking the HTTP callout responses for cert1 and cert2
    private class MockHttpResponse implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(200);
            res.setBody('{"outcome":"success"}');
            return res;
        }
    }

    @isTest
    public static void testTrustedFormHandlerWithMockCallout() {
        // Set up the mock callout
        Test.setMock(HttpCalloutMock.class, new MockHttpResponse());

        // Create a test Client record
        Client__c clientRec = new Client__c(
           Name = 'Alejandro TEST',
            Email__c = 'mommyof4.td@gmail.com',
            Phone__c = '2675145224',
            LP_Verification_ID__c = 'https://cert.trustedform.com/fa21a37bd4d721f9da847ef24c010b3cacd16d80', // Replace with a valid mock URL
            Verification_ID__c = 'https://cert.trustedform.com/03d7937c4c67c4a80aad9cb6900dc70ae6d9f9b5', // Replace with a valid mock URL
            TF_Certificate_ID__c = ''
        );
        insert clientRec;

        // Test the Invocable Method
        List<Id> recordIds = new List<Id>{clientRec.Id};

        Test.startTest();
        TrustedFormHandler.TrustedFormHandler(recordIds);
        Test.stopTest();

        // Assert the HTTP callout was successful and logs are inserted
        // List<Api_Log__c> apiLogs = [SELECT Id FROM Api_Log__c WHERE Client__c = :clientRec.Id];
        // System.assertEquals(apiLogs.size(), 2, 'There should be 2 API log entries for the two certificates.');
    }
    
     @isTest
    public static void testTrustedFormHandlerNotification() {
        // Set up the mock callout
        Test.setMock(HttpCalloutMock.class, new MockHttpResponse());
		List<Client__c> testClients = new List<Client__c>();
        
        // Create a test Client record
        Client__c clientRecOne = new Client__c(
           Name = 'Alejandro TEST 1',
            Email__c = 'mommyof4.td@gmail.com',
            Phone__c = '2675145224',
            LP_Verification_ID__c = 'https://cert.trustedform.com/03d7937c4c67c4a80aad9cb6900dc70ae6d9f9b5', // Replace with a valid mock URL
            Verification_ID__c = 'https://cert.trustedform.com/03d7937c4c67c4a80aad9cb6900dc70ae6d9f9b5', // Replace with a valid mock URL
            TF_Certificate_ID__c = 'https://cert.trustedform.com/fa21a37bd4d721f9da847ef24c010b3cacd16d80?shared_token=T0doNVFWWmpRbHBHTms1SmFDOUpOelZYZDBwSVNDdDBlVlUxZWpFdmRVMTFTSGR6VEZkNVFWTm5SMGxJYmxoUk4xTndVVlZhYlZsck1EWk1Sa1UxZVdSNFZtZERXRWhuU0Rsa05ubFJkRWxzWVZVNVJubDVWVXN2VW1Fdk16SndUM2xETDFoUmNtSldTMEU5TFMxdk0zazBXRmQ2YmxjNFQyRXlPR3hIZWs0M1YxVkJQVDA9LS1hMGEwODU0OGYyODVmNDkwMTBkOGI4N2NkY2VlY2EwNzk2NWI3NGQ1'
        );
        Client__c clientRecTwo = new Client__c(
           Name = 'Alejandro TEST 2',
            Email__c = 'mommyof4.td@gmail.com',
            Phone__c = '2675145224',
            LP_Verification_ID__c = null, // Replace with a valid mock URL
            Verification_ID__c = 'https://cert.trustedform.com/03d7937c4c67c4a80aad9cb6900dc70ae6d9f9b5', // Replace with a valid mock URL
            TF_Certificate_ID__c = 'https://cert.trustedform.com/fa21a37bd4d721f9da847ef24c010b3cacd16d80?shared_token=T0doNVFWWmpRbHBHTms1SmFDOUpOelZYZDBwSVNDdDBlVlUxZWpFdmRVMTFTSGR6VEZkNVFWTm5SMGxJYmxoUk4xTndVVlZhYlZsck1EWk1Sa1UxZVdSNFZtZERXRWhuU0Rsa05ubFJkRWxzWVZVNVJubDVWVXN2VW1Fdk16SndUM2xETDFoUmNtSldTMEU5TFMxdk0zazBXRmQ2YmxjNFQyRXlPR3hIZWs0M1YxVkJQVDA9LS1hMGEwODU0OGYyODVmNDkwMTBkOGI4N2NkY2VlY2EwNzk2NWI3NGQ1'
        );
        Client__c clientRecThree = new Client__c(
           Name = 'Alejandro TEST 3',
            Email__c = 'mommyof4.td@gmail.com',
            Phone__c = '2675145224',
           LP_Verification_ID__c = 'https://cert.trustedform.com/03d7937c4c67c4a80aad9cb6900dc70ae6d9f9b5', // Replace with a valid mock URL
            Verification_ID__c = null, // Replace with a valid mock URL
            TF_Certificate_ID__c = 'https://cert.trustedform.com/fa21a37bd4d721f9da847ef24c010b3cacd16d80?shared_token=T0doNVFWWmpRbHBHTms1SmFDOUpOelZYZDBwSVNDdDBlVlUxZWpFdmRVMTFTSGR6VEZkNVFWTm5SMGxJYmxoUk4xTndVVlZhYlZsck1EWk1Sa1UxZVdSNFZtZERXRWhuU0Rsa05ubFJkRWxzWVZVNVJubDVWVXN2VW1Fdk16SndUM2xETDFoUmNtSldTMEU5TFMxdk0zazBXRmQ2YmxjNFQyRXlPR3hIZWs0M1YxVkJQVDA9LS1hMGEwODU0OGYyODVmNDkwMTBkOGI4N2NkY2VlY2EwNzk2NWI3NGQ1'
        );
        Client__c clientRecFour = new Client__c(
           Name = 'Alejandro TEST 4',
            Email__c = 'mommyof4.td@gmail.com',
            Phone__c = '2675145224',
            LP_Verification_ID__c = null, // Replace with a valid mock URL
            Verification_ID__c = null, // Replace with a valid mock URL
            TF_Certificate_ID__c = 'https://cert.trustedform.com/fa21a37bd4d721f9da847ef24c010b3cacd16d80?shared_token=T0doNVFWWmpRbHBHTms1SmFDOUpOelZYZDBwSVNDdDBlVlUxZWpFdmRVMTFTSGR6VEZkNVFWTm5SMGxJYmxoUk4xTndVVlZhYlZsck1EWk1Sa1UxZVdSNFZtZERXRWhuU0Rsa05ubFJkRWxzWVZVNVJubDVWVXN2VW1Fdk16SndUM2xETDFoUmNtSldTMEU5TFMxdk0zazBXRmQ2YmxjNFQyRXlPR3hIZWs0M1YxVkJQVDA9LS1hMGEwODU0OGYyODVmNDkwMTBkOGI4N2NkY2VlY2EwNzk2NWI3NGQ1'
        );
        Client__c clientRecFive = new Client__c(
           Name = 'Alejandro TEST 5',
            Email__c = 'mommyof4.td@gmail.com',
            Phone__c = '2675145224',
           	LP_Verification_ID__c = null, // Replace with a valid mock URL
            Verification_ID__c = '03d7937c4c67c4a80aad9cb6900dc70ae6d9f9b5', // Replace with a valid mock URL
            TF_Certificate_ID__c = null
        );
        
        // create X number of records to test, Modify var X to Increase or Decrease
        testClients.add(clientRecOne);
        testClients.add(clientRecTwo);
        testClients.add(clientRecThree);
        testClients.add(clientRecFour);  
        testClients.add(clientRecFive);
       
        
        insert testClients;

        // Test the Invocable Method
        List<Id> recordIds = new List<Id>{testClients[0].Id, testClients[1].Id, testClients[2].Id, testClients[3].Id, testClients[4].Id};

        Test.startTest();
        TrustedFormHandler.TrustedFormHandler(recordIds);
        Test.stopTest();

        // Assert the HTTP callout was successful and logs are inserted
        // List<Api_Log__c> apiLogs = [SELECT Id FROM Api_Log__c WHERE Client__c = :clientRec.Id];
        // System.assertEquals(apiLogs.size(), 2, 'There should be 2 API log entries for the two certificates.');
    }
}