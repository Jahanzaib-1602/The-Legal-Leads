trigger LeadValidationTrigger on Lead (after insert, after update) {

    /*List<Lead> piLiveTransferLeads = new List<Lead>();

    if(Trigger.isInsert)
    {
        for (Lead newLead : Trigger.new) {
            if(newLead.Campaign_Type__c == 'PI - Live Transfer')
            {
                piLiveTransferLeads.add(newLead);
            }
        }
    }

    if(Trigger.isUpdate)
    {
        Map<Id, Lead> oldLeads = new Map<Id,Lead>(Trigger.old);
        for (Lead newLead : Trigger.new) {
            if((newLead.Campaign_Type__c == 'PI - Live Transfer')&&(oldLeads.get(newLead.Id).Campaign_Type__c != newLead.Campaign_Type__c))
            {
                piLiveTransferLeads.add(newLead);
            }
        }
    }
 /*   
    if(Trigger.isUpdate)
    {
        Map<Id, Lead> oldLeads = new Map<Id,Lead>(Trigger.old);
        for (Lead newLead : Trigger.new) {
            if((newLead.Campaign_Type__c == 'PI - Live Transfer')&& newLead.Walker_Ping_Response__c == null)
            {
                piLiveTransferLeads.add(newLead);
            }
        }
    }
 */   
    /*if(piLiveTransferLeads.size()!=0)
    {
        /*
        Set<String> primaryPhoneSet = new Set<String>();
        //Set<String> caseTypeSet = new Set<String>();
        
        for (Lead newLead : piLiveTransferLeads) {
            primaryPhoneSet.add(newLead.Phone);
            //caseTypeSet.add(newLead.Type_Of_Legal_Problem__c);
        }

        Date ninetyDaysAgo = Date.today().addDays(-90);
        List<Lead> matchingLeads = [SELECT Id, Phone, Walker_Ping_Response__c FROM Lead WHERE Phone IN :primaryPhoneSet AND CreatedDate >= :ninetyDaysAgo];

        Map<String, String> leadMap = new Map<String, String>();
        for (Lead lead : matchingLeads) {
            leadMap.put(lead.Phone, lead.Walker_Ping_Response__c);
        }

        for (Lead newLead : piLiveTransferLeads) {
            String leadKey = newLead.Phone;

            if (leadMap.containsKey(leadKey)) {
                newLead.Walker_Ping_Response__c = 'Duplicate';
            } else {
                newLead.Walker_Ping_Response__c = 'Validated';
            }
        }*/
        //555-555-1212
        /*String phoneNumber = '';
        //if(piLiveTransferLeads[0].Primary_Phone__c!=null)
        if(piLiveTransferLeads[0].Phone!=null)
        {
            phoneNumber = piLiveTransferLeads[0].Phone.deleteWhitespace();
        }

        if(ValidateDuplicateLead.checkPhone(phoneNumber) && piLiveTransferLeads[0].Type_Of_Legal_Problem__c != null)
        {
            ValidateDuplicateLead.PostLeadTpDuplicate(piLiveTransferLeads[0].Id);
        }
    }*/
}