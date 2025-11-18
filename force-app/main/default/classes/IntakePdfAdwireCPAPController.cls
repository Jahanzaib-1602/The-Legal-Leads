public class IntakePdfAdwireCPAPController
{
    public Client__c clientRecord{get;set;}
    public String fName{get;set;}
    public String lName{get;set;}
    
    public IntakePdfAdwireCPAPController()
    {
        try
        {
            String recordId  = ApexPages.currentPage().getParameters().get('id');
            System.debug('ID is : ' + recordId);
            
            clientRecord = [Select Id,Name,
                    Phone__c,
                    Email__c,
                    Street__c,
                    City__c,
                    State__c,
                    Zip_Code__c,
                    Birth_Date__c,
                    Social_Security__c,
                    Gender__c,
                    Best_Contact_Time__c,
                    Best_Contact_Method__c,
                    Emergency_contact_name__c,
                    Emergency_contact_phone__c,
                    Emergency_contact_relationship__c,
                    Calling_for_yourself_or_someone_else__c,
                    Name_of_Claimant_if_calling_for_someone__c,
                    Relationship_to_that_person__c,
                    Deceased__c,
                    Date_Deceased__c,
                    Deceased_State__c,
                    Did_you_use_CPAP_BiPap_or_other__c,
                    Why_Used_Ventilator_CPAP__c,
                    Ventilator_Type__c,
                    Recall_Letter__c,
                    Prescription_for_Device__c,
                    Date_Diagnosed_Injury_Date__c,
                    Date_Purchased__c,
                    Purchasing_City__c,
                    Purchasing_State__c,
                    When_1st_exposed_used__c,
                    When_last_exposed_used__c,
                    Type_of_cancer_diagnosed_with_injury__c,
                    Discuss_claim_Hx_with_emergency_contact__c,
                    Where_diagnosed_name__c,
                    Where_diagnosed_address__c,
                    Where_diagnosed_phone__c,
                    Name_of_Medical_Provider_Doctor__c,
                    Treatment_Date_s__c,
                    Where_treated_name__c,
                    Where_treated_address__c,
                    Where_treated_phone__c,
                    Meds_related_to_your_dx_If_yes_name__c,
                    Pharmacy_Name__c,
                    Pharmacy_Address_Street__c,
                    Pharmacy_Address_City__c,
                    Pharmacy_Address_State__c,
                    Total_number_of_days_used__c,
                    Name_of_doctor_who_treated_IP__c,
                    When_did_you_know_causes_cancer__c,
                    Pharmacy_Address_Zip__c,
                    Proof_Of_Purchase__c,
                    Qualifier_Recording__c,
                    Retain_Date__c,
                    Notes__c  from Client__c where id=:recordId];
            
            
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