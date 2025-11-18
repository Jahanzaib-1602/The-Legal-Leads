//trigger OrderTrigger on Order (before update) {
    //if (Trigger.isBefore && Trigger.isUpdate) {
    //    LeadOrderCalculatorHandler.handleOrderCalculations(Trigger.oldMap, Trigger.newMap);
  //  }
//}



trigger OrderTrigger on Order (after update) {
        LeadOrderCalculatorHandler.handleOrderCalculations(Trigger.oldMap, Trigger.newMap);
}


//trigger LeadOrderNotifyAccountingChanges on Order(after update) {
  //LeadOrderStatusEmailNotification.messageTriggerHandler(Trigger.oldMap, Trigger.newMap);
  // for calculator handler
  //LeadOrderCalculatorHandler.handleOrderCalculations(Trigger.oldMap, Trigger.newMap);
// }