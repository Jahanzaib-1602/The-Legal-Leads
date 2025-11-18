/**
* @File Name : TrustedFormHandler.cls
* @Description : trusted form handler class
* @Author : Shrey Patel
* @Last Modified By : Alejandro Bernal Cruz
* @Last Modified On : December 12, 2024
* @Modification Log : Seperate email sent for PLM fail and TF fail for a specific client.
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.1.1 | December 12, 2024 | Alejandro Bernal | Update Version
**/
public with sharing class TrustedFormHandler {
    @InvocableMethod(label='Trusted_Form_Retainer' description='This method is used to retain the  source and PLM trusted form submission')
    public static void TrustedFormHandler(List<Id> recordIds) {
        if(System.isBatch() == false && System.isFuture() == false) {
            TrustedFormHandler.retain(recordIds[0]);
        }
    }
    
    @future(callout=true)
    public static void retain(Id recordId) {
        Client__c client = [SELECT Id, Name, LP_Verification_ID__c, Verification_ID__c, TF_Certificate_ID__c, TF_Flagged__c, Email__c, Phone__c FROM Client__c WHERE Id =: recordId];
        
        List<Api_Log__c> apilogs = new List<Api_Log__c>();
        
        // Basic Auth
        String username = 'API'; // Label.trusted_form_username; 
        String password =  'e26ff6b4a1381930d0e4aaf248b4467a'; // Label.trusted_form_password;
        Blob headerValue = Blob.valueOf(username + ':' + password);
        // String news = username+':'+password;
        String authorizationHeader = 'Basic ' + EncodingUtil.base64Encode(headerValue);
        
        System.debug('<<<BUILT - AUTH HEADERS>>>>>>>>>>'+ authorizationHeader);

        Map<String, String> pHeader = new Map<String, String>();
        pHeader.put('Authorization', authorizationHeader);

        Map<String, Object> match_lead = new Map<String, Object>();
        match_lead.put('email', client.Email__c);
        match_lead.put('phone', client.Phone__c);

        Map<String,Object> retain = new Map<String,Object>();
        retain.put('reference', client.Id);


        Map<String, Object> payload = new Map<String, Object>();
        payload.put('match_lead', match_lead);
        payload.put('retain', retain);

        String jsonPayload = JSON.serialize(payload);
        System.debug('<<<BUILT - JSON PAYLOAD>>>>>>>>>>' + jsonPayload);

       	// Lp Cert
        String lpTrustedFomrUrl = client.LP_Verification_ID__c;
        System.debug('<<<LP - >>>' + lpTrustedFomrUrl);
        // TF Cert
        String trustedFormUrl = client.TF_Certificate_ID__c;
        System.debug('<<<TF - >>>' + trustedFormUrl);
        // PLM Cert
        String plmTrustedFormUrl = client.Verification_ID__c;
        System.debug('<<<PLM - >>>' + plmTrustedFormUrl);
        Boolean isCert1 = false;
        Boolean isCert2 = false;
        Boolean isCert3 = false;
        
        // Lp verification
        isCert1 = sendVerificationRequest(lpTrustedFomrUrl, isCert1, authorizationHeader, jsonPayload, apilogs);
        // TF verification
        isCert2 = sendVerificationRequest(trustedFormUrl, isCert2, authorizationHeader, jsonPayload, apilogs);
        // PLM verification
        isCert3 = sendVerificationRequest(plmTrustedFormUrl, isCert3, authorizationHeader, jsonPayload, apilogs);
    
        insert apilogs;
        
        String notificationSMS;

        System.debug('<<<CERT VERIFICATION 1: >>> ' + isCert1);
        System.debug('<<<CERT VERIFICATION 2: >>> ' + isCert2);
        System.debug('<<<CERT VERIFICATION 3: >>> ' + isCert3);

        // Check TF and Plm Conditions, choose a Salesforce message based conditions
        if(isCert1 == false && isCert2 == false && plmTrustedFormUrl == null){
            notificationSMS = 'Trusted Form Retainer failure, Failed to retain unshared TF, Shared TF and PLM is missing for client: ' + client.Name;
        }
        else if (isCert1 == false && isCert2 == true && plmTrustedFormUrl == null){
            notificationSMS = 'Trusted Form Retainer failure, Failed to retain unshared TF and PLM is missing for client: ' + client.Name;
        }
        else if(isCert1 == true && isCert2 == false && plmTrustedFormUrl == null)
        {
            notificationSMS = 'Trusted Form Retainer failure, Failed to retain Shared TF and PLM is missing for client: ' + client.Name;
        } 
        else if(isCert1 == false && isCert2 == true && plmTrustedFormUrl != null)
        {
            notificationSMS = 'Trusted Form Retain failed for unshared TF for Client: ' + client.Name; //
        }
        else if(isCert1 == true && isCert2 == false && plmTrustedFormUrl != null)
        {
            notificationSMS = 'Trusted Form Retain failed for shared TF for Client: ' + client.Name;
        } 
        else if(isCert1 == false && isCert2 == false && plmTrustedFormUrl != null) {
            notificationSMS = 'Trusted Form Retain failed for Source TF for Client: ' + client.Name;
        }
        else if(isCert1 == true && isCert2 == true && plmTrustedFormUrl == null)
        {
            notificationSMS = 'PLM is missing for Client: ' + client.Name;
        } 
        else 
        {
            System.debug('<<<<NO NOTIFICATIONS SENT>>>> ');
            System.debug('LP Form: ' + isCert1 + ', ' + 'TF Form: ' + isCert2 + ', ' + 'PLM Form: ' + isCert3);
        }

        // check if TF OR PLM failure
       	if (isCert1 == false && isCert2 == false) {
            // send notification for message and email
            sendNotification(notificationSMS, client.Id);
            // send notification email for email
            sendTFFailedEmailNotification(client.Id);
            // Update TF flagged Field
            if(client.TF_Flagged__c == false)
            {
                client.TF_Flagged__c = true;
                update client;
            }
            else if(client.TF_Flagged__c == true)
            {
                System.debug('<<<This Record is already flagged.>>>');
            } 
            else 
            {
            	System.debug('<<< NO NEED TO SEND NOTIFICATIONS >>>');    
            }
            
            System.debug('<<<<SENDING NOTIFICATIONS for TF forms>>>> ');
            System.debug('LP Form: ' + isCert1 + ', ' + 'TF Form: ' + isCert2);

        } else if(isCert3 == false || plmTrustedFormUrl == null){
            sendNotification(notificationSMS, client.Id);
            sendPlmFailedEmailNotification(client.Id);

            System.debug('<<<<SENDING NOTIFICATIONS for PLM FORM>>>> ');
            System.debug('PLM Form: ' + isCert3);
        } else if((isCert1 == true && isCert2 == true) && isCert3 == false){
            sendNotification(notificationSMS, client.Id);
            sendPlmFailedEmailNotification(client.Id);

            System.debug('<<<<SENDING NOTIFICATIONS for PLM FORM>>>> ');
            System.debug('PLM Form: ' + isCert3);
        } else  {
            System.debug('<<<<NOT SENDING NOTIFICATIONS: At least one TF form is a success.>>>> ');
            System.debug('LP Form: ' + isCert1 + ', ' + 'TF Form: ' + isCert2 + ', ' + 'PLM Form: ' + isCert3);
        }
        
    }

    // post request
    public static Boolean sendVerificationRequest(String formUrl, Boolean isCert, String authHeader, String payload, List<Api_Log__c> logs) {
         try{
            if(formUrl != null) {
                System.debug('URL AT VERIFICATION STAGE:>>>>>' + formUrl);
                Http http = new Http();
                HttpRequest request = new HttpRequest();
                
                UrlData urlObj = removeToken(formUrl);
                
                System.debug('<<<URL OBJECT WITH Shared token >>>' + urlObj);
                
                if (!urlObj.url.startsWith('https://cert.trustedform.com/')) {
                    // Ensure we don't double append the base URL
                    if (!urlObj.url.startsWith('cert.trustedform.com/')) {	
                        urlObj.url = Label.trusted_form_base_url + urlObj.url.removeStart('https://').removeStart('http://');
                    } else {
                        urlObj.url = 'https://' + urlObj.url;
                    }
                } else if (!urlObj.url.startsWith('https://')) {
                    // Add HTTPS if missing
                    urlObj.url = 'https://' + urlObj.url;
                }
                
                System.debug('<<<BUILT - URL>>>' + urlObj.url);
                
                request.setEndpoint(urlObj.url);
                request.setMethod('POST');
                request.setHeader('Authorization', authHeader);
                request.setHeader('Content-Type', 'application/json');
                request.setBody(payload);
                
                HttpResponse response = http.send(request);
                System.debug('<<<HTTP RESPONSE>>>>>>>>>>' + JSON.deserializeUntyped(response.getBody()));
                
               	Api_Log__c apiLog = new Api_Log__c();
                apiLog.Endpoint__c = urlObj.url;
                apiLog.Body__c = payload;
                apiLog.Response_Body__c = response.getBody();
                logs.add(apiLog);
                
                Map<String, Object> response1 = (Map<String, Object>) JSON.deserializeUntyped(response.getBody());
                String status = (String) response1.get('outcome');
                System.debug('<<<STATUS --- >>> ' + urlObj.url + '  <---->  ' + status);
                
                if(status == 'success'){
                	isCert = true;
                }
            } else {
                isCert = false;
            }
        }
        catch(Exception e){
            System.debug('Exception: ' + e);
        }

        return isCert;
    }
    
    public static void sendNotification(String notificationSMS, String clientId) {
        List<string> internalUsers = new List<String>{'genadmin@thelegalleads.com'};
        Map<Id, User> internalUserMap = new Map<Id,User>([SELECT Id, Email, Name FROM USER WHERE Email IN :internalUsers]);        
        CustomNotificationType notificationType = [SELECT Id, DeveloperName 
                                                    FROM CustomNotificationType 
                                                    WHERE DeveloperName='CustomerPortalcaseNotification'];        
        
        String text = notificationSMS;
        Messaging.CustomNotification notification = new Messaging.CustomNotification();
        notification.setTitle('Trusted Form Retainer');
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
        // recipients.add('0058a00000Kiir2AAB');
        // dairely
        // recipients.add('005Ui000000Js7xIAC');
        // QC matt
        // recipients.add('005Ui000000Jt0nIAC');
        // IT
        recipients.add('0058a00000KivE9AAJ');
        // ES
        recipients.add('0058a00000MbUNlAAN');
        
        notification.send(recipients);
        System.debug('<<<TF HANDLER EMAIL NOTIFICATIONS SENT>>>');
    }

    public static void sendTFFailedEmailNotification(String clientId) {
        EmailTemplate emailTemplate = [SELECT Id, DeveloperName FROM EmailTemplate WHERE DeveloperName = 'Trusted_Form_Retainer_Email'];
        Client__c clientRecord = [SELECT Id, Name, Email__c, Phone__c, Lead_Create_Date_Time__c, Retain_Date__c, LP_Verification_ID__c, Verification_ID__c, TF_Certificate_ID__c 
                          FROM Client__c WHERE Id = :clientId];

        // fill data in email template // 00XVD000001MePd2AK
        emailTemplate = [SELECT Id, Subject, HtmlValue, Body FROM EmailTemplate WHERE Id =: emailTemplate.Id];
        
        //emailTemplate.Body = emailTemplate.Body.replace('{!ClientName}', clientId);
        String emailBody = emailTemplate.HtmlValue;
        // Replace merge fields with actual client values, adding null checks for each field
        emailBody = emailBody.replace('{!Client__c.Name}', clientRecord.Name != null ? clientRecord.Name : 'N/A');
        emailBody = emailBody.replace('{!Client__c.Email__c}', clientRecord.Email__c != null ? clientRecord.Email__c : 'N/A');
        emailBody = emailBody.replace('{!Client__c.Phone__c}', clientRecord.Phone__c != null ? clientRecord.Phone__c : 'N/A');
        emailBody = emailBody.replace('{!Client__c.Lead_Create_Date_Time__c}', clientRecord.Lead_Create_Date_Time__c != null ? String.valueOf(clientRecord.Lead_Create_Date_Time__c) : 'N/A');
        emailBody = emailBody.replace('{!Client__c.Retain_Date__c}', clientRecord.Retain_Date__c != null ? String.valueOf(clientRecord.Retain_Date__c) : 'N/A');
        if (clientRecord.TF_Certificate_ID__c == null) {
            emailBody = emailBody.replace('<span class="value">{!Client__c.LP_Verification_ID__c}</span>', clientRecord.LP_Verification_ID__c != null ? '<span class="value">'+clientRecord.LP_Verification_ID__c+'</span>' : '<span class="value">N/A</span>');
            emailBody = emailBody.replace('<span class="value">{!Client__c.TF_Certificate_ID__c}</span>', '<span class="no-style"></span>');
        } else {
            emailBody = emailBody.replace('<span class="value">{!Client__c.TF_Certificate_ID__c}</span>', clientRecord.TF_Certificate_ID__c != null ? '<span class="value">'+clientRecord.TF_Certificate_ID__c+'</span>' : '<span class="value">N/A</span>');
            emailBody = emailBody.replace('<span class="value">{!Client__c.LP_Verification_ID__c}</span>', '<span class="no-style"></span>');
        }
        emailBody = emailBody.replace('{!Client__c.Verification_ID__c}', clientRecord.Verification_ID__c != null ? clientRecord.Verification_ID__c : 'N/A');

        // // Create a URL for the Salesforce record
        // String clientUrl = clientRecord.Id != null ? 'https://thelegalleads.lightning.force.com/lightning/r/Client__c/' + clientRecord.Id + '/view' : '#';
        // emailBody = emailBody.replace('https://thelegalleads.lightning.force.com/lightning/r/Client__c/{!Client__c.Id}/view', clientUrl);
        // Get the base URL of the current Salesforce org using Site class
        String baseUrl = URL.getOrgDomainURL().toExternalForm();

        // Create a URL for the Salesforce Client__c record
        String clientUrl = clientRecord.Id != null ? baseUrl + '/lightning/r/Client__c/' + clientRecord.Id + '/view' : '#';

        // Replace the merge field with the dynamically generated URL in the email body
        emailBody = emailBody.replace('https://thelegalleads.lightning.force.com/lightning/r/Client__c/{!Client__c.Id}/view', clientUrl);

        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
        mail.setTemplateId(emailTemplate.Id);
        mail.setTargetObjectId('0058a00000KivE9AAJ');
        // Set the HTML body with the merged data
        mail.setHtmlBody(emailBody);
        // mail.setWhatId('a01VD000009hrySYAQ');
        mail.setWhatId(clientRecord.Id);
        mail.setSubject('Trusted Form Retain Failed: Vendor');
        mail.setToAddresses(new String[] { 'michael.b@thelegalleads.com','bernal.a@thelegalleads.com', 'eulises.s@thelegalleads.com', 'tiffany.g@thelegalleads.com' });
        mail.setSaveAsActivity(false);
        Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });

        System.debug('[TF Handler]: Email sent');
    }

    public static void sendPlmFailedEmailNotification(String clientId) {
        EmailTemplate emailTemplate = [SELECT Id, DeveloperName FROM EmailTemplate WHERE DeveloperName = 'PLM_Retainer_Failed'];
        Client__c clientRecord = [SELECT Id, Name, Email__c, Phone__c, Lead_Create_Date_Time__c, Retain_Date__c, Verification_ID__c
                          FROM Client__c WHERE Id = :clientId];

        // fill data in email template // 00XVD000001MePd2AK
        emailTemplate = [SELECT Id, Subject, HtmlValue, Body FROM EmailTemplate WHERE Id =: emailTemplate.Id];
        
        //emailTemplate.Body = emailTemplate.Body.replace('{!ClientName}', clientId);
        String emailBody = emailTemplate.HtmlValue;
        // Replace merge fields with actual client values, adding null checks for each field
        emailBody = emailBody.replace('{!Client__c.Name}', clientRecord.Name != null ? clientRecord.Name : 'N/A');
        emailBody = emailBody.replace('{!Client__c.Email__c}', clientRecord.Email__c != null ? clientRecord.Email__c : 'N/A');
        emailBody = emailBody.replace('{!Client__c.Phone__c}', clientRecord.Phone__c != null ? clientRecord.Phone__c : 'N/A');
        emailBody = emailBody.replace('{!Client__c.Lead_Create_Date_Time__c}', clientRecord.Lead_Create_Date_Time__c != null ? String.valueOf(clientRecord.Lead_Create_Date_Time__c) : 'N/A');
        emailBody = emailBody.replace('{!Client__c.Retain_Date__c}', clientRecord.Retain_Date__c != null ? String.valueOf(clientRecord.Retain_Date__c) : 'N/A');
        
        emailBody = emailBody.replace('{!Client__c.Verification_ID__c}', clientRecord.Verification_ID__c != null ? clientRecord.Verification_ID__c : 'N/A');

        // // Create a URL for the Salesforce record
        // String clientUrl = clientRecord.Id != null ? 'https://thelegalleads.lightning.force.com/lightning/r/Client__c/' + clientRecord.Id + '/view' : '#';
        // emailBody = emailBody.replace('https://thelegalleads.lightning.force.com/lightning/r/Client__c/{!Client__c.Id}/view', clientUrl);
        // Get the base URL of the current Salesforce org using Site class
        String baseUrl = URL.getOrgDomainURL().toExternalForm();

        // Create a URL for the Salesforce Client__c record
        String clientUrl = clientRecord.Id != null ? baseUrl + '/lightning/r/Client__c/' + clientRecord.Id + '/view' : '#';

        // Replace the merge field with the dynamically generated URL in the email body
        emailBody = emailBody.replace('https://thelegalleads.lightning.force.com/lightning/r/Client__c/{!Client__c.Id}/view', clientUrl);

        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
        mail.setTemplateId(emailTemplate.Id);
        mail.setTargetObjectId('0058a00000KivE9AAJ');
        // Set the HTML body with the merged data
        mail.setHtmlBody(emailBody);
        // mail.setWhatId('a01VD000009hrySYAQ');
        mail.setWhatId(clientRecord.Id);
        mail.setSubject('Trusted Form Retain Failed: PLM');
        mail.setToAddresses(new String[] { 'michael.b@thelegalleads.com','bernal.a@thelegalleads.com', 'eulises.s@thelegalleads.com', 'tiffany.g@thelegalleads.com' });
        mail.setSaveAsActivity(false);
        Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });

        System.debug('[TF Handler]: Email sent');
    }

    // HELPER FUNCTIONS
    // This method removes the token from the URL
    public static UrlData removeToken(String url) {
        String baseUrl = '';
        String token = null;

        if(url.contains('?shared_token=')) {
            // Split it into 2 parts
            List<String> splitUrl = url.split('\\?shared_token=');
            baseUrl = splitUrl[0];
            token = splitUrl.size() > 1 ? splitUrl[1] : '';
        } else {
            baseUrl = url;
            token = null;
        }
    
        // Return the custom object with url and token
        return new UrlData(baseUrl, token);
    }
        
    // Structure class
    public class UrlData {
        public String url;
        public String shared_token;
        
        public UrlData(String url, String shared_token) {
            this.url = url;
            this.shared_token = shared_token;
        }
    }
}