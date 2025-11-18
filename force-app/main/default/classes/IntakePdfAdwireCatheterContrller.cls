public class IntakePdfAdwireCatheterContrller {
    
    public Client__c clientRecord{get;set;}
    public String fName{get;set;}
    public String lName{get;set;}
    
    public IntakePdfAdwireCatheterContrller()
    {
        try
        {
            String recordId  = ApexPages.currentPage().getParameters().get('id');
            System.debug('ID is : ' + recordId);
            
            clientRecord = [Select Id, 
                            Name, 
                            Birth_Date__c,
                            Social_Security__c,
                            Birth_city__c,
                            Birth_state__c,
                            Phone__c, 
                            Email__c, 
                            Street__c, 
                            City__c, 
                            State__c, 
                            Zip_Code__c, 
                            Spouses_Name__c,
                            Best_Contact_Time__c,
                            Best_Contact_Method__c,
                            Emergency_contact_name__c,
                            Emergency_contact_phone__c,
                            // Sep 12: new field added:Was_there_a_removal_surgery__c
                            Was_there_a_removal_surgery__c,
                            Calling_for_yourself_or_someone_else__c,
                            Name_of_Claimant_if_calling_for_someone__c,
                            Relationship_to_that_person__c,
                            DOB_Of_Caller__c,
                            Appointed_by_court_as_IP_s_rep__c,
                            Deceased__c,
                            Date_Deceased__c,
                            Cause_of_Death__c,
                            Reason_for_implant__c, 
                            Type_of_implant__c, 
                            Date_received_Implant__c,
                            Name_of_Medical_Provider_Doctor__c,
                            Implant_Hospital_Name__c,
                            Implant_Hospital_Phone__c,
                            Implant_Hospital_Address__c,
                            Implant_injury__c,
                            Complications_due_to_implant__c, 
                            Date_Diagnosed_Injury_Date__c,
                            Where_diagnosed_name__c,
                            Where_diagnosed_address__c,
                            Where_diagnosed_phone__c,
                            // Aug 31 update: Type_of_treatment_received__c, to Description_of_Treatment_Received__c
                            Description_of_Treatment_Received__c,
                            Name_of_doctor_who_treated_IP__c,
                            Treatment_Date_s__c,
                            Where_treated_name__c,
                            Where_treated_address__c,
                            Where_treated_phone__c,
                            How_long_were_you_hospitalized_for__c,
                            When_did_you_know_causes_cancer__c,
                            Notes__c
                            // Sep 14 update: removed Qualifier recording
                            // Qualifier_Recording__c 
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