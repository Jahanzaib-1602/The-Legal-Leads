trigger RelatedTheClientsCampaigntypeTrigger on Client__c (after insert, after update, before delete) {

    if(Trigger.isInsert){
        RelatedCampaignTypesController.getRelatedCampaignTypes(Trigger.new);
    }
    if(Trigger.isUpdate){
        List<Client__c> toSubList = RelatedCampaignTypesController.checkFlipedField(Trigger.new, Trigger.old);
        List<Client__c> toSubListOld = RelatedCampaignTypesController.checkIfNotRelatedAnymore(Trigger.new, Trigger.old);
        
        List<Client__c> newTrigger = new List<Client__c>();
        List<Client__c> oldTrigger = new List<Client__c>();
        
        for(Client__c c: Trigger.new){
            if(!toSubList.contains(c)){
                newTrigger.add(c);
            }
        }
        for(Client__c c: Trigger.old){
            if(!toSubListOld.contains(c)){
                oldTrigger.add(c);
            }
        }
        
        RelatedCampaignTypesController.getRelatedCampaignTypes(newTrigger);
        RelatedCampaignTypesController.getRelatedCampaignTypesDelete(oldTrigger);
    }
    if(Trigger.isDelete){
        RelatedCampaignTypesController.getRelatedCampaignTypesDelete(Trigger.old);
    }
}