/**
 * ==============================================================================
 * @Project Name: Id Verify Progress Bar Step 8 Handler
 * @File Name: HandleLeadToClientProgressBar.cls
 * @Description: Class to handle assigning the lead progress bar to client.
 *               This class is Flow Triggered class.
 * @author: Alejandro Bernal
 * @modified By:
 * @modification counter: 0
 * @Last Modified On: September 18, 2025
 * @Modification Log:
 *==============================================================================
 *    Date    |      Author      |  Version
 *==============================================================================
 * 09/18/2025 | Alejandro Bernal |  Initial Version 1.0
 *==============================================================================
 **/
public with sharing class HandleLeadToClientProgressBar {
  @InvocableMethod(label='Move Progress from Lead to Client and Run Relative Associate')
  public static void handleProgress(List<Request> requests) {
    for (Request req : requests) {
      try {
        // Get Existing Progress using the progressId from the Lead
        Progress__c progress = [
          SELECT Id, Step_8_Status__c, Step_8_Notes__c, Prospect__c, Client__c
          FROM Progress__c
          WHERE Id = :req.progressId
          LIMIT 1
        ];

        // Map the Client__c  id to the progress record(moving the lead to client data)
        progress.Client__c = req.clientId;
        // progress.Prospect__c = null; // Clear the Prospect__c field
        update progress;

        // Get the existing progress status using the progress Controller
        Progress__c existingProgress = ProgressController.getExistingProgress(req.clientId);

        if (existingProgress != null) {
          System.debug('Existing Progress found for Client: ' + existingProgress.Id);

          // run the relative associate logic
          RelativeAssociateResult.startFromClientRecord(req.clientId);
          // Update of Status will now be handled in the RelativeAssociateResult class
        } else {
          System.debug('No existing Progress found for Client: ' + req.clientId);
        }
      } catch (Exception e) {
        System.debug('Error in HandleLeadToClientProgressBar: ' + e.getMessage());
        // Optionally update progress with error status
        try {
          Progress__c errorProgress = [
            SELECT Id
            FROM Progress__c
            WHERE Id = :req.progressId
            LIMIT 1
          ];
          errorProgress.Step_8_Status__c = 'Error';
          errorProgress.Step_8_Notes__c = 'Error during client mapping: ' + e.getMessage();
          update errorProgress;
        } catch (Exception updateError) {
          System.debug('Error updating progress with error status: ' + updateError.getMessage());
        }
      }
    }
  }

  public class Request {
    @InvocableVariable(required=true)
    public Id progressId;
    @InvocableVariable(required=true)
    public Id clientId;
    @InvocableVariable(required=false)
    public Id leadId;
  }
}