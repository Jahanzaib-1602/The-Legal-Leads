public class ExternalPatientsWebhookRetryQueueable implements Queueable {

    private String patientId;
    private String newStatus;
    private Integer retryCount;

    @TestVisible private static Integer MAX_RETRIES = 10;

    // Constructor for first attempt
    public ExternalPatientsWebhookRetryQueueable(String patientId, String status) {
        this.patientId = patientId;
        this.newStatus = status;
        this.retryCount = 0;
    }
    
    // Private constructor for the subsequent retries
    @TestVisible
    private ExternalPatientsWebhookRetryQueueable(String patientId, String status, Integer retryCount) {
        this.patientId = patientId;
        this.newStatus = status;
        this.retryCount = retryCount;
    }

    public void execute(QueueableContext context) {
        System.debug('ExternalPatientsWebhookRetryQueueable started for patient: ' + this.patientId + '. Attempt #' + (this.retryCount + 1));

        List<Lead> leads = [
            SELECT Id, External_Patient_Status__c 
            FROM Lead 
            WHERE External_Patient_ID__c = :this.patientId 
            LIMIT 1
        ];

        if (!leads.isEmpty()) {
            // SUCCESS: The Lead was found.
            Lead leadToUpdate = leads[0];
            leadToUpdate.External_Patient_Status__c = this.newStatus;
            update leadToUpdate;
            System.debug('ExternalPatientsWebhookRetryQueueable SUCCESS: Updated Lead ' + leadToUpdate.Id + ' to status ' + this.newStatus);
        } else {
            // FAILURE: The Lead was not found yet.
            if (this.retryCount < MAX_RETRIES) {
                
                System.debug('Lead not found. Enqueuing another retry attempt.');
                
                // Only enqueue the next job if *not* in a test
                if (!Test.isRunningTest()) {
                    ExternalPatientsWebhookRetryQueueable nextAttempt = new ExternalPatientsWebhookRetryQueueable(this.patientId, this.newStatus, this.retryCount + 1);
                    System.enqueueJob(nextAttempt);
                }
                
            } else {
                System.debug('ExternalPatientsWebhookRetryQueueable FAILED: Max retries exceeded for patientId: ' + this.patientId);
            }
        }
    }
}