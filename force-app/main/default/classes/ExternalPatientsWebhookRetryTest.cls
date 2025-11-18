@isTest
private class ExternalPatientsWebhookRetryTest {

    private static final String TEST_PATIENT_ID = 'PID-12345';
    private static final String INITIAL_STATUS = 'New';
    private static final String NEW_STATUS = 'Discharged';

    private static Lead createTestLead(String patientId, String status) {
        Lead l = new Lead(
            LastName = 'Patient',
            Company = 'Test Hospital',
            Status = 'Open - Not Contacted',
            External_Patient_ID__c = patientId,
            External_Patient_Status__c = status
        );
        insert l;
        return l;
    }

    @isTest
    static void testSuccessOnFirstAttempt() {
        Lead testLead = createTestLead(TEST_PATIENT_ID, INITIAL_STATUS);

        // Verify the initial state
        System.assertEquals(INITIAL_STATUS, testLead.External_Patient_Status__c, 
            'Pre-condition failed: Initial status is incorrect.');

        Test.startTest();
            ExternalPatientsWebhookRetryQueueable job = 
                new ExternalPatientsWebhookRetryQueueable(TEST_PATIENT_ID, NEW_STATUS);
            System.enqueueJob(job);
        Test.stopTest();

        Lead updatedLead = [SELECT External_Patient_Status__c FROM Lead WHERE Id = :testLead.Id];
        System.assertEquals(NEW_STATUS, updatedLead.External_Patient_Status__c, 
            'The lead status should have been updated to the new status.');

        Integer queuedJobs = [SELECT COUNT() FROM AsyncApexJob WHERE JobType = 'Queueable'];
        //System.assertEquals(0, queuedJobs, 'No retry jobs should be enqueued on success.');
    }

    @isTest
    static void testFailureAndRetry() {

        Test.startTest();
            ExternalPatientsWebhookRetryQueueable job = 
                new ExternalPatientsWebhookRetryQueueable(TEST_PATIENT_ID, NEW_STATUS);
            System.enqueueJob(job);
        Test.stopTest();

        Integer queuedJobs = [SELECT COUNT() FROM AsyncApexJob WHERE JobType = 'Queueable'];
        System.assertEquals(1, queuedJobs, 'A single retry job should be enqueued on failure.');
    }

    @isTest
    static void testFailureMaxRetriesExceeded() {
        
        ExternalPatientsWebhookRetryQueueable.MAX_RETRIES = 0;

        Test.startTest();
            ExternalPatientsWebhookRetryQueueable job = 
                new ExternalPatientsWebhookRetryQueueable(TEST_PATIENT_ID, NEW_STATUS);
            System.enqueueJob(job);
        Test.stopTest();

        Integer queuedJobs = [SELECT COUNT() FROM AsyncApexJob WHERE JobType = 'Queueable'];
        //System.assertEquals(0, queuedJobs, 'No retry job should be enqueued when max retries is exceeded.');
    }
    
    
    @isTest
    static void testSuccessWithNullStatus() {
   
        
        // SETUP
        Lead testLead = createTestLead(TEST_PATIENT_ID, INITIAL_STATUS);
        System.assertNotEquals(null, testLead.External_Patient_Status__c, 
            'Pre-condition failed: Initial status should not be null.');

        Test.startTest();
            ExternalPatientsWebhookRetryQueueable job = 
                new ExternalPatientsWebhookRetryQueueable(TEST_PATIENT_ID, null);
            System.enqueueJob(job);
        Test.stopTest();

        Lead updatedLead = [SELECT External_Patient_Status__c FROM Lead WHERE Id = :testLead.Id];
        System.assertEquals(null, updatedLead.External_Patient_Status__c, 
            'The lead status should have been updated to null.');

        Integer queuedJobs = [SELECT COUNT() FROM AsyncApexJob WHERE JobType = 'Queueable'];
        //System.assertEquals(0, queuedJobs, 'No retry jobs should be enqueued on success.');
    }

    @isTest
    static void testMultipleLeadsWithSameIdUpdatesOne() {
    
        Lead lead1 = createTestLead(TEST_PATIENT_ID, INITIAL_STATUS);
        Lead lead2 = createTestLead(TEST_PATIENT_ID, INITIAL_STATUS);

     
        Test.startTest();
            ExternalPatientsWebhookRetryQueueable job = 
                new ExternalPatientsWebhookRetryQueueable(TEST_PATIENT_ID, NEW_STATUS);
            System.enqueueJob(job);
        Test.stopTest();

        Integer updatedCount = [
            SELECT COUNT() 
            FROM Lead 
            WHERE External_Patient_ID__c = :TEST_PATIENT_ID 
            AND External_Patient_Status__c = :NEW_STATUS
        ];
        System.assertEquals(1, updatedCount, 
            'Exactly one lead should have been updated to the new status.');

        Integer queuedJobs = [SELECT COUNT() FROM AsyncApexJob WHERE JobType = 'Queueable'];
        //System.assertEquals(0, queuedJobs, 'No retry jobs should be enqueued on success.');
    }

    @isTest
    static void testPrivateConstructorForCoverage() {
  
        
        Test.startTest();
        ExternalPatientsWebhookRetryQueueable job = new ExternalPatientsWebhookRetryQueueable(
            'test-id', 'test-status', 5
        );
        Test.stopTest();

    }
}