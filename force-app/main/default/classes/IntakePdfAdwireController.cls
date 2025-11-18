public class IntakePdfAdwireController
{
    public Client__c clientRecord{get;set;}
    public String fName{get;set;}
    public String lName{get;set;}
    
    public IntakePdfAdwireController()
    {
        String recordId  = ApexPages.currentPage().getParameters().get('id');
        System.debug('ID is : ' + recordId);
        
        clientRecord = [Select Id,Name,Social_Security__c,Gender__c,Birth_Date__c,Street__c,City__c,State__c,Zip_Code__c,Phone__c,
                        Emergency_contact_phone__c, Email__c, Best_Contact_Time__c, Retain_Date__c, Calling_for_yourself_or_someone_else__c,
                        Name_of_Claimant_if_calling_for_someone__c, Relationship_to_that_person__c,Deceased__c,
                        Date_Deceased__c, Deceased_State__c, Emergency_contact_name__c,
                        Emergency_contact_relationship__c, Exposure_Mixed_Sprayed_Applied_etc__c,
                        Paraquat_Type__c, Do_you_have_a_Pesticide_License__c, Worked_for_someone_with_a_pesticide_lice__c,
                        Live_or_Work_on_a_farm_where_Paraquat__c,Role_Employee_Farmer_Contractor_etc__c,
                        Supervisor_If_Yes_Name__c, Who_supplied_or_purchased_the_Paraquat__c,
                        Name_of_Farm__c,Farm_Type_and_Address__c,How_were_you_exposed_to_Paraquat__c,
                        What_was_the_purpose_of_Paraquat_use__c, How_often_did_you_use_Paraquat__c,
                        When_1st_exposed_used__c,When_last_exposed_used__c,Usage_Type__c, Symptoms_Start_Date__c,
                        Type_of_Injury__c,Type_of_Paraquat_Cancer_Diagnosed_with__c,Date_Diagnosed_Injury_Date__c,
                        Where_diagnosed_name__c,Where_diagnosed_address__c,Where_diagnosed_phone__c,
                        Medication__c,Treatment_Paraquat__c,Treatment_Date_s__c,Where_treated_name__c,
                        Where_treated_address__c,Where_treated_phone__c,When_Did_You_Find_Out_Paraquat_Causes__c,
                        Has_a_DaTscan_been_performed__c,Qualifier_Recording__c,Notes__c from Client__c where id=:recordId];
        
        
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
}