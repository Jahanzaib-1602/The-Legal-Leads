trigger ClosedCaseStatusTrigger on Case (after update) {
    ClosedCaseStatusHandler.closedCase(Trigger.new,Trigger.old);
}