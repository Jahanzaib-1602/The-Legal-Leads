public with sharing class SendProofRequestImmediate {
    @InvocableMethod(label='Send Follow-up Email Immediately' description='Sends email Immediately')
    public static void sendProofRequest1(List<MedicalProofRequestService.RequestInput> inputs) {
        for (MedicalProofRequestService.RequestInput input : inputs) {
            MedicalProofRequestService.sendEmailWithProtection1(
                input.leadId, input.templateDeveloperName
            );
        }
    }
}