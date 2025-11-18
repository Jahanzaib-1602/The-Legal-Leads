@isTest
private class millimanForClientObjectTest {

    @testSetup
    static void setupData() {
        Client__c testClient = new Client__c(
            First_Name__c = 'Test',
            Last_Name__c	 = 'User',
            Birth_Date__c = '01/01/1990',
            Campaign_Type__c = 'Roundup',
            Gender__c = 'Female',
            Zip_Code__c = '12345'
           
        );
        insert testClient;
    }

    public class MultiCalloutMock implements HttpCalloutMock {
    private Integer count = 0;
    public HTTPResponse respond(HTTPRequest req) {
        count++;
        HttpResponse res = new HttpResponse();
        res.setHeader('Content-Type', 'application/json');
        if (count == 1) {
            res.setBody('{"access_token":"mockAccessToken123","expires_in":3600}');
            res.setStatusCode(200);
        } else if (count == 2) {
            String uniqueId = 'MOCK_ORDER_ID_' + System.now().getTime();
            res.setBody('{"orderTrackingId":"' + uniqueId + '"}');
            res.setStatusCode(201);
        } else {
            throw new CalloutException('Unexpected callout');
        }
        return res;
    }
}

    public class MultiGetStatusMock implements HttpCalloutMock {
        private Integer callCount = 0;
        public HTTPResponse respond(HTTPRequest req) {
            callCount++;
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            if (callCount == 1) {
                res.setBody('{"access_token":"mockAccessToken123","expires_in":3600}');
                res.setStatusCode(200);
            } else if (callCount == 2) {
                res.setBody(
                    '{' +
                        '"order": {' +
                            '"criteriaResult": [' +
                                '{' +
                                    '"result": "Green",' +
                                    '"resultValue": 1,' +
                                    '"name": "Proof of Use",' +
                                    '"description": "Confirmed diagnosis",' +
                                    '"criteriaType": "Proof of Use/Injury",' +
                                    '"medicalData": [' +
                                        '{ "description": "Fracture of femur", "code": "S72.001A" }' +
                                    '],' +
                                    '"prescriptionData": [' +
                                        '{ "drugGenericNameAndDosage": "Ibuprofen 400mg", "code": "RX123456" }' +
                                    ']' +
                                '}' +
                            ']' +
                        '}' +
                    '}'
                );
                res.setStatusCode(200);
            } else {
                res.setBody('{"error":"Unexpected callout"}');
                res.setStatusCode(400);
            }
            return res;
        }
    }

    public class PartialMatchMock implements HttpCalloutMock {
        private Integer count = 0;
        public HTTPResponse respond(HTTPRequest req) {
            count++;
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            if (count == 1) {
                res.setBody('{"access_token":"mockAccessToken123","expires_in":3600}');
                res.setStatusCode(200);
            } else if (count == 2) {
                res.setBody(
                    '{' +
                        '"order": {' +
                            '"criteriaResult": [' +
                                '{' +
                                    '"result": "Yellow",' +
                                    '"resultValue": 0,' +
                                    '"name": "Partial Evidence",' +
                                    '"description": "Some indication",' +
                                    '"criteriaType": "Proof of Injury"' +
                                '}' +
                            ']' +
                        '}' +
                    '}'
                );
                res.setStatusCode(200);
            }
            return res;
        }
    }

    public class NoCriteriaResultMock implements HttpCalloutMock {
        private Integer count = 0;
        public HTTPResponse respond(HTTPRequest req) {
            count++;
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            if (count == 1) {
                res.setBody('{"access_token":"mockAccessToken123","expires_in":3600}');
                res.setStatusCode(200);
            } else if (count == 2) {
                res.setBody('{"order": {}}');
                res.setStatusCode(200);
            }
            return res;
        }
    }

    @isTest
static void testCreateCaseViaApi() {
    Client__c l = [SELECT Id FROM Client__c LIMIT 1];
    Test.setMock(HttpCalloutMock.class, new MultiCalloutMock());

    Test.startTest();
   
    String result = millimanForClientObject.createCaseViaApi(l.Id);
    Test.stopTest();

  
    System.assert(result.startsWith('MOCK_ORDER_ID_'), 'Should return a dynamic orderTrackingId');

    Client__c updatedClient = [SELECT IRIX_Case_ID__c FROM Client__c WHERE Id = :l.Id];
   
    System.assertEquals(result, updatedClient.IRIX_Case_ID__c, 'Client should have the updated dynamic IRIX_Case_ID__c');
}

    @isTest
    static void testCreateCaseWhenCaseAlreadyExists() {
        Client__c l = [SELECT Id FROM Client__c LIMIT 1];
        l.IRIX_Case_ID__c = 'EXISTING_ID';
        update l;

        Test.setMock(HttpCalloutMock.class, new MultiCalloutMock());
        Test.startTest();
        String result = millimanForClientObject.createCaseViaApi(l.Id);
        Test.stopTest();

        System.assertEquals('EXISTING_ID', result, 'Should return existing Case ID');
    }

    @isTest
    static void testGetCaseStatus() {
        Client__c l = [SELECT Id FROM Client__c LIMIT 1];
        l.IRIX_Case_ID__c = 'MOCK_ORDER_ID_001';
        update l;

        Test.setMock(HttpCalloutMock.class, new MultiGetStatusMock());
        Test.startTest();
        String status = millimanForClientObject.getCaseStatus(l.IRIX_Case_ID__c, l.Id);
        Test.stopTest();

        System.assert(status.contains('Match'), 'Expected status to contain Match');
        Client__c updatedClient = [SELECT Milliman_Result__c, Medical_Match_Description__c FROM Client__c WHERE Id = :l.Id];
        System.assertEquals('Match (GREEN)', updatedClient.Milliman_Result__c, 'Should update with Match');
        System.assert(updatedClient.Medical_Match_Description__c.contains('Fracture'), 'Should include diagnosis');
    }

    @isTest
    static void testGetCaseStatusPartialMatch() {
        Client__c l = [SELECT Id FROM Client__c LIMIT 1];
        l.IRIX_Case_ID__c = 'MOCK_ORDER_ID_002';
        update l;

        Test.setMock(HttpCalloutMock.class, new PartialMatchMock());
        Test.startTest();
        String status = millimanForClientObject.getCaseStatus(l.IRIX_Case_ID__c, l.Id);
        Test.stopTest();

        System.assert(status.contains('Partial Match (YELLOW)'), 'Should detect a Partial Match');
    }

    @isTest
    static void testGetCaseStatusNoCriteriaResult() {
        Client__c l = [SELECT Id FROM Client__c LIMIT 1];
        l.IRIX_Case_ID__c = 'MOCK_NO_CRITERIA';
        update l;

        Test.setMock(HttpCalloutMock.class, new NoCriteriaResultMock());
        Test.startTest();
        String status = millimanForClientObject.getCaseStatus(l.IRIX_Case_ID__c, l.Id);
        Test.stopTest();

        System.assert(status.contains('Still in Progress'), 'Should handle missing criteriaResult');
    }

    @isTest
    static void testGetOrderTrackingId() {
        Client__c l = [SELECT Id FROM Client__c LIMIT 1];
        l.IRIX_Case_ID__c = 'TEST_TRACKING_123';
        update l;

        String result = millimanForClientObject.getOrderTrackingId(l.Id);
        System.assertEquals('TEST_TRACKING_123', result, 'Should return correct IRIX Case ID');
    }

    public class CreateCaseApiErrorMock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            if (req.getEndpoint().contains('oauth')) {
                res.setBody('{"access_token":"mockAccessToken123","expires_in":3600}');
                res.setStatusCode(200);
            } else if (req.getEndpoint().contains('create')) {
                res.setBody('{"errorCode": "E4001", "errorMessage": "Invalid Field", "errorTrackingId": "TRACK123"}');
                res.setStatusCode(400);
            }
            return res;
        }
    }


    public class CreateCaseApiRawErrorMock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            if (req.getEndpoint().contains('oauth')) {
                res.setBody('{"access_token":"mockAccessToken123","expires_in":3600}');
                res.setStatusCode(200);
            } else if (req.getEndpoint().contains('create')) {
                res.setHeader('Content-Type', 'text/html');
                res.setBody('<h1>Server Error</h1>');
                res.setStatusCode(500);
            }
            return res;
        }
    }
  
    public class NoMatchMock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
             if (req.getEndpoint().contains('oauth')) {
                res.setBody('{"access_token":"mockAccessToken123","expires_in":3600}');
                res.setStatusCode(200);
            } else if (req.getEndpoint().contains('get')) {
                 res.setBody(
                    '{"order":{"criteriaResult":[{"result":"Grey","resultValue":0,"name":"No Match Found","description":"No relevant data found","criteriaType":"Informational"}]}}'
                );
                res.setStatusCode(200);
            }
            return res;
        }
    }
     
 
public class YellowMatchComplexMock implements HttpCalloutMock {
    public HTTPResponse respond(HTTPRequest req) {
        HttpResponse res = new HttpResponse();
        res.setHeader('Content-Type', 'application/json');
        String endpoint = req.getEndpoint();

        if (endpoint.contains('oauth')) {
            res.setBody('{"access_token":"mockAccessToken123","expires_in":3600}');
            res.setStatusCode(200);
        } else if (endpoint.contains('get')) {
            res.setBody(
                '{' +
                    '"order": {' +
                        '"criteriaResult": [' +
                            '{' +
                                '"result": "Yellow",' +
                                '"resultValue": 0,' +
                                '"name": "Complex Partial Evidence",' +
                                '"description": "Data with missing parts",' +
                                '"criteriaType": "Proof of Injury",' +
                                '"medicalData": [' +
                                    '{ "description": "Sprain", "code": null },' +
                                    '{ "description": null, "code": "K29.1" }' +
                                '],' +
                                '"prescriptionData": [' +
                                    '{ "drugGenericNameAndDosage": "Aspirin", "code": null },' +
                                    '{ "drugGenericNameAndDosage": null, "code": "RX999" }' +
                                ']' +
                            '}' +
                        ']' +
                    '}' +
                '}'
            );
            res.setStatusCode(200);
        } else {
        
            res.setBody('{"error":"Mock could not handle endpoint: ' + endpoint + '"}');
            res.setStatusCode(404);
            res.setStatus('Not Found');
        }
        return res;
    }
}

@isTest
static void testGetCaseStatusYellowMatchAllBranches() {
    Client__c l = [SELECT Id FROM Client__c LIMIT 1];
    l.IRIX_Case_ID__c = 'MOCK_COMPLEX_YELLOW';
    update l;

   
    Test.setMock(HttpCalloutMock.class, new GetStatusComplexMock());

    Test.startTest();
    String status = millimanForClientObject.getCaseStatus(l.IRIX_Case_ID__c, l.Id);
    Test.stopTest();


    System.assert(status.contains('Partial Match (YELLOW)'), 'Should be a Partial Match');
    System.assert(status.contains('Medical Descriptions: Sprain'), 'Should include medical description with no code');
    System.assert(status.contains('Prescription Descriptions: Aspirin'), 'Should include prescription with no code');
    

    Client__c updatedClient = [SELECT Milliman_Result__c, Medical_Match_Description__c, Prescription_Match_Description__c FROM Client__c WHERE Id = :l.Id];
    System.assertEquals('Partial Match (YELLOW)', updatedClient.Milliman_Result__c, 'Result field on record is incorrect.');
    System.assertEquals('Sprain', updatedClient.Medical_Match_Description__c, 'Medical description on record is incorrect.');
    System.assertEquals('Aspirin', updatedClient.Prescription_Match_Description__c, 'Prescription description on record is incorrect.');
}
    
    @isTest
static void testGetCaseStatusDmlFailure() {
    Client__c l = [SELECT Id, IRIX_Case_ID__c FROM Client__c LIMIT 1];
    l.IRIX_Case_ID__c = 'MOCK_FOR_DML_FAIL';
    update l;
    Test.setMock(HttpCalloutMock.class, new MultiGetStatusMock());
    Id nonExistentId = 'a00000000000000AAA'; 
    Boolean exceptionThrown = false;

    Test.startTest();
    try {
        millimanForClientObject.getCaseStatus(l.IRIX_Case_ID__c, nonExistentId);
    } catch (AuraHandledException e) {
        exceptionThrown = true;
    }
    Test.stopTest();

    System.assert(exceptionThrown, 'An AuraHandledException was expected but not thrown.');
    
    Client__c clientAfterTest = [SELECT Milliman_Result__c FROM Client__c WHERE Id = :l.Id];
    System.assertEquals(null, clientAfterTest.Milliman_Result__c, 'The client record should not have been updated.');
}
    
public class GetStatusComplexMock implements HttpCalloutMock {
    private Integer calloutCount = 0;

    public HTTPResponse respond(HTTPRequest req) {
        calloutCount++;
        HttpResponse res = new HttpResponse();
        res.setHeader('Content-Type', 'application/json');

        if (calloutCount == 1) {

            res.setBody('{"access_token":"mockAccessToken123","expires_in":3600}');
            res.setStatusCode(200);
        } else if (calloutCount == 2) {

            res.setBody(
                '{' +
                    '"order": {' +
                        '"criteriaResult": [' +
                            '{' +
                                '"result": "Yellow",' +
                                '"resultValue": 0,' +
                                '"name": "Complex Partial Evidence",' +
                                '"description": "Data with missing parts",' +
                                '"criteriaType": "Proof of Injury",' +
                                '"medicalData": [' +
                                    '{ "description": "Sprain", "code": null }' +
                                '],' +
                                '"prescriptionData": [' +
                                    '{ "drugGenericNameAndDosage": "Aspirin", "code": null }' +
                                ']' +
                            '}' +
                        ']' +
                    '}' +
                '}'
            );
            res.setStatusCode(200);
        } else {
            res.setBody('{"error":"Unexpected callout number: ' + calloutCount + '"}');
            res.setStatusCode(500);
        }
        return res;
    }
}
   
}