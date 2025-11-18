public with sharing class Add_Remove_in_Five9List {

    @RemoteAction
    @AuraEnabled
    public static List<Map<String,String>> getListNames() {
        List<Map<String,String>> listNames = new List<Map<String,String>>();
        List<ListView> listViews = [SELECT Id, Name, SObjectType FROM ListView WHERE SObjectType = 'Lead'];
        System.debug('listViews: '+listViews);
        for (ListView listView : listViews) {
            Map<String,String> listViewMap = new Map<String,String>();
            listViewMap.put('Id', listView.Id);
            listViewMap.put('Name', listView.Name);
            listNames.add(listViewMap);
        }
        System.debug('listNames: '+listNames);
        return listNames;
    }

    @RemoteAction
    @AuraEnabled
    public static List<Map<String,String>> getFive9ListName() {
        List<Map<String,String>> listNames = new List<Map<String,String>>();
        List<Five9LSP__Five9_List__c> listViews = [SELECT Id, Name FROM Five9LSP__Five9_List__c];
        System.debug('listViews: '+listViews);
        for (Five9LSP__Five9_List__c listView : listViews) {
            Map<String,String> listViewMap = new Map<String,String>();
            listViewMap.put('Id', listView.Id);
            listViewMap.put('Name', listView.Name);
            listNames.add(listViewMap);
        }
        System.debug('listNames: '+listNames);
        return listNames;
    }

    //TODO: Add a method to get the report names
    @RemoteAction
    @AuraEnabled
    public static List<Map<String,String>> getReportNames() {
        List<Map<String,String>> reportNames = new List<Map<String,String>>();
        List<Report> reports = [SELECT Id, Name FROM Report];
        System.debug('reports: '+reports);
        for (Report report : reports) {
            Map<String,String> reportMap = new Map<String,String>();
            reportMap.put('Id', report.Id);
            reportMap.put('Name', report.Name);
            reportNames.add(reportMap);
        }
        System.debug('reportNames: '+reportNames);
        return reportNames;
    }

    //TODO: Add a method to update the leads in the reports once we have POC on delete the leads from the list for reports.
    // refer this https://ideas.salesforce.com/s/idea/a0B8W00000GdaNgUAJ/query-for-report-type-in-soql-query-on-reports

    @RemoteAction
    @AuraEnabled
    public static void report(string urlp, String listName) {
        String objectName = 'Lead';
        String filterId = urlp;
        if(filterId == ''){
            return;
        }
        String baseUrl = URL.getOrgDomainUrl().toExternalForm();
        String endPoinURL = baseUrl+'/services/data/v50.0/sobjects/'+ objectName +'/listviews/'+ filterId +'/describe';
        System.debug(endPoinURL);
        updateLeads(endPoinURL, listName,UserInfo.getUserId());
    }

    @future(callout=true)
    public static void updateLeads(String endPoinURL, String listName, String userId){
        if(userId == 'TEST'){
            return;
        }
        String Five9targetId = '';
        try{
            System.debug('[report_test.updateLeads] start:');
            HttpRequest req = new HttpRequest();
            req.setEndpoint(endPoinURL);
            req.setMethod('GET');
            req.setHeader('Authorization', 'Bearer ' + UserInfo.getSessionId());
            // System.debug('Bearer ' + UserInfo.getSessionId());
            Http http = new Http();
            HttpResponse response = http.send(req);
            if( response.getStatusCode() == 200 ) {
                System.debug('Success response from Salesforce service');
                Map<String, Object> tokenResponse = (Map<String, Object>) JSON.deserializeUntyped(response.getBody());
                String query = (String) tokenResponse.get('query');
                List<Lead> leads = Database.query(query);
                Integer count = 0;
                DateTime startTime = DateTime.now();
                Five9LSP__Five9_List__c five9List = [SELECT Id FROM Five9LSP__Five9_List__c WHERE Name = :listName limit 1];
                Five9targetId = five9List.Id;
                List<Five9LSP__Five9_List_Item__c> listItems = [SELECT Five9LSP__Lead__c FROM Five9LSP__Five9_List_Item__c WHERE Five9LSP__Five9_List__c = :five9List.Id];
                Set<String> leadIds = new Set<String>();
                for(Five9LSP__Five9_List_Item__c item : listItems){
                    leadIds.add(item.Five9LSP__Lead__c);
                }
                System.debug('Updating leads: '+leads.size()+' leads found');
                Boolean flag = true;
                List<CronTrigger> jobs = [SELECT Id FROM CronTrigger];
                Integer jobCount = jobs.size();
                for(Lead l : leads){
                    if(count >= 55 || jobCount >=90){
                        startTime = DateTime.now();
                        String cronStr = getScheduleTime(100);
                        String jobId =System.schedule('Five9_Add_Continous'+String.valueOf(Datetime.now()), cronStr, new PostBackWebhook(5,endPoinURL,listName,userId)); // case 2 is for adding the lead to the list
                        System.debug('Waiting for 1 minute');
                        startTime = DateTime.now();
                        count = 0;
                        flag = false;
                        break;
                    }
                    if (leadIds.contains(l.Id)) {
                        continue;
                    }
                    String cronStr = getScheduleTime(50);
                    System.schedule(l.Id+'_Five9_Add_'+String.valueOf(Datetime.now()), cronStr, new PostBackWebhook(l.Id,2, five9List.Id)); // case 2 is for adding the lead to the list
                    ++count;
                    ++jobCount;
                }
                if(flag){
                    CustomNotificationType notificationType = [SELECT Id, DeveloperName 
                        FROM CustomNotificationType 
                        WHERE DeveloperName='CustomerPortalcaseNotification']; 
                    String notificationMessage = 'Leads added to Five9 list: '+listName+' successfully';
                    Messaging.CustomNotification notification = new Messaging.CustomNotification();
                    notification.setTitle('Five9 List Update');
                    notification.setBody(notificationMessage);
                    notification.setTargetId(five9List.Id);
                    notification.setNotificationTypeId(notificationType.Id);
                    Set<String> recipients = new Set<String>();
                    recipients.add(userId);
                    notification.send(recipients);
                    System.debug('Success Notification for Five9 List Update sent');
                    System.debug('[report_test.updateLeads] end:');
                }
            }
        }
        catch(Exception e){
            CustomNotificationType notificationType = [SELECT Id, DeveloperName 
                    FROM CustomNotificationType 
                    WHERE DeveloperName='CustomerPortalcaseNotification']; 
            String notificationMessage = 'Unable to update the Five9 list: '+listName;
            Messaging.CustomNotification notification = new Messaging.CustomNotification();
            notification.setTitle('Five9 List Update failed');
            notification.setBody(notificationMessage);
            notification.setTargetId(Five9targetId);
            notification.setNotificationTypeId(notificationType.Id);
            Set<String> recipients = new Set<String>();
            recipients.add(userId);
            notification.send(recipients);
        }
    }
    
    public static void updateField(String leadId, String listId){
        if(leadId == 'TEST'){
            return;
        }
        Lead lead = [SELECT Add_to_f9list_id__c FROM Lead WHERE Id = :leadId];
        lead.Add_to_f9list_id__c = listId;
        update lead;
    }

    
    public static void cleanJobs(){
        List<CronTrigger> jobs = [SELECT Id, CronJobDetail.Name FROM CronTrigger WHERE (CronJobDetail.Name LIKE '%_Five9_Add_%'
        or CronJobDetail.Name LIKE 'Five9_Cleanup_%') and NextFireTime = null];
        for(CronTrigger job : jobs){
            System.abortJob(job.Id);
        }
        List<CronTrigger> jobs1 = [SELECT Id, CronJobDetail.Name FROM CronTrigger WHERE (CronJobDetail.Name LIKE '%_Five9_Remove_%'
        or CronJobDetail.Name LIKE 'Five9_Cleanup_%') and NextFireTime = null];
        for(CronTrigger job : jobs1){
            System.abortJob(job.Id);
        }
    }
    

    // TODO: Scheduled way to remove the leads from the list if needed
    @future(callout=true)
    @RemoteAction
    @AuraEnabled
    public static void removeFive9Leads(String five9ListId){
        if(five9ListId == 'TEST'){
            return;
        }
        try{
            //cleanJobs();
            System.debug('[report_test.removeFive9Leads] start:');
            List<String> listIdsToUpdate = new List<String>{five9ListId};
            for(String listId : listIdsToUpdate){
                List<Five9LSP__Five9_List_Item__c> listItems = [SELECT Id, Five9LSP__Lead__c FROM Five9LSP__Five9_List_Item__c WHERE Five9LSP__Five9_List__c = :listId];
                Integer count = 0;
                DateTime startTime = DateTime.now();
                List<CronTrigger> jobs = [SELECT Id FROM CronTrigger];
                Integer jobCount = jobs.size();
                for(Five9LSP__Five9_List_Item__c item : listItems){
                    if(count >= 55 || jobCount >=90){
                        String cronStr = getScheduleTime(100);
                        String jobId =System.schedule('Five9_Remove_Continous'+String.valueOf(Datetime.now()), cronStr, new PostBackWebhook(five9ListId,6)); // case 2 is for adding the lead to the list
                        System.debug('Waiting for 1 minute');
                        count = 0;
                        break;
                    }
                    String cronStr = getScheduleTime(50);
                    System.schedule(item.Five9LSP__Lead__c+'_Five9_Remove_'+String.valueOf(Datetime.now()), cronStr, new PostBackWebhook(item.Five9LSP__Lead__c,3, listId)); // case 3 is for removing the lead from the list
                    ++count;
                    ++jobCount;
                }
            }

            System.debug('[report_test.removeFive9Leads] end:');
        }
        catch(Exception e){
            System.debug('Error: '+e.getMessage());
        }
    }

    public static void removeField(String leadId, String listId){
        if(leadId == 'TEST'){
            return;
        }
        Lead lead = [SELECT Delete_from_f9list_id__c FROM Lead WHERE Id = :leadId];
        lead.Delete_from_f9list_id__c = listId;
        update lead;
    }

    public static string getScheduleTime(Integer givenSeconds) {
        Datetime dt = Datetime.now().addSeconds(givenSeconds);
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

}