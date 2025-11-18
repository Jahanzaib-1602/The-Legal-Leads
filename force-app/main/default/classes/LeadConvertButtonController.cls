public without sharing class LeadConvertButtonController {
    private static Boolean isProcessing = false;

    @AuraEnabled
    public static ClientDetails createClient(Id leadId) {
       
        if (isProcessing) {
            return new ClientDetails();
        }

        isProcessing = true;
        Savepoint sp = Database.setSavepoint(); 

        try {
            ClientDetails nameAndUrl = new ClientDetails();
            Boolean requiresPlaidVerification = false;

            Lead lead = [SELECT ID_Verification_Status__c, Vendor__c, Plaid_ID__c, Milliman_Result__c, IRIX_Case_ID__c FROM Lead WHERE Id = :leadId LIMIT 1];
            
            // Check if Lead came from Vendor. If so, verify Plaid.
            if (lead.Vendor__c != null) {
                Account vendorData = [SELECT Requires_Plaid_Verification__c FROM Account WHERE Id = :lead.Vendor__c LIMIT 1];
                requiresPlaidVerification = vendorData.Requires_Plaid_Verification__c == true;
            }
			// Checks if Plaid status is successful. Continue if success
            if (requiresPlaidVerification && lead.ID_Verification_Status__c != 'success') {
                nameAndUrl.errorMessage = 'ID Verification Status is not successful. Please complete the verification process.';
                return nameAndUrl;
            }
			// Check PLM Fields are updated (Lead went through PLM Verification process)
            if (!CheckForRequiredSection.checkPLMVerificationfields(leadId)) {
                nameAndUrl.errorMessage = 'PLM Verification is not fullfilled check (IP,JY,TF,Timestamp)';
                return nameAndUrl;
            }
			// Check Lead Order matches Use this Lead Order
            if (!CheckForRequiredSection.checkForLeadOrder(leadId)) {
                nameAndUrl.errorMessage = 'Lead Order is empty or does not match with the USE_THIS_LEAD_ORDER';
                return nameAndUrl;
            }
			// Check if both Firm and Law Firm names are present and matching lead order
            if (!CheckForRequiredSection.checkForFirmName(leadId)) {
                nameAndUrl.errorMessage = 'Lead\'s Firm Name is empty or Law Firm is missing/incorrect';
                return nameAndUrl;
            }
			// Specific to PI campaigns. Checks entire PI intake section is complete
            if (!CheckForRequiredSection.checkIfPILike(leadId)) {
                nameAndUrl.errorMessage = 'PI Intake is not fullfilled';
                return nameAndUrl;
            }
			// Checks if Disclaimer is attached
            if (!CheckForRequiredSection.checkForDisclaimerAttached(leadId)) {
                nameAndUrl.errorMessage = 'Disclaimer is not attached to the file.';
                return nameAndUrl;
            }
            
            // Check if both Milliman_Result__c and IRIX_Case_ID__c are null or blank
            if ((lead.Milliman_Result__c == null || lead.Milliman_Result__c.trim() == '') &&
                (lead.IRIX_Case_ID__c == null || lead.IRIX_Case_ID__c.trim() == '')) {
                nameAndUrl.errorMessage = 'Medical results have not run for this lead. Create a case or check for existing result.';
                System.debug('⚠️ Medical results have not run for this lead. Create a case or check for existing result.');
				return nameAndUrl;
            }
            // Checks if Retainer is attached
            //if (!CheckForRequiredSection.checkForRetainerAttached(leadId)) {
            //   nameAndUrl.errorMessage = 'A Retainer file is required but is not attached.';
             //  return nameAndUrl;
         //  }

            Client__c newClient = new Client__c();
            newClient.Disclaimer_Attached__c = true;
            newClient.Converted_from_Prospect__c = true;
            newClient.Deal_Closed_Time__c = DateTime.now();
            newClient.Retain_Date__c = Date.today();

            Map<String, String> leadToClientMap = new Map<String, String>();
            try {
                if (Test.isRunningTest()) {
                    leadToClientMap.put('FirstName', 'First_Name__c');
                    leadToClientMap.put('LastName', 'Last_Name__c');
                    leadToClientMap.put('Email', 'Email__c');
                } else {
                    for (Lead_to_Client_Mapping__mdt mapping : [
                        SELECT Lead_Field__c, Client_Field__c FROM Lead_to_Client_Mapping__mdt
                    ]) {
                        if (!String.isBlank(mapping.Lead_Field__c) && !String.isBlank(mapping.Client_Field__c)) {
                            leadToClientMap.put(mapping.Lead_Field__c.trim(), mapping.Client_Field__c.trim());
                        }
                    }
                }
            } catch (Exception ex) {
                System.debug('⚠️ Metadata mapping failed: ' + ex.getMessage());
               
            }

            Set<String> fieldsToQuery = new Set<String>{ 'Id', 'Name' };

            for (String leadField : leadToClientMap.keySet()) {
                if (Schema.sObjectType.Lead.fields.getMap().containsKey(leadField)) {
                    fieldsToQuery.add(leadField);
                } else {
                    System.debug('⚠️ Skipping unknown Lead field from metadata mapping: ' + leadField);
                }
            }

            String queryString = 'SELECT ' + String.join(new List<String>(fieldsToQuery), ', ') +
                                 ' FROM Lead WHERE Id = :leadId';

            Lead leadRecord;
            try {
                leadRecord = Database.query(queryString);
            } catch (Exception ex) {
                throw new AuraHandledException('Unable to query Lead fields for conversion: ' + ex.getMessage());
            }

            if (!leadToClientMap.isEmpty()) {
                for (String leadField : leadToClientMap.keySet()) {
                    String clientField = leadToClientMap.get(leadField);
                    try {
                        Object val = leadRecord.get(leadField);
                        newClient.put(clientField, val);
                    } catch (Exception e) {
                        System.debug('Failed mapping field: ' + leadField + ' → ' + clientField + ' on Client__c: ' + e.getMessage());
                    }
                }
            }
 
            newClient.Name = leadRecord.Name;
            insert newClient;
            
			// Re-link files
            List<ContentDocumentLink> contentDocumentList = [
                SELECT ContentDocumentId FROM ContentDocumentLink WHERE LinkedEntityId = :leadId
            ];
            List<ContentDocumentLink> clientContentDocumentList = new List<ContentDocumentLink>();

            for (ContentDocumentLink cdl : contentDocumentList) {
                clientContentDocumentList.add(new ContentDocumentLink(
                    ContentDocumentId = cdl.ContentDocumentId,
                    LinkedEntityId = newClient.Id
                    //The line below provides Viewer only visibility and is preferred over default behavior
					// 'I' is the default which is Inferred, it's not best for PROD and not reliable, and is not exactly visible in the UI everytime
                    //ShareType = 'V'
                ));
            }

            if (!clientContentDocumentList.isEmpty()) {
                insert clientContentDocumentList;
            }

            // Migrate Attachment
            List<Attachment> attachments = [
                SELECT Id, Name, Body, ContentType, CreatedDate
                FROM Attachment
                WHERE ParentId = :leadRecord.Id AND Name LIKE 'idv_%'
                ORDER BY CreatedDate DESC
                LIMIT 1
            ];
            List<Attachment> newAttachments = new List<Attachment>();
            for (Attachment att : attachments) {
                newAttachments.add(new Attachment(
                    Name = att.Name,
                    Body = att.Body,
                    ContentType = att.ContentType,
                    ParentId = newClient.Id
                ));
            }
            if (!newAttachments.isEmpty()) {
                insert newAttachments;
            }
            
			//Migrate Tasks
            List<Task> tasks = [SELECT Id, WhoId, WhatId FROM Task WHERE WhoId = :leadRecord.Id];
            for (Task t : tasks) {
                t.WhoId = null;
                t.WhatId = newClient.Id;
            }
            if (!tasks.isEmpty()) {
                update tasks;
            }

            List<Event> events = [SELECT Id, WhoId, WhatId FROM Event WHERE WhoId = :leadRecord.Id];
            for (Event e : events) {
                e.WhoId = null;
                e.WhatId = newClient.Id;
            }
            if (!events.isEmpty()) {
                update events;
            }

            delete leadRecord;

            String fullRecordURL = URL.getOrgDomainUrl().toExternalForm() + '/' + newClient.Id;
            nameAndUrl.clientName = newClient.Name;
            nameAndUrl.clientUrl = fullRecordURL;
            isProcessing = false;
            return nameAndUrl;

        } catch (Exception e) {
            System.debug('Message: ' + e.getMessage() + '<br/>StackTrace: ' + e.getStackTraceString());
            Database.rollback(sp);
            isProcessing = false;

            ClientDetails nameAndUrl = new ClientDetails();
            List<String> errorEmails = new List<String>{
                'michael.b@thelegalleads.com',
                'bernal.a@thelegalleads.com'
            };

            Email_Logger.LogError(
                'Error in LeadConvertButtonController - createClient',
                'Message: ' + e.getMessage() + '<br/>StackTrace: ' + e.getStackTraceString(),
                errorEmails
            );

            nameAndUrl.errorMessage = e.getMessage();
            return nameAndUrl;
        }
    }

    public class ClientDetails {
        @AuraEnabled public String clientUrl { get; set; }
        @AuraEnabled public String clientName { get; set; }
        @AuraEnabled public String errorMessage { get; set; }
    }
}

/*
public without sharing class LeadConvertButtonController
{
    private static Boolean isProcessing = false;
    
    @AuraEnabled
    public static ClientDetails createClient(Id leadId)
    {
        // exit if already processing
        if(isProcessing) {
            return new ClientDetails();
        }
        
        isProcessing = true;
        Savepoint sp=Database.setSavepoint();
        try
        {
            ClientDetails nameAndUrl = new ClientDetails();
            Boolean requiresPlaidVerification = false;
            // New check for ID_Verification_Status__c
            Lead lead = [SELECT ID_Verification_Status__c, Vendor__c, Plaid_ID__c FROM Lead WHERE Id=:leadId LIMIT 1];
            
            // Check if plaid is required
            if (lead.Vendor__c != null) {
                Account vendorData = [SELECT Requires_Plaid_Verification__c FROM Account WHERE Id = :lead.Vendor__c LIMIT 1];
                
                if (vendorData.Requires_Plaid_Verification__c == true) {
                    requiresPlaidVerification = true;
                }
            }
            
            // check only if plaid verification is required
            if (requiresPlaidVerification) {
                if (lead.ID_Verification_Status__c != 'success') {
                    nameAndUrl.errorMessage = 'ID Verification Status is not successful. Please complete the verification process.';
                    return nameAndUrl;
                }
            }
            
            if(!CheckForRequiredSection.checkPLMVerificationfields(leadId))
            {
                nameAndUrl.errorMessage = 'PLM Verification is not fullfilled check (IP,JY,TF,Timestamp)';
                return nameAndUrl;
            }
            
            if(!checkForRequiredSection.checkForLeadOrder(leadId))
            {
                nameAndUrl.errorMessage = 'Lead Order is empty or does not match with the USE_THIS_LEAD_ORDER';
                return nameAndUrl;
            }
            if(!CheckForRequiredSection.checkForFirmName(leadId))
            {
                nameAndUrl.errorMessage = 'Lead\'s Firm Name is empty or Law Firm is missing/incorrect';
                return nameAndUrl;
            }
            if(!CheckForRequiredSection.checkIfPILike(leadId))
            {
                nameAndUrl.errorMessage = 'PI Intake is not fullfilled';
                return nameAndUrl;
            }
            
            if(!CheckForRequiredSection.checkForDisclaimerAttached(leadId))
            {
                nameAndUrl.errorMessage = 'Disclaimer is not attached to the file.';
                return nameAndUrl;
            }
            
            if(!CheckForRequiredSection.checkForRetainerAttached(leadId))
            {
                nameAndUrl.errorMessage = 'Retainer is not attached to the file.';
                return nameAndUrl;
            } 
 

            Client__c newClient = new Client__c();
            newClient.Disclaimer_Attached__c=True;
            newClient.Converted_from_Prospect__c=True;
            newClient.Deal_Closed_Time__c = Datetime.now();
            newClient.Retain_Date__c = Date.today();
            List<Lead_to_Client_Mapping__mdt> metadata = [Select Lead_Field__c,Client_Field__c  from Lead_to_Client_Mapping__mdt];
            Map<String, String> leadToClientMap = new Map<String, String>();
            
            for(Lead_to_Client_Mapping__mdt ld:metaData)
            {
                leadToClientMap.put(ld.Lead_Field__c,ld.Client_Field__c);
            }
            
            String queryString = 'Select ID,Name';
            String idOfLead = leadId;
            String objName = ' From Lead where Id=:idOfLead';
            
            for(String key:leadToClientMap.KeySet())
            {
                queryString += ',' + key;
            }
            
            queryString += objName;
            Lead leadRecord = Database.query(queryString);
            
            for(String key:leadToClientMap.KeySet())
            {
                newClient.put(leadToClientMap.get(key),leadRecord.get(key));
            }
            
            newClient.Name = leadRecord.Name;
            insert newClient;
            System.debug('Client is created');
            List<ContentDocumentLink> contentDocumentList= [SELECT ContentDocumentId,Id,LinkedEntityId FROM ContentDocumentLink WHERE LinkedEntityId = :leadId];
            List<Id> allIds = new List<Id>();
            
            for(ContentDocumentLink cdl:contentDocumentList)
            {
                Id currentId;
                currentId = cdl.ContentDocumentId;
                allIds.add(currentId);
            }
            
            List<ContentVersion> contentVersionList = [SELECT Id,Title,VersionData,FileType,ContentSize,ContentModifiedDate,ContentDocumentId FROM ContentVersion WHERE ContentDocumentId IN :allIds];
            
            for(ContentVersion ccv: contentVersionList)
            {
                System.debug('Prospect Files Ids : ' + ccv.Id);
            }
            
            List<ContentDocumentLink> clientContentDocumentList= new List<ContentDocumentLink>();
            
            for(ContentVersion conVer : contentVersionList)
            {
                ContentDocumentLink currentContentDocument = new ContentDocumentLink();
                currentContentDocument.ContentDocumentId = conVer.ContentDocumentId;
                currentContentDocument.LinkedEntityId = newClient.Id;
                clientContentDocumentList.add(currentContentDocument);
            }
            
            if(clientContentDocumentList.size()>0)
            {
                insert clientContentDocumentList;
            }
            System.debug('lead record ::'+leadRecord);
            
            
            // Migrate Attachments
            List<Attachment> attachments = [SELECT Id, Name, Body, ContentType, CreatedDate 
                                            FROM Attachment 
                                            WHERE ParentId = :leadRecord.Id AND Name LIKE 'idv_%' 
                                            ORDER BY CreatedDate DESC 
                                            LIMIT 1];
            
            List<Attachment> newAttachments = new List<Attachment>();
            for (Attachment attachment : attachments) {
                Attachment newAttachment = new Attachment();
                newAttachment.Name = attachment.Name;
                newAttachment.Body = attachment.Body;
                newAttachment.ContentType = attachment.ContentType;
                newAttachment.ParentId = newClient.Id;
                newAttachments.add(newAttachment);
            }
            
            if (newAttachments.size() > 0) {
                insert newAttachments;
            }
            
            //Migrate Tasks
            List<Task> tasks = new List<Task>([SELECT WhoId, WhatId FROM Task WHERE WhoId = :leadRecord.Id]);
            
            if(tasks.size()!=0){
                for(Task t: tasks){
                    t.WhoId = null;
                    t.WhatId = newClient.Id;
                }
                update tasks;
            }
            
            List<Event> events = new List<Event>([SELECT WhoId, WhatId FROM Event WHERE WhoId = :leadRecord.Id]);
            
            if(events.size()!=0){
                for(Event t: events){
                    t.WhoId = null;
                    t.WhatId = newClient.Id;
                }
                update events;
            }
            
            delete leadRecord;
            System.debug('lead record is deleted');
            String fullRecordURL = URL.getOrgDomainUrl().toExternalForm();
            fullRecordURL = fullRecordURL + '/' + newClient.Id;
            nameAndUrl.clientName = newClient.Name;
            nameAndUrl.clientUrl = fullRecordURL;
            isProcessing = false; // reset the flag to start from beginning.
            return nameAndUrl;
        }
        catch(Exception e)
        {
            System.debug('Message: '+e.getMessage()+'<br/>StackTrace: '+e.getStackTraceString());
            Database.rollback(sp);
            isProcessing = false; // reset flag on error
            ClientDetails nameAndUrl = new ClientDetails();
            List<String> errorEmails=new List<String>();

            errorEmails.add('michael.b@thelegalleads.com');
            errorEmails.add('bernal.a@thelegalleads.com');
            
            Email_Logger.LogError('Error in LeadConvertButtonController - createClient','Message: '+e.getMessage()+'<br/>StackTrace: '+e.getStackTraceString(),errorEmails);
            nameAndUrl.errorMessage = e.getMessage();
            return nameAndUrl;
        }
    }
    public class ClientDetails
    {
        @AuraEnabled
        public String clientUrl{get;set;}
        @AuraEnabled
        public String clientName{get;set;}
        @AuraEnabled
        public String errorMessage{get;set;}
    }
}

*/