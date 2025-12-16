trigger ProspectTrigger on Lead (before insert, after update,after insert) 
{
    if(Trigger.isBefore)
    {
        ProspectTriggerHandler.beforeInsertHandler(Trigger.New);
    }
    if (Trigger.isAfter && Trigger.isUpdate) {
        Lead prospect = Trigger.new[0];
        Lead oldProspect = Trigger.oldMap.get(prospect.Id);
        if (prospect.Plaid_ID__c != null && prospect.Plaid_ID__c != oldProspect.Plaid_ID__c) {
            System.enqueueJob(new GeneratePlaidPdf(prospect.Plaid_ID__c ,prospect.Id ));
            System.debug('In ProspectTrigger - Trigger.isUpdate');
            Plaid_Prospect__e plaidEvent = new Plaid_Prospect__e();
            EventBus.publish(plaidEvent);
            System.debug('In ProspectTrigger - Trigger.isUpdate - Data Changed');
        }        
    }
    
}