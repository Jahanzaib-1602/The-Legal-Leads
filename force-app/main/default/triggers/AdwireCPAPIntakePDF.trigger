trigger AdwireCPAPIntakePDF on Client__c (after insert, after update) {
    try{
        /*
        List<Client__c> clientsToProcess = new List<Client__c>();
        
        List<Id> firmId = new List<Id>();
        
        for (Client__c client : Trigger.new) {
            firmId.add(client.Firm2__c);
        }
        
        List<Account> firms = new List<Account>([SELECT Name FROM Account WHERE Id IN :firmId]);
        
        Id accountId = null;
        for(Account acc: firms){
            if(acc.Name == 'Adwire Media Inc.') accountId = acc.Id;
        }
        //String name = '';
        if(firms.size()!=0)
        {
        
        //Integer counter = 0;
        // Check if the inserted record has a Firm__c value of Adwire Media Inc.
        for (Client__c client : Trigger.new) {
            //name = firms[counter].Name;
            //if (client.Firm2__c == '0018a00001vzT7QAAU' && client.Campaign_type__c == 'CPAP') {
            //if (name == 'Adwire Media Inc.' && client.Campaign_type__c == 'CPAP') {
            if (accountId!= null && client.Firm2__c == accountId && client.Campaign_type__c == 'CPAP') {
                clientsToProcess.add(client);
            }
            //counter++;
        }
        }
        
        if (!clientsToProcess.isEmpty()) {
            // Call the Apex class to attach the PDF
            List<Id> clientIds = new List<Id>();
            for (Client__c client : clientsToProcess) {
                clientIds.add(client.Id);
            }
            
            IntakePdfAdwireCPAP.pdfAttachPara(clientIds);
        }
*/
        Integer x = 1;
    }
    catch(DmlException e) {
        System.debug('The following exception has occurred: ' + e.getMessage());
    }
}