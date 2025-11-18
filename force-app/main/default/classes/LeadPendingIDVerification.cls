/**
* @File Name : LeadPendingIDVerification.cls
* @Description : This class handles the popup when an agent tries to view a lead with no ID verification.
* @Author : Alejandro Bernal Cruz
* @Last Modified By : Alejandro Bernal Cruz
* @Last Modified On : February 4, 2025
* @Modification Log : 
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0.0 | February 4, 2025 |  Alejandro Bernal  | Initial Version
**/


public with sharing class LeadPendingIDVerification {
    @AuraEnabled
    public static Map<String, Boolean> checkLeadStatus(Id leadId) {

        Map<String, Boolean> result = new Map<String, Boolean>();
        Boolean isPendingIdVerification = false;
        Boolean isSalesAgent = false;

        try {
            Lead lead = [SELECT Id, Status, Vendor__c, Pending_ID_Verif_Email_Sent__c FROM Lead WHERE Id = :leadId LIMIT 1];
            User currentUser = [SELECT Profile.Name FROM User WHERE Id = :UserInfo.getUserId()];
            String profileName = currentUser.Profile.Name;
            isSalesAgent = profileName.equals('Sales');
            // add to map
            result.put('isSalesAgent', isSalesAgent);

            if (lead.Vendor__c != null) {
                if (lead.Status == 'Pending ID Verification') {
                    isPendingIdVerification = true;
                    System.debug('Lead has been flagged for Pending ID Verification.');
                }

                // Set the results in the map
                result.put('showNotice', isPendingIdVerification);

                // Check if the email has already been sent
                if(lead.Status == 'Pending ID Verification' && lead.Pending_ID_Verif_Email_Sent__c == false) {
                    sendEmailNotification(lead.Id);
                    System.debug('Email sent!');
                } else {
                  	System.debug('Not Sending Email, it has been sent already.');   
                }
            }
        } catch (Exception e) {
             throw new AuraHandledException('Error retrieving lead information: ' + e.getMessage());
        }
        
        System.debug('Result: ' + result);

        return result;
    }

    // Email team is lead is pending Id Verification
    public static void sendEmailNotification(String clientId){
        
        Lead clientRecord = [SELECT Id, Name, Email, Phone, Lead_Create_Date_Time__c, Vendor__r.Name, Pending_ID_Verif_Email_Sent__c FROM Lead WHERE Id = :clientId];
        
        clientRecord.Pending_ID_Verif_Email_Sent__c = true;

        // Send Email Alert
        EmailTemplate emailTemplate = [SELECT Id, DeveloperName FROM EmailTemplate WHERE DeveloperName = 'Lead_Pending_ID_Verification'];

        // fill data in email template // 00XVD000001MePd2AK
        emailTemplate = [SELECT Id, Subject, HtmlValue, Body FROM EmailTemplate WHERE Id =: emailTemplate.Id];
        //emailTemplate.Body = emailTemplate.Body.replace('{!ClientName}', clientId);
        String emailBody = emailTemplate.HtmlValue;
        // Replace merge fields with actual client values, adding null checks for each field
        emailBody = emailBody.replace('{!Lead.Name}', clientRecord.Name != null ? clientRecord.Name : 'N/A');
        emailBody = emailBody.replace('{!Lead.Email}', clientRecord.Email != null ? clientRecord.Email : 'N/A');
        emailBody = emailBody.replace('{!Lead.Phone}', clientRecord.Phone != null ? clientRecord.Phone : 'N/A');
        emailBody = emailBody.replace('{!Lead.Lead_Create_Date_Time__c}', clientRecord.Lead_Create_Date_Time__c != null ? String.valueOf(clientRecord.Lead_Create_Date_Time__c) : 'N/A');
        emailBody = emailBody.replace('{!Lead.Vendor__c}', clientRecord.Vendor__r.Name != null ? clientRecord.Vendor__r.Name : 'N/A');

        // // Create a URL for the Salesforce record
        // String clientUrl = clientRecord.Id != null ? 'https://thelegalleads.lightning.force.com/lightning/r/Client__c/' + clientRecord.Id + '/view' : '#';
        // emailBody = emailBody.replace('https://thelegalleads.lightning.force.com/lightning/r/Client__c/{!Client__c.Id}/view', clientUrl);
        // Get the base URL of the current Salesforce org using Site class
        String baseUrl = URL.getOrgDomainURL().toExternalForm();

        // Create a URL for the Salesforce Client__c record
        String clientUrl = clientRecord.Id != null ? baseUrl + '/lightning/r/Lead/' + clientRecord.Id + '/view' : '#';

        // Replace the merge field with the dynamically generated URL in the email body
        emailBody = emailBody.replace('https://thelegalleads.lightning.force.com/lightning/r/Lead/{!Lead.Id}/view', clientUrl);

        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
        mail.setTemplateId(emailTemplate.Id);
        // mail.setTargetObjectId('0058a00000KivE9AAJ');
        // Set the HTML body with the merged data
        mail.setHtmlBody(emailBody);
        // mail.setWhatId('a01VD000009hrySYAQ');
        //mail.setWhatId(clientRecord.Id);
        mail.setSubject('Lead Pending ID Verification');
        mail.setToAddresses(new String[] { 'michael.b@thelegalleads.com', 'gus.j@thelegalleads.com', 'tiffany.g@thelegalleads.com', 'eulises.s@thelegalleads.com', 'briana.m@thelegalleads.com', 'bernal.a@thelegalleads.com'});
        mail.setSaveAsActivity(false);
        Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });
        update clientRecord;
       
        System.debug('[Past 90 Days Handler]: Email sent');
    }

}