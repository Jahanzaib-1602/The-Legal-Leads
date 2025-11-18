trigger AdwireHairProductsIntakePDF on Client__c (after insert, after update) {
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
        if(firms.size()!=0)
        {
        

        for (Client__c client : Trigger.new) {
     
            if (accountId!= null && client.Firm2__c == accountId && client.Campaign_type__c == 'Hair Products') {
                clientsToProcess.add(client);
                System.debug('Trigger is good.');
            }

        }
        }
        
        if (!clientsToProcess.isEmpty()) {
            // Call the Apex class to attach the PDF
            List<Id> clientIds = new List<Id>();
            for (Client__c client : clientsToProcess) {
                clientIds.add(client.Id);
            }
            
            IntakePdfAdwireHairProducts.pdfAttachHair(clientIds);
        }
        */
        Integer a = 1;
    }
    catch(DmlException e) {
        System.debug('The following exception has occurred: ' + e.getMessage());
    }
}