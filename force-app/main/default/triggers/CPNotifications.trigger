trigger CPNotifications on Client__c (after update) {
    CustomerPortalNotificationUpdate.HandleLiveTransferNotifications(Trigger.new, Trigger.oldMap);
}