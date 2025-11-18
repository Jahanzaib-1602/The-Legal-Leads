public with sharing class ContactSupportController {
    @AuraEnabled
    public static String createSupportCase(Id clientId, String reason, String supportReason, List<String> fileNames, List<Id> documentIds) {
        
        
        String id;
        String vendor;
        String order;
        List<Client__c> client = [SELECT Id, Name, Vendor_Lead_Order__c, Vendor__c  FROM Client__c WHERE Id = :clientId LIMIT 1];
        
        if(client.size() == 0){
            List<Lead> lead = [SELECT Id, Name, Vendor_Lead_Order__c, Vendor__c FROM Lead WHERE Id =: clientId LIMIT 1];
            if(lead.size() == 0){
                return 'Failed to create case no such prospect';
            }
            id = lead[0].Id;
            vendor = lead[0].Vendor__c;
            order = lead[0].Vendor_Lead_Order__c;
            System.debug('here lead: '+ lead);
        }
        else{
            id = client[0].Id;
        	vendor = client[0].Vendor__c;
        	order = client[0].Vendor_Lead_Order__c;
        }
        System.debug('support: '+ id);
        System.debug('support: '+ vendor);
        System.debug('support: '+ order);
        
        Case newCase = new Case();

        System.debug(UserInfo.getUserEmail());
        newCase.Email__c = UserInfo.getUserEmail();
        newCase.requester__c = UserInfo.getName();
        newCase.Reason__c = reason;//'REPLACEMENT REQUESTS';
        newCase.Description = supportReason;
        if(client.size()==0){
            newCase.Prospect_Name__c = id;
        }
        else{
        	newCase.Lead_Name__c = id; //client.Id;
        }
        newCase.AccountId = vendor;//client.Vendor__c;
        newCase.Lead_Order__c = order; //client.Vendor_Lead_Order__c;
        newCase.Status = 'New';

        insert newCase;

        if (fileNames != null && documentIds != null && fileNames.size() == documentIds.size()) {
            
            // Create ContentDocumentLinks to associate the ContentVersions with the Case
            List<ContentDocumentLink> documentLinks = new List<ContentDocumentLink>();
            for (String documentId : documentIds) {
                ContentDocumentLink link = new ContentDocumentLink();
                link.ContentDocumentId = documentId;
                link.LinkedEntityId = newCase.Id;
                link.ShareType = 'V'; // 'V' for sharing with all users
                link.Visibility = 'AllUsers'; 

                documentLinks.add(link);
            }

            // Insert the ContentDocumentLinks
            insert documentLinks;
        }


        return 'Support Case created successfully';
    }
}