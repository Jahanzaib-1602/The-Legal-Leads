public with sharing class LeadDetailExtension {
    public Lead lead { get; set; }
    public String vendorName { get; set; }
    public String vendorLeadOrderName { get; set; }

    public LeadDetailExtension(ApexPages.StandardController stdController) {
        Id leadId = stdController.getId();
        
        // Query the Lead record with the necessary fields
        this.lead = [SELECT Name, 
                            Email, 
                            Phone, 
                            Lead_Create_Date_Time__c, 
                            Diagnosis__c, 
                            Date_Diagnosed_Injury_Date__c, 
                            State_of_Diagnosis__c, 
                            Vendor_Lead_Status__c, 
                            Vendor__c, 
                            Vendor_Lead_Order__c, 
                            Referring_Agent__c, 
                            Vendor_Source__c,
                     		Calling_for_yourself_or_someone_else__c,
                     		LP_Verification_ID__c,
                     		Disqualified_Status__c,
                     		Created_Date_Time__c
                     
                     FROM Lead 
                     WHERE Id =: leadId  LIMIT 1];
        
        // Query to fetch the Vendor (Firm) Name
        if (lead.Vendor__c != null) {
            Account vendorFirm = [SELECT Name FROM Account WHERE Id = :lead.Vendor__c LIMIT 1];
            vendorName = vendorFirm.Name;
        }
        
        // Query to fetch the Vendor Lead Order Name
        if (lead.Vendor_Lead_Order__c != null) {
            Order leadOrder = [SELECT Name FROM Order WHERE Id = :lead.Vendor_Lead_Order__c LIMIT 1];
            vendorLeadOrderName = leadOrder.Name;
        }
    }
}