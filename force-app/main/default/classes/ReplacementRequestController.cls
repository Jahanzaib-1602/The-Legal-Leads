public with sharing class ReplacementRequestController {
    
    /*@AuraEnabled
    public static void deleteDocument(List<String> documentIds){
        
        List<ContentDocument> docs = new List<ContentDocument>([SELECT ID FROM ContentDocument WHERE ID IN :documentIds]);
        if(docs.size()!=0){
            delete docs;
        }
        
    }*/
    
    @AuraEnabled
    public static void createReplacementRequestCase(String clientId, String reason, String replacementReason, List<String> fileNames, List<String> documentIds) {

        Client__c client = [SELECT Id, Name, Lead_Order__c FROM Client__c WHERE Id = :clientId LIMIT 1];

        // Contact contact = [SELECT AccountId FROM Contact WHERE Email = :UserInfo.getUserEmail() LIMIT 1];
        // Create a new Case record
        Case newCase = new Case();
        /*
        if(contact!=null){
            newCase.ContactId = contact.Id;
            newCase.AccountId = contact.AccountId;
        }
*/
        System.debug(UserInfo.getUserEmail());
        newCase.Email__c = UserInfo.getUserEmail();
        newCase.requester__c = UserInfo.getName();
        newCase.Reason__c = reason;//'REPLACEMENT REQUESTS';
        newCase.Description = replacementReason;
        newCase.Lead_Name__c = client.Id;
        newCase.Lead_Order__c = client.Lead_Order__c;
        newCase.Status = 'New';

        insert newCase;
        
        Date customLabelDate;
        try {
            customLabelDate = Date.valueOf(Label.Commission_report_date); 
        } catch (Exception e) {
            System.debug('Error parsing custom label date: ' + e.getMessage());
            // return; // Exit the method if custom label date is invalid
        }
        // Handling the reconnect requests for the CP
        if(customLabelDate != Date.today()){
            if(reason == 'RECONNECT REQUESTS'){
            client.Reconnect_Status__c = 'Pending';
            client.Reconnect_Notes__c = replacementReason;
            Case newCaseDate = [SELECT CreatedDate FROM Case order by CreatedDate desc LIMIT 1];
            Datetime dateTimeValue = newCaseDate.CreatedDate;
            Date dateValue = dateTimeValue.date();
            client.Reconnect_Request_Date__c = dateValue;
            update client;
            }

            if(reason == 'REPLACEMENT REQUESTS'){
                client.Replacement_Status__c = 'Pending';
                client.Lead_Status__c = 'Replacement Requested';
                client.Replacement_Request_s_Status__c = 'Pending';
                Case newCaseDate = [SELECT CreatedDate FROM Case order by CreatedDate desc LIMIT 1];
                Datetime dateTimeValue = newCaseDate.CreatedDate;
                Date dateValue = dateTimeValue.date();
                client.Date_Replacement_Requested__c = dateValue;
                update client;
            }
        }
        
        // Associate files with the Case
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
        
        }
    }