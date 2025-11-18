trigger FeedItemTrigger on FeedItem (after insert, after update) {
    
    System.debug('finally_here');
    Set<Id> caseIds = new Set<Id>();

    // Collect case Ids associated with the new or updated FeedItems
    for (FeedItem feedItem : Trigger.new) {
        if (feedItem.ParentId != null && feedItem.ParentId.getSObjectType() == Case.SObjectType) {
            caseIds.add(feedItem.ParentId);
        }
    }

    // Query the Cases related to the FeedItems
    Map<Id, Case> casesMap = new Map<Id, Case>([SELECT Id, OwnerId FROM Case WHERE Id IN :caseIds]);
    CustomNotificationType notificationType = [SELECT Id, DeveloperName 
             FROM CustomNotificationType 
             WHERE DeveloperName='CustomerPortalcaseNotification'];

    // Iterate through the FeedItems to identify changes and send notifications
    for (FeedItem feedItem : Trigger.new) {
        if (feedItem.ParentId != null && feedItem.ParentId.getSObjectType() == Case.SObjectType) {
            Case relatedCase = casesMap.get(feedItem.ParentId);

        Messaging.CustomNotification notification = new Messaging.CustomNotification();

        // Set the contents for the notification
        notification.setTitle('New Case`s Feed update');
        notification.setBody('Case Updated , Click in this notification to see the change ');
        String caseLink = URL.getOrgDomainURL().toExternalForm() + '/' + relatedCase.Id;

        // Set the notification type and target
        notification.setNotificationTypeId(notificationType.Id);
        notification.setTargetId(relatedCase.Id);
            try {
                Set<String> recipients = new Set<String>();
                recipients.add(relatedCase.OwnerId);
              notification.send(recipients);
              ChatterUpdateNotifier.sendEmailNotification(relatedCase,caseLink);
          }
            catch (Exception e) {
                System.debug('Problem sending notification: ' + e.getMessage());
            }
        }
    }
}