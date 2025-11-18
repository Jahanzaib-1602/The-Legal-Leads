trigger Vendor_LeadOrder_Delivered_Count_Trigger on Client__c (after insert, after update, after delete) {

    List<Client__c> newClients = Trigger.isInsert || Trigger.isUpdate ? Trigger.new : new List<Client__c>();
    List<Client__c> oldClients = Trigger.isUpdate || Trigger.isDelete ? Trigger.old : new List<Client__c>();


    Vendor_LeadOrder_Delivered_TriggerHelper.processChangedClients(newClients, oldClients);
}