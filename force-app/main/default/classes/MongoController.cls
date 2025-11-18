public with sharing class MongoController {
  // this is only for testing we have to change this for PROD
  // This will be the main record service on the VPS
  // TEST
  private static final String BASE_URL = System.Label.VPS_BASE_URL;

  @AuraEnabled
  public static Map<String, Object> saveRawReport(String recordId, String jsonPayload) {
    try {
      // Make the HTTP callout to MongoDB
      HttpRequest req = new HttpRequest();
      req.setEndpoint(BASE_URL + '/mongo/save_raw_report');
      req.setMethod('POST');
      req.setHeader('Content-Type', 'application/json');
      req.setBody(jsonPayload);

      Http http = new Http();
      HttpResponse res = http.send(req);

      // Create a response map that we'll return to the client
      Map<String, Object> response = new Map<String, Object>();

      if (res.getStatusCode() == 200) {
        // Log the response for debugging
        System.debug('MongoDB response body: ' + res.getBody());

        try {
          // Try to parse the response
          Map<String, Object> responseMap = (Map<String, Object>) JSON.deserializeUntyped(
            res.getBody()
          );

          // Add all fields from MongoDB response to our response
          response.putAll(responseMap);

          // Update the Lead record with MongoDB ID
          String mongoId = (String) responseMap.get('_id');
          if (recordId != null && mongoId != null) {
            Lead leadToUpdate = new Lead(Id = recordId, mongo_id__c = mongoId);
            update leadToUpdate;
            response.put('leadUpdated', true);
          }
        } catch (Exception e) {
          // If parsing fails, return the response as a string
          response.put('status', 'error');
          response.put('message', 'Failed to parse MongoDB response');
          response.put('rawResponse', res.getBody());
          response.put('parseError', e.getMessage());
        }
      } else {
        response.put('status', 'error');
        response.put('statusCode', res.getStatusCode());
        response.put('message', 'Failed to save raw report');
        response.put('rawResponse', res.getBody());
      }

      return response;
    } catch (Exception e) {
      Map<String, Object> errorResponse = new Map<String, Object>();
      errorResponse.put('status', 'error');
      errorResponse.put('message', 'Error in saveRawReport: ' + e.getMessage());
      return errorResponse;
    }
  }

  // Update Raw Report by MongoDB ID
  @AuraEnabled
  public static String updateRawReportById(String mongoId, String jsonPayload) {
    try {
      HttpRequest req = new HttpRequest();
      req.setEndpoint(BASE_URL + '/mongo/update_raw_report_by_id/' + mongoId);
      req.setMethod('POST');
      req.setHeader('Content-Type', 'application/json');
      req.setBody(jsonPayload);
      req.setTimeout(120000); // 2 minute timeout for medical reports

      Http http = new Http();
      HttpResponse res = http.send(req);

      System.debug('MongoDB API Response Status: ' + res.getStatusCode());
      System.debug('MongoDB API Response Body: ' + res.getBody());

      if (res.getStatusCode() == 200) {
        return res.getBody(); // Contains update message
      } else {
        String errorMessage = 'HTTP ' + res.getStatusCode() + ': ' + res.getBody();
        System.debug('MongoDB API Error: ' + errorMessage);
        throw new CalloutException('Failed to update raw report: ' + errorMessage);
      }
    } catch (System.CalloutException ce) {
      System.debug('Callout exception in updateRawReportById: ' + ce.getMessage());
      throw ce;
    } catch (Exception e) {
      System.debug('General exception in updateRawReportById: ' + e.getMessage());
      throw new CalloutException('MongoDB update failed: ' + e.getMessage());
    }
  }
}