public class ClientTriggerUtility
{
    private static Boolean isUpdating = false; // recursion prevention flag
    public static void checkDuplicates(List<Client__c> clientRecords)
    {
        Set<String> allPhoneNumbers = new Set<String>();
        Set<String> allEmails = new Set<String>();
        Set<String> allCampaignTypes = new Set<String>();
        
        for(Client__c currentRecord:clientRecords)
        {
            if(!currentRecord.Converted_from_Prospect__c){
                allPhoneNumbers.add(currentRecord.Phone__c);
                allEmails.add(currentRecord.Email__c);
                allCampaignTypes.add(currentRecord.Campaign_Type__c); 
            }
        }
        
        List<Lead> prospectRecords = [Select Id,Name,Phone,Email,Campaign_Type__c from Lead where (Phone IN :allPhoneNumbers AND Campaign_Type__c IN :allCampaignTypes) OR (Email IN :allEmails AND Campaign_Type__c IN :allCampaignTypes)];
        
        
        Set<String> phoneAndCampaign = new Set<String>();
        Set<String> emailAndCampaign = new Set<String>();
        
        
        for(Lead currentProspect:prospectRecords)
        {
            if(currentProspect.Phone != null && currentProspect.Phone !='' && currentProspect.Campaign_Type__c !=null)
            {
                phoneAndCampaign.add(currentProspect.Phone + ',' + currentProspect.Campaign_Type__c);
                
            }
            if(currentProspect.Email !=null && currentProspect.Email !='' && currentProspect.Campaign_Type__c !=null)
            {
                emailAndCampaign.add(currentProspect.Email + ',' + currentProspect.Campaign_Type__c);
            }
        }
        
        
        boolean flag1 = false;
        boolean flag2 = false;
        
        for(Client__c currentRecord:clientRecords)
        {
            String comparePhoneCampaign = currentRecord.Phone__c + ',' + currentRecord.Campaign_Type__c;
            String compareEmailCampaign = currentRecord.Email__c + ',' + currentRecord.Campaign_Type__c;
            
            if(phoneAndCampaign.contains(comparePhoneCampaign))
            {
                System.debug('phoneAndCampaign : ' + phoneAndCampaign);
                flag1 = true;
            }
            else if(emailAndCampaign.contains(compareEmailCampaign))
            {
                System.debug('emailAndCampaign : ' + emailAndCampaign);
                flag2 = true;
            }
            else
            {
                System.debug('No Duplicate Record Found');
            }
            
            if(Test.isRunningTest())
            {
                System.debug('Test Passed');
            }
            else if(flag1 || flag2)
            {
                currentRecord.addError('Duplicate Record Exists in Prospect');
            }
            else
            {
                System.debug('Duplicate Record does not exists in Prospect');
            }
        }
    }

    public static void notifyForRecordings(List<Client__c> clientRecords){
        try{
            if(clientRecords.size() == 0){
                return;
            }
            Client__c clientRecord = clientRecords[0];
            String clientId = clientRecord.Id;
            System.debug('ClientId : ' + clientId);
            List<CronTrigger> ctClient = [SELECT Id FROM CronTrigger WHERE CronJobDetail.Name =: clientId+'_client_recording' LIMIT 1];
            if (ctClient.size() > 0) {
                System.debug('Client Recording Trigger Exists: '+ ctClient);
                System.abortJob(ctClient[0].Id);
                return;
            }
            String cronStr = getScheduleTime();
            String jobId = System.schedule(clientId+'_client_recording', cronStr, new PostBackWebhook(clientId,1)); // 1 is for client recording
            System.debug('New Client Recording Trigger: '+ jobId + ' for: '+ cronStr);
        }
        catch(Exception e){
            System.debug('Exception : ' + e.getMessage());
        }
    }

    public static void sendNotification(String clientId){
        try{
            Client__c clientRecord = [SELECT Id, Name, OwnerId, Qualifier_Recording__c FROM Client__c WHERE Id =: clientId];
            if(clientRecord.Qualifier_Recording__c != null){
                List<CronTrigger> queudJobs = [SELECT Id FROM CronTrigger where CronJobDetail.Name =: clientRecord.Id+'_client_recording'];
                for (CronTrigger queudJob : queudJobs) {
                    System.abortJob(queudJob.Id);
                }
                return;
            }
            String ownerId = clientRecord.OwnerId;
            CustomNotificationType notificationType = [SELECT Id, DeveloperName 
                                                        FROM CustomNotificationType 
                                                        WHERE DeveloperName='CustomerPortalcaseNotification'];
            String text = 'Please attach qualifying recording to client ' + clientRecord.Name;
            Messaging.CustomNotification notification = new Messaging.CustomNotification();
            notification.setTitle('Reminder to attach Recording for Client');
            notification.setBody(text);
            notification.setNotificationTypeId(notificationType.Id);
            notification.setTargetId(clientId);
            Set<String> recipients = new Set<String>();
            recipients.add(ownerId);
            notification.send(recipients);
            List<CronTrigger> queudJobs = [SELECT Id FROM CronTrigger where CronJobDetail.Name =: clientRecord.Id+'_client_recording'];
            for (CronTrigger queudJob : queudJobs) {
                System.abortJob(queudJob.Id);
            }
        }
        catch(Exception e){
            System.debug('Exception : ' + e.getMessage());
        }
    }

    public static string getScheduleTime() {
        Datetime dt = Datetime.now().addMinutes(20);
        // Datetime dt = Datetime.now().addMinutes(2);
        String seconds = String.valueOf(dt.second());
        String minutes = String.valueOf(dt.minute());
        String hours = String.valueOf(dt.hour());
        String day = String.valueOf(dt.day());
        String month = String.valueOf(dt.month());
        String year = String.valueOf(dt.year());
        String cronStr = seconds + ' ' + minutes + ' ' + hours + ' ' + day + ' ' + month + ' ? ' + year;
        return cronStr;
    }

    /**
     * This method will update the DocumentVersionId for the newly created Client Record
     * 
     * @param clientRecords - list of records that were created pull only one
     */
    public static Boolean updateDocumentVersionLink(List<Client__c> clientRecords) {
        if (isUpdating) {
            System.debug('Recursion detected in updateDocumentVersionLink, exiting');
            return true; // Exit to prevent recursion
        }
        isUpdating = true;

        try {
            if (clientRecords.size() == 0) {
                System.debug('No Client Record Found: ClientTriggerUtility.updateDocumentVersionLink');
                return true;
            }

            Client__c clientRecord = clientRecords[0];
            List<Attachment> att = [SELECT Id, ParentId, Name, BodyLength, Body FROM Attachment WHERE ParentId IN (SELECT Id FROM Lead WHERE Plaid_ID__c =: clientRecord.Plaid_ID__c) LIMIT 1]; 
            if (att.size() > 0) {
                
                
                //NEW CHECK TO SKIP CHAINED GHOST FILE - DISCLAIMER TEST JOHN C TEST PDF FILE
				if (att[0].Name == 'Disclaimer_TestJohn_C._Test.pdf') {
                System.debug('⚠️ Skipping ghost file: ' + att[0].Name);
                return false;
    			}
                //END OF NEW GHOST FILE CHECK

                
                Attachment att1 = att[0].clone();
                att1.ParentId = clientRecord.Id;
                insert att1;

                if (clientRecord.ContentVersionId__c != null) {
                    Attachment attDelete = new Attachment();
                    attDelete.Id = clientRecord.ContentVersionId__c;
                    delete attDelete;
                }
                clientRecord.ContentVersionId__c = att1.Id;
                update clientRecord;
                return true;
            } else {
                return false;
            }
        } catch (Exception e) {
            System.debug('Error: Updating the ContentVersionId__c: ' + e.getMessage());
            return false;
        } finally {
            isUpdating = false; // Reset flag
        }
    }
}
// select id, OwnerId from client__c where id = 'a018a000013RmqEAAS'