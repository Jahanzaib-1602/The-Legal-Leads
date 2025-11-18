public class CreateLeadFromClientController {
    @AuraEnabled
    public static List<String> getCampaignTypePicklistValues() {
        List<String> pickListValuesList= new List<String>();
		Schema.DescribeFieldResult fieldResult = Lead.Campaign_Type__c.getDescribe();
		List<Schema.PicklistEntry> ple = fieldResult.getPicklistValues();
		for( Schema.PicklistEntry pickListVal : ple){
			pickListValuesList.add(pickListVal.getLabel());
		}     
		return pickListValuesList;
    }

    @AuraEnabled
    public static LeadDetails createLead(Id clientId, String campaignType)
    {

        Savepoint sp=Database.setSavepoint();
        try
        {
            LeadDetails nameAndUrl = new LeadDetails();

            Lead newLead = new Lead();
            newLead.Cloned__c = true;
            
            List<Lead_to_Client_Mapping__mdt> metadata = [Select Client_Field__c, Lead_Field__c  from Lead_to_Client_Mapping__mdt];
            System.debug(metadata);

            Map<String, String> clientToleadMap = new Map<String, String>(); 
            
            for(Lead_to_Client_Mapping__mdt ld:metadata)
            {
                clientToleadMap.put(ld.Client_Field__c, ld.Lead_Field__c);
            }
            
            String queryString = 'Select ID,Name ,firm2__r.name';
            String idOfLead = clientId;
            String objName = ' From Client__c where Id=:clientId';
            
            for(String key:clientToleadMap.KeySet())
            {
                queryString += ',' + key;
            }
            queryString += objName;

            List<String> notTransferFields = new List<String>();

            notTransferFields.add('Transfer_TimeStamp__c');
            notTransferFields.add('Where_did_you_buy_product__c');
            notTransferFields.add('Deal_Closed_Time__c');
            notTransferFields.add('Retain_Date__c');
            notTransferFields.add('Lead_Status__c');
            notTransferFields.add('Law_Firm_Group__c');
            notTransferFields.add('Lead_Order__c');
            notTransferFields.add('USE_THIS_LEAD_ORDER__c');
            notTransferFields.add('document__c');
            notTransferFields.add('IP_ADDRESS__c');
            notTransferFields.add('Qualifier_Recording__c');
            notTransferFields.add('When_1st_exposed_used__c');
            notTransferFields.add('When_last_exposed_used__c');
            notTransferFields.add('QC_Manager__c');
            notTransferFields.add('Product_Type__c');
                
            system.debug(notTransferFields );
  
            for (String field : notTransferFields)
            {
                if(field != 'Transfer_TimeStamp__c'){
                    queryString = queryString.remove(',' + field);
                }
            }

            Client__c clientRecord = Database.query(queryString);
            Boolean vendorAlreadyPaid = false;
            if(clientRecord.get('Vendor_Payout_Date__c') != null){
                vendorAlreadyPaid = true;
            }
            if (vendorAlreadyPaid) {
                notTransferFields.add('Vendor__c');
                notTransferFields.add('Vendor_Billable_Date__c');
                notTransferFields.add('Vendor_Lead_Order__c');
                notTransferFields.add('Vendor_Lead_Status__c');
                notTransferFields.add('Vendor_Source__c');
                notTransferFields.add('Referring_Agent__c');
            }
             for (String key : clientToleadMap.keySet()) {
    if (!notTransferFields.contains(clientToleadMap.get(key))) {
        if (key == 'Firm2__c') {
            if (clientToleadMap.get(key) == 'Firm__c') {
                newLead.Firm__c = null;
            }
        } else if (key == 'First_Name__c') {
            newLead.FirstName = (String) clientRecord.get(clientToleadMap.get(key));
            newLead.First_Name__c = (String) clientRecord.get(clientToleadMap.get(key));
        } else if (key == 'Middle_Name__c') {
            newLead.MiddleName = (String) clientRecord.get(clientToleadMap.get(key));
             newLead.Middle_Name__c = (String) clientRecord.get(clientToleadMap.get(key));
        } else if (key == 'Last_Name__c') {
            newLead.LastName = (String) clientRecord.get(clientToleadMap.get(key));
             newLead.Last_Name__c = (String) clientRecord.get(clientToleadMap.get(key));   
        }
        else if (key == 'Vendor_Payout_Date__c') {
            continue;   
        }
         else {
            newLead.put(clientToleadMap.get(key), clientRecord.get(key));
        }
    }
}

            newLead.Campaign_Type__c = campaignType;
            newLead.Status = 'New'; // Set the LeadStatus field to "New"
            newLead.Company = 'PLM';
            newLead.Cloned_Transfer_Time_Stamp__c = clientRecord.Transfer_TimeStamp__c;
            insert newLead;
            
            String fullRecordURL = URL.getSalesforceBaseUrl().toExternalForm();
            fullRecordURL = fullRecordURL + '/' + newLead.Id;
            
            if(newLead.First_Name__c == '') 
            {
                nameAndUrl.leadName = newLead.Last_Name__c;
            }else {
                
                nameAndUrl.leadName = newLead.First_Name__c + ' ' + newLead.Last_Name__c;
            }
            nameAndUrl.leadUrl = fullRecordURL;
            return nameAndUrl; 

        }
        catch(Exception e)
        {
            Database.rollback(sp);
            LeadDetails nameAndUrl = new LeadDetails();
            List<String> errorEmails=new List<String>();

            nameAndUrl.errorMessage = e.getMessage();
            return nameAndUrl;
        }
        
    }
    
    public class LeadDetails
    {
        @AuraEnabled
        public String leadUrl{get;set;}
        @AuraEnabled
        public String leadName{get;set;}
        @AuraEnabled
        public String errorMessage{get;set;}
    } 
}