public class CustomerPortalNotificationUpdate {
    public static void HandleLiveTransferNotifications(List<Client__c> triggerNew, Map<Id, Client__c> triggerOldMap){
        System.debug('[CustomerPortalNotificationUpdate] Logger: start');
        String fieldNameToMonitor = 'Live_Transfer_Call_Status__c';
        Map<Case,Client__c> relatedCaseIds = new Map<Case,Client__c>();
        for (Client__c newClient : triggerNew) {
            Client__c oldClient = triggerOldMap.get(newClient.Id);
            if (oldClient != null && oldClient.get(fieldNameToMonitor) != newClient.get(fieldNameToMonitor)) {
                if (newClient.get(fieldNameToMonitor) == 'Client Unavailable For Transfer') {
                    List<Case> relatedCases = [SELECT Id, Status, OwnerId, CaseNumber, Reason__c FROM Case WHERE Lead_Name__c = :newClient.Id order by Created_Date__c desc limit 1];
                    for (Case c : relatedCases) {
                        if((c.Status == 'In Progress' || c.Status == 'New' || c.Status == 'On Hold' || c.Status == 'Escalated' || c.Status == 'Duplicate Support Reason')
                         && c.Reason__c == 'RECONNECT REQUESTS'){
                            relatedCaseIds.put(c, newClient);
                        }
                    }
                    System.debug('relatedCaseIds: ' + relatedCaseIds);
                    sendNotification(relatedCaseIds);
                }
            }
        }
        System.debug('[CustomerPortalNotificationUpdate] Logger: end');
    }
    // bp id: 005Ui000000m3ZtIAI
    private static void sendNotification(Map<Case,Client__c> cases) {
        try{
            for (Case c : cases.keySet()) {
                Client__c client = cases.get(c);
                String text = 'Case #' + c.CaseNumber + ' the client ' + client.Name + ' : '+client.Phone__c +' is unavailable for live transfer.';
                Messaging.CustomNotification notification = new Messaging.CustomNotification();
                notification.setTitle('Unsuccessful Live Transfer');
                notification.setBody(text);
                CustomNotificationType notificationType = [SELECT Id, DeveloperName 
                     FROM CustomNotificationType 
                     WHERE DeveloperName='CustomerPortalcaseNotification'];
                notification.setNotificationTypeId(notificationType.Id);
                notification.setTargetId(c.Id);
                Set<String> recipients = new Set<String>();
                recipients.add(c.OwnerId);
                notification.send(recipients);
                System.debug('[CustomerPortalNotificationUpdate] Notification sent successfully to: ' + recipients);
            }
        }
        catch(Exception e){
            System.debug('[CustomerPortalNotificationUpdate] Error: ' + e.getMessage());
        }
    }
}