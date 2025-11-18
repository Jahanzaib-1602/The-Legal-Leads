trigger FeedCommentTrigger on FeedComment (after insert, after update) {
    Set<Id> caseIds = new Set<Id>();
    Set<Id> otherIds = new Set<Id>();

    // Collect case Ids associated with the new or updated FeedItems
    for (FeedComment feedItem : Trigger.new) {
        if (feedItem.ParentId != null && feedItem.ParentId.getSObjectType() == Case.SObjectType) {
            caseIds.add(feedItem.ParentId);
        }else{
            if(feedItem.ParentId != null){
                otherIds.add(feedItem.ParentId);
            }
        }
    }

    // Query the Cases related to the FeedItems
    Map<Id, Case> casesMap = new Map<Id, Case>([SELECT Id, OwnerId FROM Case WHERE Id IN :caseIds]);
    Map<Id, Task> tasksMap = new Map<Id, Task>([SELECT Id, OwnerId, WhatId FROM Task WHERE Id IN :otherIds]);
    Map<Id, Event> eventsMap = new Map<Id, Event>([SELECT Id, OwnerId, WhatId FROM Event WHERE Id IN :otherIds]);
    
    Set<Id> caseRelatedMap = new Set<Id>();
    Map<Id, Id> TaskCase = new Map<Id, Id>();
    
    for(Task task: tasksMap.values()){
        if(task.WhatId.getSObjectType() == Case.SObjectType){
            caseRelatedMap.add(task.Id);
            TaskCase.put(task.Id, task.WhatId);
        }
    }
    for(Event task: eventsMap.values()){
        if(task.WhatId.getSObjectType() == Case.SObjectType){
            caseRelatedMap.add(task.Id);
            TaskCase.put(task.Id, task.WhatId);
        }
    }
    
    Map<Id, Case> RelatedCaseMap = new Map<Id, Case>([SELECT Id, OwnerId FROM Case WHERE Id IN :TaskCase.values()]);
    
    Set<Id> relatedIds = new Set<Id>();
    relatedIds.addAll(casesMap.keyset());
    relatedIds.addAll(caseRelatedMap);
    
    CustomNotificationType notificationType = [SELECT Id, DeveloperName 
             FROM CustomNotificationType 
             WHERE DeveloperName='CustomerPortalcaseNotification'];

    // Iterate through the FeedItems to identify changes and send notifications
    for (FeedComment feedItem : Trigger.new) {
        if (relatedIds.contains(feedItem.ParentId)) {
            Case relatedCase = new Case();
            if(feedItem.ParentId.getSObjectType() == Case.SObjectType){
                relatedCase = casesMap.get(feedItem.ParentId);
            }else{
                relatedCase = RelatedCaseMap.get(TaskCase.get(feedItem.ParentId));
            }
                

        Messaging.CustomNotification notification = new Messaging.CustomNotification();

        // Set the contents for the notification
        notification.setTitle('New Case`s Feed update');
        notification.setBody('Case Updated , Click in this notification to see the change ');

        // Set the notification type and target
        notification.setNotificationTypeId(notificationType.Id);
        notification.setTargetId(relatedCase.Id);
            try {
                Set<String> recipients = new Set<String>();
                recipients.add(relatedCase.OwnerId);
              notification.send(recipients);
          }
            catch (Exception e) {
                System.debug('Problem sending notification: ' + e.getMessage());
            }
        }
    }

}