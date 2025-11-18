@RestResource(urlMapping='/patientStatus/*')
global with sharing class PatientStatusWebhook {

    private class WebhookPayload {
        public String patientId;
        public String status;
    }

    @HttpPost
    global static void handleStatusUpdate() {
        RestRequest request = RestContext.request;
        String requestBody = request.requestBody.toString();

        try {
            WebhookPayload payload = (WebhookPayload) JSON.deserialize(requestBody, WebhookPayload.class);
            
            if (String.isNotBlank(payload.patientId) && String.isNotBlank(payload.status)) {
                List<Lead> leads = [
                    SELECT Id FROM Lead 
                    WHERE External_Patient_ID__c = :payload.patientId 
                    LIMIT 1
                ];

                if (!leads.isEmpty()) {
                    // Lead found on the first try. Update it immediately.
                    Lead leadToUpdate = new Lead(
                        Id = leads[0].Id,
                        External_Patient_Status__c = payload.status
                    );
                    update leadToUpdate;
                } else {
                    // Lead NOT found. Race condition: Should now run the ExternalPatientsWebhookRetryQueueable class
                    // Launching the retry job to handle it in the background.
                    System.debug('Webhook received but Lead not found yet. Starting ExternalPatientsWebhookRetryQueueable job.');
                    ExternalPatientsWebhookRetryQueueable retryJob = new ExternalPatientsWebhookRetryQueueable(payload.patientId, payload.status);
                    System.enqueueJob(retryJob);
                }

                RestContext.response.statusCode = 200;

            } else {
                RestContext.response.statusCode = 400; // Bad Request
            }
        } catch (Exception e) {
            System.debug('Error in PatientStatusWebhook: ' + e.getMessage());
            RestContext.response.statusCode = 500; // Server Error
        }
    }
}