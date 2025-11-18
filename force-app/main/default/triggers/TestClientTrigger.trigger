trigger TestClientTrigger on Client__c (after update, after insert) {
    try {
        // Define the firm name as a constant
        String FIRM_NAME = 'Omega Law Group, PC';

        List<Client__c> clientsToUpdate = new List<Client__c>();
        List<Id> clientIds = new List<Id>();

        // Query the Account record with the Firm Name
        Account firmAccount = [SELECT Id FROM Account WHERE Name = :FIRM_NAME LIMIT 1];

        // Check if the Account record was found
        if (firmAccount != null) {
            String firmID = firmAccount.Id;

            // Iterate over the trigger records and collect the clientIds
            for (Client__c client : Trigger.new) {
                if (client.Firm2__c == firmID && String.isBlank(client.Salesforce_Response__c) && client.Create_lead_in_Salesforce__c) {
                    clientIds.add(client.Id);
                }
            }

            // Call the OmegaLawMVA createOmegaLawMVA method asynchronously
            if (!clientIds.isEmpty()) {
                OmegaLawMVA.createOmegaLawMVA(clientIds);
            }
        } else {
            System.debug('Firm Account not found with name: ' + FIRM_NAME);
        }
    } catch (DmlException e) {
        System.debug('The following exception has occurred: ' + e.getMessage());
    }
}