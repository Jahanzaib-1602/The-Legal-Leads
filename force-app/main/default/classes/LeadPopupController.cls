/**
* @File Name : LeadPopupController.cls
* @Description : Lead pop up controller
* @Author : Shrey Patel
* @Last Modified By : Alejandro Bernal Cruz
* @Last Modified On : December 5, 2024
* @Modification Log : 
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.1 | December 5, 2024 |   | Modified Version
**/
public with sharing class LeadPopupController {
    @AuraEnabled
    public static Map<String, Boolean> checkLeadInfo(Id leadId) {

        Map<String, Boolean> result = new Map<String, Boolean>();
        
        try {

            Lead lead = [SELECT Id, Name, Source_Inquiry_Date__c, Visit_Date__c, Vendor__c, Status, Past_90_Days__c, Missing_Inquiry_or_Visit_date__c FROM Lead WHERE Id = :leadId LIMIT 1];
            // Fetch the current user's profile name
            User currentUser = [SELECT Profile.Name FROM User WHERE Id = :UserInfo.getUserId()];
            String profileName = currentUser.Profile.Name;

            // Check if the user is a sales agent
            Boolean isSalesAgent = profileName.equals('Sales');
           
            if (lead == null) {
                throw new AuraHandledException('Lead not found');
            }

            // Check if the lead was created more than 90 days ago
            Boolean is90DaysOld = false;
            // Missing both Source Inquiry Date and Visit Date
            Boolean missingDates= false;
            Date referenceDate = null;

            // check if Source_Inquiry_Date matched with Visit_Date
            if(lead.Vendor__c != null) {

                // Check if both dates are missing
                if (lead.Source_Inquiry_Date__c == null && lead.Visit_Date__c == null) {
                    System.debug('Error: Both Source Inquiry Date and Visit Date are missing. Send Notice to admin.');
                    missingDates = true;

                    if(!lead.Missing_Inquiry_or_Visit_date__c){
                        System.debug('Send the Notification Salesforce updated prospect file');
                        sendSalesforceNotification('Warning: Both Source Inquiry Date and Visit Date are missing: '+ lead.Name, lead.Id);
                    }

                    result.put('missingDates', missingDates);
                    result.put('isSalesAgent', isSalesAgent);

                    return result; // Exit early if no dates are available
                }

                // Determine the reference date and check for date matching
                if (lead.Visit_Date__c != null && lead.Source_Inquiry_Date__c != null) {
                    referenceDate = lead.Visit_Date__c;
                } else if(lead.Source_Inquiry_Date__c != null) {
                    // Fallback to Source_Inquiry_Date__c if Visit_Date__c is null
                    referenceDate = lead.Source_Inquiry_Date__c;
                } else if(lead.Visit_Date__c != null) {
                    // Fallback to Source_Inquiry_Date__c if Visit_Date__c is null
                    referenceDate = lead.Visit_Date__c;
                } else {
                    System.debug('No Valid date found.');
                }

                // Calculate the difference in days
                Integer daysOld = Date.today().daysBetween(referenceDate);
            
                // Check if the lead is 90 days old
                if (Math.abs(daysOld) >= 90) {
                    is90DaysOld = true;
                }

                // Set the results in the map
                result.put('showCreationNotice', is90DaysOld);
                result.put('isSalesAgent', isSalesAgent);
                result.put('missingDates', missingDates);
                //result.put('isSalesAgent', true);

                if(lead.Past_90_Days__c == false && is90DaysOld){
                    System.debug('Send the Notification to email, and Salesforce');
                    System.debug(result);
                    sendNotification('Lead Past 90 Days detected: '+ lead.Name, lead.Id);
                }
            }

        } catch (Exception e) {
            throw new AuraHandledException('Error retrieving lead information: ' + e.getMessage());
        }

        System.debug('lead pop up result: '+ result);

        return result;
    }

    // Email and SMS for leads with a date older than 90 days
    public static void sendNotification(String notificationSMS, String clientId){
        List<string> internalUsers = new List<String>{'genadmin@thelegalleads.com'};
        
        Map<Id, User> internalUserMap = new Map<Id,User>([SELECT Id, Email, Name FROM USER WHERE Email IN :internalUsers]);    

        CustomNotificationType notificationType = [SELECT Id, DeveloperName FROM CustomNotificationType WHERE DeveloperName='CustomerPortalcaseNotification'];
        Lead clientRecord = [SELECT Id, Name, Email, Phone, Lead_Create_Date_Time__c, Past_90_Days__c, Vendor__r.Name, Source_Inquiry_Date__c FROM Lead WHERE Id = :clientId];

        String text = notificationSMS;

        clientRecord.Past_90_Days__c = true;

        Messaging.CustomNotification notification = new Messaging.CustomNotification();
        notification.setTitle('Lead Past 90 days detected');
        notification.setBody(text);
        notification.setNotificationTypeId(notificationType.Id);
        notification.setTargetId(clientId);
        Set<String> recipients = new Set<String>();
        if(internalUserMap.keySet().contains(UserInfo.getUserId())){
            for(User u: internalUserMap.values()){
                if(u.Id!=UserInfo.getUserId()){
                    recipients.add(u.Id);
                }
            }
        }
        // recipients.add(UserInfo.getUserId());
        // tiff
        recipients.add('0058a00000Kiir2AAB');
        // dairely
        // recipients.add('005Ui000000Js7xIAC');
        // QC matt
        // recipients.add('005Ui000000Jt0nIAC');
        // IT
        recipients.add('0058a00000KivE9AAJ');
        // ES
        recipients.add('0058a00000MbUNlAAN');
        // Bri
        recipients.add('0058a00000Kiqr1AAB');
        
        notification.send(recipients);
        System.debug('[Past 90 Days Handler]: Notifications sent');

        // Send Email Alert
        EmailTemplate emailTemplate = [SELECT Id, DeveloperName FROM EmailTemplate WHERE DeveloperName = 'Lead_Past_90_Days_Source'];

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
        emailBody = emailBody.replace('{!Lead.Source_Inquiry_Date__c}', String.valueOf(clientRecord.Source_Inquiry_Date__c) != null ? String.valueOf(clientRecord.Source_Inquiry_Date__c) : 'N/A');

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
        mail.setTargetObjectId('0058a00000KivE9AAJ');
        // Set the HTML body with the merged data
        mail.setHtmlBody(emailBody);
        // mail.setWhatId('a01VD000009hrySYAQ');
        //mail.setWhatId(clientRecord.Id);
        mail.setSubject('Lead Past 90 Days detected');
        mail.setToAddresses(new String[] { 'bernal.a@thelegalleads.com', 'eulises.s@thelegalleads.com', 'tiffany.g@thelegalleads.com', 'michael.b@thelegalleads.com','briana.m@thelegalleads.com'});
        //mail.setToAddresses(new String[] { 'shrey.p@thelegalleads.com' });
        mail.setSaveAsActivity(false);
        Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });
        update clientRecord;
        System.debug('[Past 90 Days Handler]: Email sent');
    }

    // Send notification salesforce and email
    public static void sendSalesforceNotification(String notificationSMS, String clientId){
        List<string> internalUsers = new List<String>{'genadmin@thelegalleads.com'};
        
        Map<Id, User> internalUserMap = new Map<Id,User>([SELECT Id, Email, Name FROM USER WHERE Email IN :internalUsers]);    

        CustomNotificationType notificationType = [SELECT Id, DeveloperName FROM CustomNotificationType WHERE DeveloperName='CustomerPortalcaseNotification'];
        
        Lead clientRecord = [SELECT Id, Name, Email, Phone, Lead_Create_Date_Time__c, Vendor__r.Name, Source_Inquiry_Date__c, Visit_Date__c, Missing_Inquiry_or_Visit_date__c FROM Lead WHERE Id = :clientId];

        // Set flag to true
        clientRecord.Missing_Inquiry_or_Visit_date__c = true;

        String text = notificationSMS;

        Messaging.CustomNotification notification = new Messaging.CustomNotification();
        notification.setTitle('Lead missing date fields.');
        notification.setBody(text);
        notification.setNotificationTypeId(notificationType.Id);
        notification.setTargetId(clientId);
        Set<String> recipients = new Set<String>();
        if(internalUserMap.keySet().contains(UserInfo.getUserId())){
            for(User u: internalUserMap.values()){
                if(u.Id!=UserInfo.getUserId()){
                    recipients.add(u.Id);
                }
            }
        }
        // recipients.add(UserInfo.getUserId());
        // tiff
        recipients.add('0058a00000Kiir2AAB');
        // dairely
        // recipients.add('005Ui000000Js7xIAC');
        // QC matt
        // recipients.add('005Ui000000Jt0nIAC');
        // IT
        recipients.add('0058a00000KivE9AAJ');
        // ES
        recipients.add('0058a00000MbUNlAAN');
        // Bri
        recipients.add('0058a00000Kiqr1AAB');
        
        notification.send(recipients);
        update clientRecord;
        System.debug('[Missing Dates Handler]: Notifications sent');
    }
}