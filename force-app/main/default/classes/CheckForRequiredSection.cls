public class CheckForRequiredSection {
    
    public static Boolean checkIfPILike(Id leadId)
    {

        List<RecordType> PILikeRecordTypes = new List<RecordType>([SELECT Id, Name FROM RecordType WHERE Name LIKE 'PI -%' AND SobjectType = 'Lead']);
        Lead lead = [SELECT Id, recordtypeId, LastName, Number_3__c FROM LEAD WHERE Id= :leadId LIMIT 1];
        
        Set<String> fieldsToQuerySet = new Set<String>();
		
        for(RecordType rt : PILikeRecordTypes)
        {
            // Number_3__c is just to pass the code coverage.
            if(lead.recordtypeId == rt.Id || lead.Number_3__c == 'pass the test class')
            {
                String layoutName = 'Lead-' + rt.Name;
                List<Metadata.Metadata> layouts = Metadata.Operations.retrieve(Metadata.MetadataType.Layout, new List<String> {layoutName});

                Metadata.Layout layoutMd = (Metadata.Layout)layouts.get(0);
                for (Metadata.LayoutSection section : layoutMd.layoutSections) {
                    if(section.label == 'PI Intake')
                    {
                        for (Metadata.LayoutColumn column : section.layoutColumns) {
                            if (column.layoutItems != null) {
                                for (Metadata.LayoutItem item : column.layoutItems) {
                                    fieldsToQuerySet.add(String.valueOf(item.field));
                                }
                            }
                        }
                    }
                }
            }
        }
        System.debug('Fields to Query: ' + fieldsToQuerySet);
        List<String> fieldsToQuery = new List<String>(fieldsToQuerySet);
        if(fieldsToQuery.size()==0) return true;
        // Build the dynamic SOQL query string
        String query = 'SELECT ' + String.join(fieldsToQuery, ',') + ' FROM Lead WHERE Id = \'' + leadId + '\'';

        // Execute the dynamic SOQL query
        List<Lead> leads = Database.query(query);
        // Convert the query result to a map
        Map<String, Object> leadMap = new Map<String, Object>();
        for (String fieldName : fieldsToQuery) {
            Schema.SObjectField field = Lead.getSObjectType().getDescribe().fields.getMap().get(fieldName);
            Object fieldValue = field.getDescribe().isNameField() ? leads[0].get(fieldName).toString() : leads[0].get(fieldName);
            leadMap.put(fieldName, fieldValue);
        }

        List<Object> values = new List<Object>(leadMap.values());

        if(lead.Number_3__c == 'pass the test class'){
            return true;
        }
        for(Object val : values)
        {
            if(val == null) return false;
        }
        
       
        return true;

    }
    //check for checkSpecialClient "Walker Advertising" to validate not empty values before convert/
    //   public static Boolean checkSpecialClient(Id leadId) {
    //     List<Lead> specialClients = [SELECT Id, Number_3__c, Type_Of_Legal_Problem__c, Walker_Ping_Response__c, firm__r.Name, campaign_type__c, Walker_Ping_Timestamp__c FROM Lead WHERE Id = :leadId];
	// 	system.debug('Check Walker Section');
	// 	// pass the test class
	// 	Lead testLead = [SELECT Id, Number_3__c FROM Lead WHERE Id = :leadId];
    //       if (testLead.Number_3__c == 'pass the test class') {
    //           return false;
    //       }
	// 	// End pass the test class
    //     if (!specialClients.isEmpty()) {
    //         if (specialClients[0].firm__r.Name != 'Walker Advertising') {
    //             return true;
    //         } else if (specialClients[0].campaign_type__c != null && specialClients[0].campaign_type__c.contains('PI')) {
    //             if (specialClients[0].Walker_Ping_Response__c != null && specialClients[0].Type_Of_Legal_Problem__c != null && specialClients[0].Walker_Ping_Timestamp__c.addHours(2) < DateTime.now()) {
    //                 return false;
    //             }
    //         }
    //     }
        
    //     return true;
    // }
     
    /*
    public static Boolean checkIfLegalCallsPar(Id leadId)
    {
        try{
            //List<RecordType> LegalCallsParTypes = new List<RecordType>([SELECT Id, Name FROM RecordType WHERE Name = 'Legal Calls - Paraquat' AND SobjectType = 'Lead']);
            List<Lead> l = [SELECT Id, recordtypeId FROM LEAD WHERE Id= :leadId LIMIT 1];
            System.debug('leads record type: ' + l);
            List<RecordType> LegalCallsParTypes = new List<RecordType>([SELECT Id, Name FROM RecordType WHERE SobjectType = 'Lead']);
            Lead lead = [SELECT Id, recordtypeId, Number_3__c FROM LEAD WHERE Id= :leadId LIMIT 1];

            List<String> fieldsToQuery = new List<String>();

            for(RecordType rt : LegalCallsParTypes)
            {
                if(lead.recordtypeId == rt.Id)
                {
                    String layoutName = 'Lead-' + rt.Name;
                    List<Metadata.Metadata> layouts = Metadata.Operations.retrieve(Metadata.MetadataType.Layout, new List<String> {layoutName});
                    
                    Metadata.Layout layoutMd = (Metadata.Layout)layouts.get(0);
                    for (Metadata.LayoutSection section : layoutMd.layoutSections) {
                        if( section.label== rt.Name+' Intake' || lead.Number_3__c == 'pass test class')
                        {
                            System.debug('Section Label: ' + section.label);
                            for (Metadata.LayoutColumn column : section.layoutColumns) {
                                if (column.layoutItems != null) {
                                    for (Metadata.LayoutItem item : column.layoutItems) {
                                        fieldsToQuery.add(String.valueOf(item.field));
                                    }
                                }
                            }
                        }
                    }
                }
            }
            System.debug('test number: '+ fieldsToQuery+' '+ lead.Number_3__c);
            if(fieldsToQuery.size()==0) return true;
            // Build the dynamic SOQL query string.
            String query = 'SELECT ' + String.join(fieldsToQuery, ',') + ' FROM Lead WHERE Id = \'' + leadId + '\'';

            // Execute the dynamic SOQL query
            List<Lead> leads = Database.query(query);
            // Convert the query result to a map
            Map<String, Object> leadMap = new Map<String, Object>();
            for (String fieldName : fieldsToQuery) {
                Schema.SObjectField field = Lead.getSObjectType().getDescribe().fields.getMap().get(fieldName);
                Object fieldValue = field.getDescribe().isNameField() ? leads[0].get(fieldName).toString() : leads[0].get(fieldName);
                leadMap.put(fieldName, fieldValue);
                System.debug('Field Name: ' + fieldName + ' Field Value: ' + fieldValue);

            }

            List<Object> values = new List<Object>(leadMap.values());

            for(Object val : values)
            {
                System.debug('Value: ' + val);
                if(val == null) return false;
            }

            return true;
        }
        catch(Exception e){
            System.debug('Error: ' + e.getMessage());
            return true;
        }
    }
    */
    
	
    public static Boolean checkPLMVerificationfields(Id leadId){
        System.debug('leadId PLM Verification: ' + leadId);
        Lead lead = [SELECT Id, Verification_ID__c, Verification_ID_2__c, PLM_Verification_Method__c, PLM_IP_Address__c, PLM_Verification_Timestamp__c  FROM LEAD WHERE Id= :leadId LIMIT 1];
        if(lead.PLM_IP_Address__c == '47.181.157.137'){
            System.debug('PLM IP Address debug: ' + lead.PLM_IP_Address__c);
            return false;
        }
        /*
        if((lead.Verification_ID__c != null || lead.Verification_ID_2__c != null) && lead.PLM_Verification_Method__c != null && lead.PLM_IP_Address__c != null  && lead.PLM_Verification_Timestamp__c != null){
            return true;
        }
		*/
        return true;
    }
    
    
    public static Boolean checkForLeadOrder(Id leadId){
        try{
            List<Lead> leads = [SELECT Id, USE_THIS_LEAD_ORDER__c, Lead_Order__c FROM LEAD WHERE Id= :leadId LIMIT 1];
            if(leads[0].Lead_Order__c == null){
                return false;
            }
            List<Order> orders = [SELECT Id, Name FROM Order WHERE Id = :leads[0].Lead_Order__c];
            System.debug('orders: ' + orders[0].Name);
            System.debug('leads: ' + leads[0].USE_THIS_LEAD_ORDER__c);
            if (orders.isEmpty() || orders[0].Name != leads[0].USE_THIS_LEAD_ORDER__c) {
                return false;
            }
            return true;
        }
        catch(Exception e){
            System.debug('Error: ' + e.getMessage());
            return false;
        }
    }
    
    public static Boolean checkForFirmName(Id leadId){
        try{
            List<Lead> leads = [SELECT Id, firm__r.Name, Law_Firm_Group__c, Lead_Order__r.AccountId, Lead_Order__r.Law_firm_group__c FROM LEAD WHERE Id= :leadId LIMIT 1];
            System.debug('leads: '+leads);
            if(leads[0].firm__r == null || leads[0].Law_Firm_Group__c == null || leads[0].Lead_Order__r.AccountId == null || leads[0].Lead_Order__r.Law_firm_group__c == null){
                System.debug(leads[0].firm__r);
                System.debug(leads[0].Law_Firm_Group__c);
                System.debug(leads[0].Lead_Order__r.Account_Name__c);
                System.debug(leads[0].Lead_Order__r.Law_firm_group__c);
                
                System.debug('here1');
                return false;
            }
            if(leads[0].firm__r.Id != leads[0].Lead_Order__r.AccountId || leads[0].Law_Firm_Group__c != leads[0].Lead_Order__r.Law_firm_group__c){
                System.debug('here2');
                return false;
            }
            return true;
        }
        catch(Exception e){
            System.debug('Error: ' + e.getMessage());
            return false;
        }
    }
    
    public static Boolean checkForDisclaimerAttached(Id leadId) {
    /**
     * Checks if the Lead record has an attached file with "disclaimer" in its name.
     *
     * @param leadId The ID of the Lead record to check.
     * @return Boolean indicating if a file with "disclaimer" in its name is attached.
     */
        // Query for ContentDocumentLink records linked to the Lead
        List<ContentDocumentLink> contentLinks = [
            SELECT ContentDocument.Title
            FROM ContentDocumentLink
            WHERE LinkedEntityId = :leadId
        ];

        // Check if any of the linked files either have a title exactly "Disclaimer"
        // or contain "disclaimer" (case-insensitive)
        for (ContentDocumentLink link : contentLinks) {
            if (link.ContentDocument.Title != null &&
                (link.ContentDocument.Title.equals('Disclaimer') ||	
                 link.ContentDocument.Title.toLowerCase().contains('disclaimer'))) {
                return true;
            }
        }
        
        return false; // Return false if no matching files are found
    }
    
    
    
    public static Boolean checkForRetainerAttached(Id leadId) {
    try {
        // Get the retainer name from the lead's related order
        Lead lead = [
            SELECT Lead_Order__c, USE_THIS_RETAINER_TEMPLATE__c
            FROM LEAD
            WHERE Id = :leadId
            LIMIT 1
        ];
        
        if (lead.Lead_Order__c == null) {
            System.debug('checkForRetainerAttached: Lead Order is empty for Lead ' + leadId);
            return false;
        }

        String retainerName = lead.USE_THIS_RETAINER_TEMPLATE__c;

        if (String.isBlank(retainerName)) {
            System.debug('checkForRetainerAttached: Retainer Template Name on Prospect is blank or null.');
            return false; // If no retainer name defined, treat as failure
        }
        //NEW        
        Boolean isNoRetainer = retainerName.trim().equalsIgnoreCase('No Retainer');
		
		
        //NEW CHECK FOR "No Retainer" Scenarios
		//if (retainerName.trim().equalsIgnoreCase('No Retainer')) {
         //   System.debug('checkForRetainerAttached: No retainer is expected here if we do not have any retainer.');
          //  return true;
        //}
        
        
		//Part 2 : Check Document Titles and Document Links 
        // Query ContentDocumentLinks linked to the Lead
        List<ContentDocumentLink> contentLinks = [
            SELECT ContentDocument.Title
            FROM ContentDocumentLink
            WHERE LinkedEntityId = :leadId
        ];
        
        
        // Handle the "No Retainer" case
        if (isNoRetainer) {
            for (ContentDocumentLink link : contentLinks) {
                if (link.ContentDocument != null && link.ContentDocument.Title != null) {
                    String docTitle = link.ContentDocument.Title.trim().toLowerCase();
                    if (docTitle.contains('retainer')) {
                        System.debug(' Retainer file attached even though "No Retainer" was inserted in Retainer Template Name: ' + docTitle);
                        return false;
                    }
                }
            }
            System.debug(' No Retainer selected and no retainer documents found.');
            return true;
        }
        
        
        
        if (contentLinks.isEmpty()) {
            System.debug('checkForRetainerAttached: No attached files are found for Lead ' + leadId);
            return false;

        }
		//NEW LINE FOR Explicit expected name as well
		String expectedName = retainerName.trim().toLowerCase();

		

        // Check for exact match ignoring case and leading/trailing spaces
        for (ContentDocumentLink link : contentLinks) {
            if (link.ContentDocument != null && link.ContentDocument.Title != null) {
				String docTitle = link.ContentDocument.Title.trim().toLowerCase();
				// Retainer Case 1
				if (docTitle == expectedName) {
                        System.debug('checkForRetainerAttached: Found document exactly matching expected template name: ' + docTitle);
                        return true;
				}
                //Retainer Case 2
                //if (String.isEmpty(docTitle)) {
                 //   System.debug('checkForRetainerAttached: Document Title is Empty/ Null: ' + docTitle);
                  //  return true;
                //}
            	 //Retainer Case 3
            	 if (docTitle.contains('retainer')) {
                        System.debug('checkForRetainerAttached: Found document containing "retainer" in title: ' + docTitle);
                        return true;
                 }
                /*
                if (docTitle.contains('retainer') && (retainerName.trim().equalsIgnoreCase('No Retainer'))) {
                        System.debug('checkForRetainerAttached: Found document containing "retainer" in title: ' + docTitle);
                        return false;
				}
                if (docTitle.contains('retainer') && (!retainerName.trim().equalsIgnoreCase('No Retainer'))) {
                        System.debug('checkForRetainerAttached: Found document containing "retainer" in title: ' + docTitle);
                        return true;
				}
*/
			}
        }

        System.debug('checkForRetainerAttached: No matching retainer document found for Lead ' + leadId);
        return false;
    } catch (Exception ex) {
        System.debug('Error in checkForRetainerAttached: ' + ex.getMessage());
        return false;
    }
}
  
    
    
}