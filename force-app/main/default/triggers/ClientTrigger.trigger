//V3 Final : Trigger on Client object capable of handling both:
//Existing Trigger Functionality for Client Trigger Handler
//New Trigger Logic(Functionality) for Client Refund Handler for managing Vendor Lead Status on individual Client Records
//This version is updated to include the 'after update' event and call the new ClientRefundHandler.

trigger ClientTrigger on Client__c (before insert, after insert, after update) {
    // --- BEFORE LOGIC (for Client Trigger Handler Before Insert Handler) ---
    if (Trigger.isBefore) {
        ClientTriggerHandler.beforeInsertHandler(Trigger.new);
    }
    // --- AFTER LOGIC ( Add additional new  CRH call below) ---
    else if (Trigger.isAfter) {
        
        // --- 1. ADD THE NEW REFUND HANDLER CALL HERE ---
        // This will run first for BOTH 'after insert' and 'after update' events.
        ClientRefundHandler.processClientRefunds(Trigger.oldMap, Trigger.newMap);
        
        // --- 2. EXISTING PRODUCTION LOGIC REMAINS UNCHANGED ---
        // This will continue to execute exactly as it does today, after the refund handler runs.
        if (Trigger.isInsert) {
            ClientTriggerHandler.afterInsertHandler(Trigger.new);
        }
        else if (Trigger.isUpdate) {
            ClientTriggerHandler.afterUpdateHandler(Trigger.new, Trigger.oldMap);
        }
    }
}




/** V2 : Incomplete Sandbox to PROD Trigger with Client Trigger Handler and Client Refund Handler
 * 
 * @description: Single trigger on the Client__c object. 
 * Handles all before and after logic by delegating to handler classes.
 * This version is updated to include the 'after update' event and call the new ClientRefundHandler.
 
trigger ClientTrigger on Client__c (before insert, after insert, after update) {

    // --- BEFORE LOGIC ---
    if (Trigger.isBefore) {
        // Your existing before-insert logic remains unchanged.
        if (Trigger.isInsert) {
            ClientTriggerHandler.beforeInsertHandler(Trigger.new);
        }
    }
    // --- AFTER LOGIC ---
    else if (Trigger.isAfter) {
        
        // --- ADD THIS NEW CALL ---
        // Call the new refund handler. This needs to run for BOTH 'after insert' and 'after update'.
        // The handler is smart enough to handle both contexts.
        ClientRefundHandler.processClientRefunds(Trigger.oldMap, Trigger.newMap);
        // --- END OF NEW CODE ---


        // --- KEEP YOUR EXISTING CALL ---
        // This will continue to run ONLY for 'after insert', as it did before.
        if (Trigger.isInsert) {
            ClientTriggerHandler.afterInsertHandler(Trigger.new);
        }
    }
}

*/

/* V1: Sandbox incomplete trigger
 * 
trigger ClientTrigger on Client__c (before insert, after insert)
{
    if(Trigger.isBefore)
    {
        ClientTriggerHandler.beforeInsertHandler(Trigger.New);
    }
    else if(Trigger.isAfter)
    {
        ClientTriggerHandler.afterInsertHandler(Trigger.New);
    }
}
*/