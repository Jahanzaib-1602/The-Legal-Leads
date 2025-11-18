trigger ClientCaseMappingTrigger on Case (after insert) {
	ClientCaseMappingHandler.UpdateClients(Trigger.new);
}