@isTest
global class DNCCheckMock implements HttpCalloutMock {
    private Boolean isSuccess;
    private String phoneNumber;
    private String responseCode;
    private String responseReason;

    // Constructor to set mock parameters
    public DNCCheckMock(Boolean isSuccess, String phoneNumber, String responseCode, String responseReason) {
        this.isSuccess = isSuccess;
        this.phoneNumber = phoneNumber;
        this.responseCode = responseCode;
        this.responseReason = responseReason;
    }

    public HTTPResponse respond(HTTPRequest req) {
        HttpResponse res = new HttpResponse();
        String endpoint = req.getEndpoint();

        // Check if the request is for the external DNC service (dncscrub.com)
        if (endpoint.contains('dncscrub.com')) {
            if (isSuccess) {
                res.setStatusCode(200);
                // Mock the external DNC service response
                res.setBody(phoneNumber + ',' + responseCode + ',,' + responseReason + ',,');
            } else {
                res.setStatusCode(400);
                res.setBody('Error');
            }
        }
        // Check if the request is for the internal DNC service (ping.expressmarketinginc.com)
        else if (endpoint.contains('ping.expressmarketinginc.com')) {
            if (isSuccess) {
                res.setStatusCode(200);
                // Mock the internal DNC service response
                res.setBody('{"DNC":false}');  // Internal DNC passes
            } else {
                res.setStatusCode(400);
                res.setBody('{"DNC":true}');  // Internal DNC fails
            }
        }
        // Check if the request is for the Blacklist Alliance API (blacklistalliance.net)
        else if (endpoint.contains('blacklistalliance.net')) {
            if (phoneNumber == '9999999999') { // Simulate blacklisted number
                res.setStatusCode(200);
                res.setBody('{"status": "success", "message": "Blacklisted", "code": "anti-telemarketing,plaintiff-secondary", "phone": "' + phoneNumber + '", "results": 1, "scrubs": true}');
            } else { // Simulate good number
                res.setStatusCode(200);
                res.setBody('{"status": "success", "message": "Good", "code": "none", "phone": "' + phoneNumber + '", "results": 0, "scrubs": true}');
            }
        }
        // Return error for unrecognized endpoints
        else {
            res.setStatusCode(404);
            res.setBody('{"error": "Endpoint not mocked"}');
        }

        return res;
    }
}