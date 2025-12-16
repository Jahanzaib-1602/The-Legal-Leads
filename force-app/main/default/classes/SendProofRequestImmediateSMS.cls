public with sharing class SendProofRequestImmediateSMS {
    @InvocableMethod(label='Send SMS Immediately' description='Sends SMS Immediately')
    public static void sendSmsRequest1(List<RequestInput> inputs) {

        if (inputs != null && !inputs.isEmpty()) {
            RequestInput input = inputs[0];
            MedicalProofRequestQueueable queueableJob = new MedicalProofRequestQueueable(input.recordId);
            System.enqueueJob(queueableJob);
        }
    }

      public class RequestInput {
        @InvocableVariable(required=true)
        public Id recordId;
    }
}