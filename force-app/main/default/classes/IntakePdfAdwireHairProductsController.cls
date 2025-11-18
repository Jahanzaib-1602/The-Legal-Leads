public class IntakePdfAdwireHairProductsController {
	public Client__c clientRecord{get;set;}
    public String fName{get;set;}
    public String lName{get;set;}
    
    public IntakePdfAdwireHairProductsController()
    {
        try
        {
            String recordId  = ApexPages.currentPage().getParameters().get('id');
            System.debug('ID is : ' + recordId);
            
            clientRecord = [Select Id, 
                            Name, 
                            Gender__c,
                            Birth_Date__c,
                            Street__c, 
                            City__c, 
                            State__c, 
                            Zip_Code__c,
                            Phone__c, 
                            Email__c, 
                            Best_Contact_Time__c,
                            Best_Contact_Method__c,
                            Emergency_contact_name__c,
                            Emergency_contact_relationship__c,
                            Emergency_contact_phone__c,
                            
                            Calling_for_yourself_or_someone_else__c,
                            DOB_Of_Caller__c,
                            Name_of_Claimant_if_calling_for_someone__c,
                            Relationship_to_the_Deceased__c,
                            Deceased__c,
                            Date_Deceased__c,
                            Deceased_State__c,
                            Deceased_City__c,
                            
                            List_of_Hair_Products_Used__c,
                            Describe_your_maintenance_routine__c,
                            Where_was_the_product_used__c,
                            Where_did_you_buy_product__c,
                            Proof_of_Use__c,
                            When_1st_exposed_used__c,
                            When_last_exposed_used__c,
                            State_Injured__c,
                            How_often_did_you_use_this_product__c,
                            Type_of_Cancer_Diagnosed_with_Hair_Produ__c,
                            Pre_existing_condition_before_cancer_dx__c, 
                            Diagnosed_with_any_other_cancer_before__c, 
                            Other_cancer_diagnosed_with__c, 
                            Other_cancer_diagnosis_date__c, 
                            Claimant_Age_At_Diagnosis__c, 
                            Date_Diagnosed_Injury_Date__c, 
                            City_Diagnosed_in__c, 
                            State_Diagnosed__c, 
                            Where_diagnosed_name__c, 
                            Where_diagnosed_address__c, 
                            Where_diagnosed_phone__c, 
                            Name_of_Medical_Provider_Doctor__c, 
                            Received_Treatment__c, 
                            Type_of_treatment_received__c, 
                            Treatment_Date_s__c, 
                            Where_treated_name__c, 
                            Where_treated_address__c, 
                            Where_treated_phone__c, 
                            When_did_you_know_causes_cancer__c,
                            // Sep 15 updates: removed: How_did_you_know_causes_cancer__c, Qualifier_Recording__c,
                            // How_did_you_know_causes_cancer__c,
                            // Qualifier_Recording__c,
                            Notes__c
                            from Client__c where id=:recordId];
            
            
            Integer whiteSpaces = clientRecord.Name.countMatches(' ');
            if(whiteSpaces==0)
            {
                fName = null;
                lName = clientRecord.Name;
                System.debug('LastName is : ' + lName);
            }
            else if(whiteSpaces>=1)
            {
                List<String> fullName = clientRecord.Name.split(' ');
                fName = fullName.get(0);
                System.debug('First Name is : ' + fName);
                lName = fullName.get(whiteSpaces);
                System.debug('Last Name is : ' + lName);
            }else
            {
                System.debug('In else');
            }
        }
        catch(Exception e){
            System.debug('Error : ' + e.getMessage());
        }
        
    }
}