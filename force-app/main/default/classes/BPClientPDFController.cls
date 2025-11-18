public class BPClientPDFController {
    public Client__c client { get; set; }
    public String campaignType { get; set; }

    public BPClientPDFController(ApexPages.StandardController std) {
        Id clientId = std.getId();

        client = [
  SELECT Id, Name, Campaign_Type__c,
         Served_in_Military__c,
         Diagnosis__c,
         Age_at_Diagnosis__c,
         Date_Diagnosed_Injury_Date__c,
         Where_was_the_injured_party_exposed__c,
         Location_address_where_incident_occurred__c,
         Proof_of_Residency_in_Specific_ZIP_Code__c,
         How_long_was_IP_exposed__c,
         When_1st_exposed_used__c,
         When_last_exposed_used__c,
		 Product_Type__c,
         Name_of_Medical_Provider_Doctor__c,
         Where_diagnosed_name__c,
         Where_diagnosed_address__c,
         Where_diagnosed_phone__c,
         Received_Treatment__c,
         Type_of_treatment_received__c,
         Treatment_Date_s__c,
         Where_treated_name__c,
         Where_treated_address__c,
         Where_treated_phone__c
  FROM Client__c
  WHERE Id = :clientId
];


        campaignType = client.Campaign_Type__c;
    }

    public Boolean getIsPFAS() {
        return campaignType == 'PFAS';
    }
    public Boolean getIsRoundup() {
        return campaignType == 'Roundup';
    }
    public Boolean getIsDepoBirthControl() {
        return campaignType == 'Depo Birth Control';
    }
     public Boolean getIsToxicBabyFood() {
        return campaignType == 'Toxic Baby Food';
    }
    
    //Additional Campaigns
    
    public Boolean getIsHairProducts() {
        return campaignType == 'Hair Products';
    }
    public Boolean getIsHerniaMesh() {
        return campaignType == 'Hernia Mesh';
    }
    public Boolean getIsNEC() {
        return campaignType == 'NEC';
    }
    public Boolean getIsParaquat() {
        return campaignType == 'Paraquat';
    }
    public Boolean getIsSemaglutide() {
        return campaignType == 'Semaglutide';
    }
   
    public Boolean getIsCatheter() {
        return campaignType == 'Catheter';
    }  
    public Boolean getIsTalcum() {
        return campaignType == 'Talcum';
    }
    public Boolean getIsDupixent() {
        return campaignType == 'Dupixent';
    }
    public Boolean getIsAsbestos() {
        return campaignType == 'Asbestos';
    }
    
}