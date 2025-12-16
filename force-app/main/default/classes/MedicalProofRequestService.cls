public with sharing class MedicalProofRequestService {
    
    // Used by LWC Button - WITH PROTECTION
    @AuraEnabled
    public static void sendProofRequest(Id leadId) {
        sendEmailWithProtection(leadId, 'Request_for_Medical_Proof_Documentation');
    }
    
    // Used by Flow Scheduled Paths - WITHOUT PROTECTION (for follow-ups)
    @InvocableMethod(label='Send Follow-up Email' description='Sends follow-up emails regardless of status')
    public static void sendProofRequestFromFlow(List<RequestInput> inputs) {
        for (RequestInput input : inputs) {
            sendEmailWithoutProtection(input.leadId, input.templateDeveloperName);
        }
    }
   
    // For INITIAL requests - checks status first
    public static void sendEmailWithProtection(Id leadId, String templateDevName) {
        Lead l = [
            SELECT Id, Email, FirstName, LastName, Medical_Record_Status__c,Drip_Timestamp__c,Re_Run_Flow__c
            FROM Lead
            WHERE Id = :leadId
            LIMIT 1
        ];
        
        // Check if the process has already started - USE AuraHandledException for LWC
        if (String.isNotBlank(l.Medical_Record_Status__c)) {
            throw new AuraHandledException(
                'A request has already been sent. The current status is: ' + l.Medical_Record_Status__c
            );
        }
        
        
        // Set timestamp and status for first time
        Date today = Date.today();
        Datetime dripTimestamp = Datetime.newInstance(today.year(), today.month(), today.day(), 9, 0, 0);
        l.Drip_Timestamp__c = dripTimestamp;
        l.Medical_Record_Status__c = 'Request Sent';
        l.Re_Run_Flow__c=false;
        System.debug(l);
        Database.SaveResult result = Database.update(l, true);
        if (result.isSuccess()) {
        System.debug('Inserted record: ' + result.getId());
        } else {
        for (Database.Error error : result.getErrors()) {
            System.debug('Error: ' + error.getMessage());
           
        }
}        
        // update l;
        
        // Send the email
        sendEmail(l, templateDevName);
    }
     public static void sendEmailWithProtection1(Id leadId, String templateDevName) {
        Lead l = [
            SELECT Id, Email, FirstName, LastName, Medical_Record_Status__c,Drip_Timestamp__c,Re_Run_Flow__c
            FROM Lead
            WHERE Id = :leadId
            LIMIT 1
        ];
        
        // Check if the process has already started - USE AuraHandledException for LWC
        if (String.isNotBlank(l.Medical_Record_Status__c) && (l.Re_Run_Flow__c == TRUE)) {
            throw new AuraHandledException(
                'A request has already been sent. The current status is: ' + l.Medical_Record_Status__c
            );
        }
        
        
        // Set timestamp and status for first time
        Date today = Date.today();
        Datetime dripTimestamp = Datetime.newInstance(today.year(), today.month(), today.day(), 9, 0, 0);
        l.Drip_Timestamp__c = dripTimestamp;
        l.Medical_Record_Status__c = 'Request Sent';
        l.Re_Run_Flow__c=false;
        System.debug(l);
        Database.SaveResult result = Database.update(l, true);
        if (result.isSuccess()) {
        System.debug('Inserted record: ' + result.getId());
        } else {
        for (Database.Error error : result.getErrors()) {
            System.debug('Error: ' + error.getMessage());
           
        }
}        
        // update l;
        
        // Send the email
        sendEmail(l, templateDevName);
    }

    
    
    
    // For FOLLOW-UPS - no status check, just send
    private static void sendEmailWithoutProtection(Id leadId, String templateDevName) {
        Lead l = [
            SELECT Id, Email, FirstName, LastName, Medical_Record_Status__c
            FROM Lead
            WHERE Id = :leadId
            LIMIT 1
        ];
        System.debug(l);
        // Just send the email, no status checking
        sendEmail(l, templateDevName);
    }
    
    // Shared email sending logic
    private static void sendEmail(Lead l, String templateDevName) {
        if (String.isBlank(l.Email)) {
            // This can be called from both LWC and Flow, so use a generic exception
            throw new IllegalArgumentException('Lead has no email address.');
        }
        
         OrgWideEmailAddress owe = [
        	   SELECT Id
       		   FROM OrgWideEmailAddress
              // WHERE Address = 'docs@plmhelp.com'
              WHERE Address = 'noreply@livetransferlegal.com'
               LIMIT 1
         ];
        
        Id templateId = [
            SELECT Id
            FROM EmailTemplate
            WHERE DeveloperName = :templateDevName
            LIMIT 1
        ].Id;
        
        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
        mail.setTemplateId(templateId);
        mail.setTargetObjectId(l.Id);
        mail.setSaveAsActivity(true);
        mail.setOrgWideEmailAddressId(owe.Id);
        mail.setReplyTo('perfectlegalmatch@2a0ruq1ucgma4vlspe96hjq42a7dmq8kht0a19kikit047a7pl.vd-8pkyn2aa.usa666s.apex.sandbox.salesforce.com');
        system.debug('mails'+mail);
        Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });
        //if (!Test.isRunningTest()) {
          //  Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });
        //}

    }
    
    public class RequestInput {
        @InvocableVariable(required=true)
        public Id leadId;
        @InvocableVariable(required=true)
        public String templateDeveloperName;
    }
}