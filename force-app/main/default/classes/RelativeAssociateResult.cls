/**
 * ==============================================================================
 * @Project Name: Idverify Progress Bar STEP 8
 * @File Name: RelativeAssociateResult.cls
 * @Description: Class to Handle making a call to the Relative Associate API
 *               for Idverify system.
 * @author: Alejandro Bernal
 * @modified By: Alejandro Bernal
 * @modification counter: 1
 * @Last Modified On: September 18, 2025
 * @Modification Log: This class will run on the Client Level, Updated the code
 *                    to accept Client record to build query parameters.
 *==============================================================================
 *    Date    |      Author      |  Version
 *==============================================================================
 * 09/18/2025 | Alejandro Bernal |  Initial Version 1.0
 *==============================================================================
 **/
public with sharing class RelativeAssociateResult implements Queueable, Database.AllowsCallouts {
  private String endpoint;
  private String authToken;
  private Map<String, Object> postData;
  private Id clientId;

  // Constructor
  public RelativeAssociateResult(
    Map<String, Object> postData,
    Id clientId,
    Client__c clientRecord
  ) {
    this.endpoint = buildEndpointWithQueryParams(clientRecord);
    this.authToken = System.Label.ID_Verify_Auth_Token;
    this.postData = postData;
    this.clientId = clientId;
  }

  // Helper method to build endpoint with conditional query parameters
  private String buildEndpointWithQueryParams(Client__c clientRecord) {
    String baseEndpoint = System.Label.Relative_and_Associates_API;

    // Check if mongo_id exists and is not null
    if (String.isNotBlank(clientRecord.mongo_id__c)) {
      baseEndpoint += '?raw_response_id=' + clientRecord.mongo_id__c;
    }

    return baseEndpoint;
  }

  // The execute method to call the Relative Associate API
  public void execute(QueueableContext context) {
    try {
      // Debug the payload before sending
      System.debug('Relative Associate API Payload: ' + JSON.serializePretty(postData));

      Http http = new Http();
      HttpRequest request = new HttpRequest();
      request.setEndpoint(endpoint);
      request.setMethod('POST');
      request.setHeader('Content-Type', 'application/json');
      request.setHeader('Authorization', 'Bearer ' + authToken);
      request.setTimeout(120000);

      // Serialize the postData map to JSON
      request.setBody(JSON.serialize(postData));

      HttpResponse response = http.send(request);

      System.debug('Relative Associate API Response Status: ' + response.getStatusCode());
      System.debug('Relative Associate API Response Body: ' + response.getBody());

      // Process the response and update Client record if successful
      if (response.getStatusCode() == 200 && clientId != null) {
        updateResponseAndUpdateClient(response.getBody());
      }
    } catch (Exception e) {
      System.debug('Relative Associate API callout failed: ' + e.getMessage());
    }
  }

  // Static method to enqueue the job with data from a Client record
  @TestVisible
  public static void startFromClientRecord(Id clientId) {
    try {
      // Query the Client record with required fields
      Client__c client = [
        SELECT Id, vis_unique_id__c, mongo_id__c, mongo_status_message__c
        FROM Client__c
        WHERE Id = :clientId
        LIMIT 1
      ];

      // Build the postData map using Client record fields
      Map<String, Object> postData = buildPayloadFromClient(client);

      // Enqueue the job with Client ID and Client record for query parameter building
      System.enqueueJob(new RelativeAssociateResult(postData, clientId, client));
    } catch (Exception e) {
      System.debug(
        'Error starting Relative Associate Verification from Client record: ' + e.getMessage()
      );
    }
  }

  // Helper method to build payload from Client record
  private static Map<String, Object> buildPayloadFromClient(Client__c clientRecord) {
    Map<String, Object> postData = new Map<String, Object>();

    // Use vis_unique_id__c if it exists, otherwise use hardcoded value
    if (String.isNotBlank(clientRecord.vis_unique_id__c)) {
      postData.put('unique_id', clientRecord.vis_unique_id__c);
      System.debug('Using vis_unique_id__c from Client: ' + clientRecord.vis_unique_id__c);
    } else {
      // postData.put('unique_id', '001073608622'); // Fallback to hardcoded value
      System.debug('No vis_unique_id__c found');
    }

    return postData;
  }

  // Method to process API response and update Client record
  private void updateResponseAndUpdateClient(String responseBody) {
    try {
      // Parse the JSON response
      Map<String, Object> responseData = (Map<String, Object>) JSON.deserializeUntyped(
        responseBody
      );

      // Extract MongoDB message from response
      String mongoMessage = extractMongoMessage(responseData);

      // Update Client with MongoDB message if found
      if (String.isNotBlank(mongoMessage)) {
        updateClientMongoMessage(clientId, mongoMessage);
        System.debug('Client record updated successfully with MongoDB message');

        // Update Progress__c Step 8 status to Completed
        updateProgressStep8Status(
          clientId,
          'Completed',
          'Relative Associate verification completed successfully. MongoDB message: ' + mongoMessage
        );
      } else {
        System.debug('No MongoDB message found in response');
        // Update Progress__c Step 8 status to Completed but with different note
        updateProgressStep8Status(
          clientId,
          'Completed',
          'Relative Associate verification completed successfully.'
        );
      }
    } catch (Exception e) {
      System.debug('Error processing Relative Associate response: ' + e.getMessage());
      // Update Progress__c Step 8 status to Error
      updateProgressStep8Status(
        clientId,
        'Error',
        'Error processing Relative Associate response: ' + e.getMessage()
      );
    }
  }

  // Extract MongoDB message from response
  private static String extractMongoMessage(Map<String, Object> responseData) {
    if (responseData == null || !responseData.containsKey('mongodb_details')) {
      System.debug('No mongodb_details found in response');
      return '';
    }

    Map<String, Object> mongoDetails = (Map<String, Object>) responseData.get('mongodb_details');
    if (mongoDetails == null || !mongoDetails.containsKey('message')) {
      System.debug('No message found in mongodb_details');
      return '';
    }

    String message = (String) mongoDetails.get('message');
    System.debug('Extracted MongoDB message: ' + message);
    return message != null ? message : '';
  }

  // Update Client record with MongoDB message
  private static void updateClientMongoMessage(Id clientId, String mongoMessage) {
    try {
      Client__c clientToUpdate = new Client__c(
        Id = clientId,
        mongo_status_message__c = mongoMessage
      );

      update clientToUpdate;
      System.debug('Updated Client ' + clientId + ' with MongoDB message: ' + mongoMessage);
    } catch (Exception e) {
      System.debug('Error updating Client with MongoDB message: ' + e.getMessage());
    }
  }

  private static void updateProgressStep8Status(Id clientId, String status, String notes) {
    try {
      Progress__c progressToUpdate = [
        SELECT Id, Step_8_Status__c, Step_8_Notes__c
        FROM Progress__c
        WHERE Client__c = :clientId
        LIMIT 1
      ];

      progressToUpdate.Step_8_Status__c = status;
      progressToUpdate.Step_8_Notes__c =
        notes +
        ' - ' +
        DateTime.now().format('MM/dd/yyyy HH:mm:ss');

      update progressToUpdate;
      System.debug('Updated Progress Step 8 - Status: ' + status + ', Notes: ' + notes);
    } catch (Exception e) {
      System.debug('Error updating Progress Step 8 status: ' + e.getMessage());
    }
  }
}