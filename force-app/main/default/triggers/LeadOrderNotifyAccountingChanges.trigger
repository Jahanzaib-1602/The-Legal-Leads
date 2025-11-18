trigger LeadOrderNotifyAccountingChanges on Order(after update) {
  LeadOrderStatusEmailNotification.messageTriggerHandler(
    Trigger.oldMap,
    Trigger.newMap
  );
}