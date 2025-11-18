trigger NewCaseNotifications on Case (after insert) {
    //Map<Id, Case> oldCasesMap = new Map<Id, Case>([SELECT Id, CreatedDate FROM Case WHERE Id IN :Trigger.newMap.keySet()]);
    NewCaseHandler.HandleNewCase(Trigger.new);
}