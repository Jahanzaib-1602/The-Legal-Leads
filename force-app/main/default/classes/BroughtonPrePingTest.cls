@isTest
global class BroughtonPrePingTest {

    // Static variable to control mock response behavior
    private static Boolean simulateBadRequest = false;

    // Mock class for simulating HTTP callouts
    global class MockBroughtonPrePingCallout implements HttpCalloutMock {
        global HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            if (BroughtonPrePingTest.simulateBadRequest) {
                // Simulate bad request response
                res.setBody('{"title": "Improper phone Format", "detail": "Format needs to be either 11 digits starting with 1 or 10 digits not starting with 1. Example: 15554447777 or 5554447777"}');
                res.setStatusCode(400);
            } else {
                // Default mock response
                res.setBody('{"success": "true", "duplicate": "false"}');
                res.setStatusCode(200);
            }
            return res;
        }
    }

    // Test method for successful response scenario
    @isTest static void testPrePingFutureSuccess() {
        simulateBadRequest = false; // Ensure we're simulating the successful scenario
        runPrePingFutureTest('1234567890', false);
    }

    // Test method for bad request response scenario
    @isTest static void testPrePingFutureBadRequest() {
        simulateBadRequest = true; // Toggle to simulate the bad request scenario
        runPrePingFutureTest('badphone', true);
    }

    // Helper method to run tests with varying conditions
    private static void runPrePingFutureTest(String phone, Boolean expectError) {
        Test.startTest();

        Lead testLead = new Lead(LastName='Doe', Company='Test', Phone=phone, Campaign_Type__c='Talcum');
        insert testLead;

        Test.setMock(HttpCalloutMock.class, new MockBroughtonPrePingCallout());
        BroughtonPrePing.prePingFuture(testLead.Id);

        Test.stopTest();

        Lead updatedLead = [SELECT Pre_Ping_Response__c FROM Lead WHERE Id = :testLead.Id];
        if (expectError) {
            System.assert(updatedLead.Pre_Ping_Response__c.contains('Improper phone Format'), 'The response should indicate an improper phone format.');
        } else {
            System.assert(updatedLead.Pre_Ping_Response__c.contains('no duplicate'), 'The Pre_Ping_Response__c should contain "no duplicate".');
        }
    }
}