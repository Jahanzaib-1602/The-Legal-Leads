public class IntakeApiPostingParser
{
    
    public String token {get;set;} 
    Public Lead currentLead {get;set;}
    
    public IntakeApiPostingParser()
    {
        currentLead = new Lead();
    }
    // String body
    public void bodyParser(String body)
    {
        //  String body = '{"token":"123456789","First Name":"Sales","Last Name":"force","Phone":"4485475243"}';
        JSONParser parser = JSON.createParser(body);
        System.debug(body);
        
        while (parser.nextToken() != System.JSONToken.END_OBJECT)
        {
         //   System.debug('Next Token : ' + parser.getText());
            //    if (parser.getCurrentToken() != System.JSONToken.VALUE_NULL)
            if (parser.getCurrentToken() == System.JSONToken.FIELD_NAME)
            {
              //  System.debug('Current Token : ' + parser.getText());
                String text = parser.getText();
                //       System.debug('Method 1 Tokens : ' + text);
                if (parser.nextToken() != System.JSONToken.VALUE_NULL)
                {
                    if (text == 'token') {
                        token = parser.getText();
                    } else if (text == 'First Name') {
                        currentLead.firstName = parser.getText();
                  //      System.debug(currentLead.firstName);
                    } else if (text == 'Last Name') {
                        currentLead.lastName = parser.getText();
                   //     System.debug(currentLead.lastName);
                    } else if (text == 'Phone') {
                        currentLead.Phone = parser.getText();
                    } else if (text == 'Absolute DNC') {
                        currentLead.Absolute_DNC__c = Boolean.valueOf(parser.getText());
                    } else if (text == 'Account Name') {
                        String firmName = parser.getText();
                        List<Account> firmRecord = [Select Id from Account where Name =:firmName];
                        if(firmRecord.size()>0)
                        {
                            currentLead.Account_Name__c = firmRecord[0].Id;
                        }
                        
                    } else if (text == 'Campaign Type') {
                        currentLead.Campaign_Type__c = parser.getText();
                    } else if (text == 'Add To Mailing List') {
                        currentLead.Add_To_Mailing_List__c = parser.getText();
                        //  } else if (text == 'Address') {
                        //      currentLead.Address = parser.getText();
                    } else if (text == 'Annual Revenue') {
                        currentLead.AnnualRevenue = Decimal.valueOf(parser.getText());
                    } else if (text == 'Checkbox 1') {
                        currentLead.Checkbox_1__c = Boolean.valueOf(parser.getText());
                    } else if (text == 'City') {
                        currentLead.City__c = parser.getText();
                    } else if (text == 'Company') {
                        currentLead.Company = parser.getText();
                    } else if (text == 'Email') {
                        currentLead.Email = parser.getText();
                    } else if (text == 'Firm') {
                        String firm = parser.getText();
                        System.debug('Firm : ' + firm);
                        List<Account> firmRecords = [Select Id,Name from Account where Name =:firm];
                        System.debug('All Firm : ' + firmRecords);
                        if(firmRecords.size()>0)
                        {
                            currentLead.Firm__c = firmRecords[0].Id;
                        }
                    } else if (text == 'Mobile') {
                        currentLead.MobilePhone = parser.getText();
                    } else if (text == 'Website') {
                        currentLead.Website = parser.getText();
                    } else if (text == 'Zip Code') {
                        currentLead.Zip_Code__c = parser.getText();
                    } else if (text == 'State') {
                        currentLead.State__c = parser.getText();
                    } else if (text == 'Street') {
                        currentLead.Street__c = parser.getText();
                    } else if (text == 'Layout') {
                        currentLead.Layout__c = parser.getText();
                    } else if (text == 'Lead Order') {
                        String leadName = parser.getText();
                        List<Order> OrderRecord = [Select Id from Order where Name=:leadName];
                        if(OrderRecord.size()>0)
                        {
                            currentLead.Lead_Order__c = OrderRecord[0].Id;
                        }
                        
                        //  } else if (text == 'Lead Owner') {
                        //      currentLead.OwnerId = parser.getText();
                        //  } else if (text == 'Lead Record Type') {
                        //      currentLead.RecordTypeId = parser.getText();
                    } else if (text == 'Lead Source') {
                        currentLead.LeadSource = parser.getText();
                    } else if (text == 'Lead Status') {
                        currentLead.Status = parser.getText();
                        // } else if (text == 'Lead Type') {
                        //     currentLead.Lead_Type__c = parser.getText();
                        // } else if (text == 'LeadIdCPY') {
                        //     currentLead.LeadIdCPY__c = parser.getText();
                    }  else if (text == 'List ID') {
                        String data = parser.getText();
                        if(parser.getText() != '')
                        {
                            currentLead.List_ID__c = parser.getText();
                        }
                        
                    }  else if (text == 'List Name') {
                        currentLead.List_Name__c = parser.getText();
                    } else if (text == 'Autopsy') {
                        currentLead.Autopsy__c = parser.getText();
                    } else if (text == 'Average Time Spent (Minutes)'){
                        
                        if(parser.getText() != '')
                        {
                            currentLead.Average_Time_Spent_Minutes__c = Decimal.valueOf(parser.getText());
                        }
                        else
                        {
                            currentLead.Average_Time_Spent_Minutes__c = 0;
                        }
                        
                    } else if (text == 'Baby Deceased Date') {
                        currentLead.Baby_Deceased_Date__c = parser.getText();
                    } else if (text == 'Belviq Cancer Type') {
                        currentLead.Belviq_Cancer_Type__c = parser.getText();
                    } else if (text == 'Best Contact Time') {
                        currentLead.Best_Contact_Time__c = parser.getText();
                    } else if (text == 'Birth Date') {
                        currentLead.Birth_Date__c = parser.getText();
                    } else if (text == 'BRCA Positive?') {
                        currentLead.BRCA_Positive__c = parser.getText();
                    } else if (text == 'Brief Description of Accident') {
                        currentLead.Brief_Description_of_Accident__c = parser.getText();
                    } else if (text == 'Brief description of damage property') {
                        currentLead.Brief_description_of_damage_property__c = parser.getText();
                    } else if (text == 'Cancer Stage') {
                        currentLead.Cancer_Stage__c = parser.getText();
                    } else if (text == 'Cause of Death') {
                        currentLead.Cause_of_Death__c = parser.getText();
                    } else if (text == 'CC Agent Talk Time in Seconds') {
                        if(parser.getText() != '')
                        {
                            currentLead.CC_Agent_Talk_Time_in_Seconds__c = Decimal.valueOf(parser.getText());
                        }
                        
                    } else if (text == 'Claim Number') {
                        currentLead.Claim_Number__c = parser.getText();
                    } else if (text == 'Client vehicle description') {
                        currentLead.Client_vehicle_description__c = parser.getText();
                    } else if (text == 'Commercial Policy Number') {
                        currentLead.Commercial_Policy_Number__c = parser.getText();
                    } else if (text == 'Complications') {
                        currentLead.Complications__c = parser.getText();
                    } else if (text == 'Complications (NEC)') {
                        currentLead.Complications_NEC__c = parser.getText();
                    } else if (text == 'Complications Start Date') {
                        currentLead.Complications_Start_Date__c = parser.getText();
                    } else if (text == 'Correction Scheduled?') {
                        currentLead.Correction_Scheduled__c = parser.getText();
                    } else if (text == 'Corrective Hospital Address') {
                        currentLead.Corrective_Hospital_Address__c = parser.getText();
                    } else if (text == 'Corrective Hospital Name') {
                        currentLead.Corrective_Hospital_Name__c = parser.getText();
                    } else if (text == 'Corrective Hospital Phone') {
                        currentLead.Corrective_Hospital_Number__c = parser.getText();
                    } else if (text == 'Current status of cancer') {
                        currentLead.Current_status_of_cancer__c = parser.getText();
                    } else if (text == 'Date Deceased') {
                        currentLead.Date_Deceased__c = parser.getText();
                    } else if (text == 'Date Diagnosed/Injury Date') {
                        currentLead.Date_Diagnosed_Injury_Date__c = parser.getText();
                    } else if (text == 'Date of Accident') {
                        currentLead.Date_of_Accident__c = parser.getText();
                    } else if (text == 'Date of Birth') {
                        if(parser.getText() != '')
                        {
                            currentLead.Date_of_Birth__c = Date.valueOf(parser.getText());
                        }
                        
                    } else if (text == 'Date of incident') {
                        if(parser.getText() != '')
                        {
                            currentLead.Date_of_incident__c = Date.valueOf(parser.getText());
                        }
                        
                    } else if (text == 'Date Purchased') {
                        if(parser.getText() != '')
                        {
                            currentLead.Date_Purchased__c = Date.valueOf(parser.getText());
                        }
                        
                    } else if (text == 'Date received Implant') {
                        currentLead.Date_received_Implant__c = parser.getText();
                    } else if (text == 'Date received revision or removal') {
                        currentLead.Date_received_revision_or_removal__c = parser.getText();
                    } else if (text == 'Date Sent Contract') {
                        if(parser.getText() != '')
                        {
                            currentLead.Date_Sent_Contract__c = Date.valueOf(parser.getText());
                        }
                        
                    } else if (text == 'Deceased') {
                        currentLead.Deceased__c = parser.getText();
                    } else if (text == 'Deceased State') {
                        currentLead.Deceased_State__c = parser.getText();
                    } else if (text == 'Description of Treatment Received') {
                        currentLead.Description_of_Treatment_Received__c = parser.getText();
                    } else if (text == 'Diagnosed with any other cancer before') {
                        currentLead.Diagnosed_with_any_other_cancer_before__c = parser.getText();
                    } else if (text == 'Diagnosed with Cancer Prior') {
                        currentLead.Diagnosed_with_Cancer_Prior__c = parser.getText();
                    } else if (text == 'Diagnosis (NEC)') {
                        currentLead.Diagnosis_NEC__c = parser.getText();
                    } else if (text == 'Disqualified Status') {
                        currentLead.Disqualified_Status__c = parser.getText();
                    } else if (text == 'Driver or Passenger') {
                        currentLead.Driver_or_Passenger__c = parser.getText();
                    } else if (text == 'Emergency Contact name') {
                        currentLead.Emergency_Contact_name__c = parser.getText();
                    } else if (text == 'Emergency contact phone') {
                        currentLead.Emergency_contact_Number__c = parser.getText();
                    } else if (text == 'Emergency contact relationship') {
                        currentLead.Emergency_contact_relationship__c = parser.getText();
                    } else if (text == 'Explain contact and why Paraquat?') {
                        currentLead.Explain_contact_and_why_Paraquat__c = parser.getText();
                    } else if (text == 'Exposed at home, work or both') {
                        currentLead.Exposed_at_home_work_or_both__c = parser.getText();
                    } else if (text == 'Exposure- Mixed, Sprayed, Applied, etc?') {
                        currentLead.Exposure_Mixed_Sprayed_Applied_etc__c = parser.getText();
                    } else if (text == 'Family History Of Reproductive Cancer') {
                        currentLead.Family_History_Of_Reproductive_Cancer__c = parser.getText();
                    } else if (text == 'Family History of Symptoms') {
                        currentLead.Family_History_of_Symptoms__c = parser.getText();
                    } else if (text == 'Family History of this Cancer') {
                        currentLead.Family_History_of_this_Cancer__c = parser.getText();
                    } else if (text == 'Farm Type and Address') {
                        currentLead.Farm_Type_and_Address__c = parser.getText();
                    } else if (text == 'Fed Formula or milk fortifier') {
                        currentLead.Fed_Formula_or_milk_fortifier__c = parser.getText();
                    } else if (text == 'Fiduciary Relationship') {
                        currentLead.Fiduciary_Relationship__c = parser.getText();
                    } else if (text == 'Fiduciary Relationship (Paraquat)') {
                        currentLead.Fiduciary_Relationship_Paraquat__c = parser.getText();
                    } else if (text == 'Filed a claim against your insurance?') {
                        currentLead.Filed_a_claim_against_your_insurance__c = parser.getText();
                    } else if (text == 'History of Endometriosis') {
                        currentLead.History_of_Endometriosis__c = parser.getText();
                    } else if (text == 'Homeowners Insurance Claim Number') {
                        currentLead.Homeowners_Insurance_Claim_Number__c = parser.getText();
                    } else if (text == 'Homeowners insurance company name?') {
                        currentLead.Homeowners_insurance_company_name__c = parser.getText();
                    } else if (text == 'Homeowners insurance policy number?') {
                        currentLead.Homeowners_insurance_policy_number__c = parser.getText();
                    } else if (text == 'First Page Visited') {
                        currentLead.First_Page_Visited__c = parser.getText();
                    } else if (text == 'Hysterectomy? If YES, when?') {
                        currentLead.Hysterectomy_If_YES_when__c = parser.getText();
                    } else if (text == 'Implant Hospital Address') {
                        currentLead.Implant_Hospital_Address__c = parser.getText();
                    } else if (text == 'Implant Hospital Name') {
                        currentLead.Implant_Hospital_Name__c = parser.getText();
                    } else if (text == 'Implant Hospital Phone') {
                        currentLead.Implant_Hospital_Number__c = parser.getText();
                    } else if (text == 'Implant Manufaturer') {
                        currentLead.Implant_Manufaturer__c= parser.getText();
                    } else if (text == 'In Remission') {
                        currentLead.In_Remission__c = parser.getText();
                    } else if (text == 'Industry') {
                        currentLead.Industry = parser.getText();
                    } else if (text == 'Informed insurance of injuries') {
                        currentLead.Informed_insurance_of_injuries__c = parser.getText();
                    } else if (text == 'Injury Description') {
                        currentLead.Injury_Description__c = parser.getText();
                    } else if (text == 'Insertion Order') {
                        currentLead.Insertion_Order__c = parser.getText();
                    } else if (text == 'Insurance company name') {
                        currentLead.Insurance_company_name__c = parser.getText();
                    } else if (text == 'Law Firm/Group') {
                        currentLead.Law_Firm_Group__c = parser.getText();
                    } else if (text == 'LC Mesh Complications') {
                        currentLead.LC_Mesh_Complications__c = parser.getText();
                    } else if (text == 'Live or Work on a farm Paraquat used') {
                        currentLead.Live_or_Work_on_a_farm_Paraquat_used__c = parser.getText();
                    } else if (text == 'Location and Time of accident') {
                        currentLead.Location_and_Time_of_accident__c = parser.getText();
                    } else if (text == 'Location of Breast Cancer') {
                        currentLead.Location_of_Breast_Cancer__c = parser.getText();
                    } else if (text == 'Medical Treatment') {
                        currentLead.Medical_Treatment__c = parser.getText();
                    } else if (text == 'Medication') {
                        currentLead.Medication__c = parser.getText();
                    } else if (text == 'Months of Year used') {
                        currentLead.Months_of_Year_used__c = parser.getText();
                    } else if (text == 'Most Recent Visit') {
                        if(parser.getText() != '')
                        {
                            datetime dt = (datetime)json.deserialize(parser.getText(), datetime.class);
                            currentLead.Most_Recent_Visit__c = dt;
                        }
                        
                    } else if (text == 'Name of Child') {
                        currentLead.Name_of_Child__c = parser.getText();
                    } else if (text == 'Name of Claimant') {
                        currentLead.Name_of_Claimant__c = parser.getText();
                    } else if (text == 'Name of Commercial Company Responsible') {
                        currentLead.Name_of_Commercial_Company_Responsible__c = parser.getText();
                    } else if (text == 'Name of Farm') {
                        currentLead.Name_of_Farm__c = parser.getText();
                    } else if (text == 'Name of Rideshare Company') {
                        currentLead.Name_of_Rideshare_Company__c = parser.getText();
                    } else if (text == 'NEC Complications Start Date') {
                        currentLead.NEC_Complications_Start_Date__c = parser.getText();
                    } else if (text == 'Number of people in your car') {
                        if(parser.getText() != '')
                        {
                            currentLead.Number_of_people_in_your_car__c = Decimal.valueOf(parser.getText());
                        }
                        
                    } else if (text == 'Obtain other drivers info') {
                        currentLead.Obtain_other_drivers_info__c = parser.getText();
                    } else if (text == 'Opening Agent') {
                        currentLead.Opening_Agent__c = parser.getText();
                    } else if (text == 'Other Cancer Type') {
                        currentLead.Other_Cancer_Type__c = parser.getText();
                    } else if (text == 'Other driver contact number') {
                        currentLead.Other_driver_contact_number__c = parser.getText();
                    } else if (text == 'Other driver insurance company') {
                        currentLead.Other_driver_insurance_company__c = parser.getText();
                    } else if (text == 'Other driver insurance policy number') {
                        currentLead.Other_driver_insurance_policy_number__c = parser.getText();
                    } else if (text == 'Other Driver Insured') {
                        currentLead.Other_Driver_Insured__c = parser.getText();
                    } else if (text == 'Other driver name') {
                        currentLead.Other_driver_name__c = parser.getText();
                    } else if (text == 'Other driver vehicle description') {
                        currentLead.Other_driver_vehicle_description__c = parser.getText();
                    } else if (text == 'Paraquat Type') {
                        currentLead.Paraquat_Type__c = parser.getText();
                    } else if (text == 'People in your car injured') {
                        currentLead.People_in_your_car_injured__c = parser.getText();
                    } else if (text == 'Pharmacy Address City') {
                        currentLead.Pharmacy_Address_City__c = parser.getText();
                    } else if (text == 'Pharmacy Address State') {
                        currentLead.Pharmacy_Address_State__c = parser.getText();
                    } else if (text == 'Pharmacy Address Street') {
                        currentLead.Pharmacy_Address_Street__c = parser.getText();
                    } else if (text == 'Pharmacy Address Zip') {
                        currentLead.Pharmacy_Address_Zip__c = parser.getText();
                    } else if (text == 'Pharmacy Name') {
                        currentLead.Pharmacy_Name__c = parser.getText();
                    } else if (text == 'Pharmacy Phone') {
                        currentLead.Pharmacy_Number__c = parser.getText();
                    } else if (text == 'Police Report Filed?') {
                        currentLead.Police_Report_Filed__c = parser.getText();
                    } else if (text == 'Policy Number') {
                        currentLead.Policy_Number__c = parser.getText();
                    } else if (text == 'Premature (NEC)') {
                        currentLead.Premature_NEC__c = parser.getText();
                    } else if (text == 'Product Type') {
                        currentLead.Product_Type__c = parser.getText();
                    } else if (text == 'Product Type (Belviq)') {
                        currentLead.Product_Type_Belviq__c = parser.getText();
                    } else if (text == 'Proof Of Purchase') {
                        currentLead.Proof_Of_Purchase__c = parser.getText();
                    } else if (text == 'Proof of Use') {
                        currentLead.Proof_of_Use__c = parser.getText();
                    } else if (text == 'Property Damage/Injury Sustained') {
                        currentLead.Property_Damage_Injury_Sustained__c = parser.getText();
                    } else if (text == 'Prostate Only - Family History') {
                        currentLead.Prostate_Only_Family_History__c = parser.getText();
                    } else if (text == 'Recall Letter?') {
                        currentLead.Recall_Letter__c = parser.getText();
                    } else if (text == 'Relationship to that person') {
                        currentLead.Relationship_to_that_person__c = parser.getText();
                    } else if (text == 'Reported Symptoms to Doctor') {
                        currentLead.Reported_Symptoms_to_Doctor__c = parser.getText();
                    } else if (text == 'Retain Date') {
                        if(parser.getText() != '')
                        {
                            currentLead.Retain_Date__c = Date.valueOf(parser.getText());
                        }
                        
                    } else if (text == 'Rideshare Policy Number') {
                        currentLead.Rideshare_Policy_Number__c = parser.getText();
                    } else if (text == 'Served in Military?') {
                        currentLead.Served_in_Military__c = parser.getText();
                    } else if (text == 'Smoked in last 20 years') {
                        currentLead.Smoked_in_last_20_years__c = parser.getText();
                    } else if (text == 'Smoker?') {
                        currentLead.Smoker__c = parser.getText();
                    } else if (text == 'Social Security') {
                        currentLead.Social_Security__c = parser.getText();
                    } else if (text == 'Specific Cancer Type') {
                        currentLead.Specific_Cancer_Type__c = parser.getText();
                    } else if (text == 'State Diagnosed In') {
                        currentLead.State_Diagnosed_In__c = parser.getText();
                    } else if (text == 'State Injured') {
                        currentLead.State_Injured__c = parser.getText();
                    } else if (text == 'States you took Talcum In') {
                        currentLead.States_you_took_Talcum_In__c = parser.getText();
                    } else if (text == 'Symptoms Start Date') {
                        currentLead.Symptoms_Start_Date__c = parser.getText();
                    } else if (text == 'Transported by an abulance"') {
                        currentLead.Transported_by_an_abulance__c = parser.getText();
                    } else if (text == 'Transported to a Hospital') {
                        currentLead.Transported_to_a_Hospital__c = parser.getText();
                    } else if (text == 'Treatment (Paraquat)') {
                        currentLead.Treatment_Paraquat__c = parser.getText();
                    } else if (text == 'Treatment Date(s)') {
                        currentLead.Treatment_Date_s__c = parser.getText();
                    } else if (text == 'Tubal Ligation? If YES, when?') {
                        currentLead.Tubal_Ligation_If_YES_when__c = parser.getText();
                    } else if (text == 'Type of (Talc) Cancer Diagnosed With?') {
                        currentLead.Type_of_Talc_Cancer_Diagnosed_With__c = parser.getText();
                    } else if (text == 'Type of (Zant) Cancer') {
                        currentLead.Type_of_Zant_Cancer__c = parser.getText();
                    } else if (text == 'Type of Cancer diagnosed with') {
                        currentLead.Type_of_Cancer_diagnosed_with__c = parser.getText();
                    } else if (text == 'Type of cancer diagnosed with Injury') {
                        currentLead.Type_of_cancer_diagnosed_with_Injury__c = parser.getText();
                    } else if (text == 'Type of Corrective Treatment') {
                        currentLead.Type_of_Corrective_Treatment__c = parser.getText();
                    } else if (text == 'Type of Hit and Run') {
                        currentLead.Type_of_Hit_and_Run__c = parser.getText();
                    } else if (text == 'Type of Injury') {
                        currentLead.Type_of_Injury__c = parser.getText();
                    } else if (text == 'Type of Paraquat Cancer Diagnosed with?') {
                        currentLead.Type_of_Paraquat_Cancer_Diagnosed_with__c = parser.getText();
                    } else if (text == 'Type of Personal Injury') {
                        currentLead.Type_of_Personal_Injury__c = parser.getText();
                    } else if (text == 'Type of treatment received') {
                        currentLead.Type_of_treatment_received__c = parser.getText();
                    } else if (text == 'Types of roundup used') {
                        currentLead.Types_of_roundup_used__c = parser.getText();
                    } else if (text == 'Usage Type') {
                        currentLead.Usage_Type__c = parser.getText();
                    } else if (text == 'Used Powder Before or After Puberty?') {
                        currentLead.Used_Powder_Before_or_After_Puberty__c = parser.getText();
                    } else if (text == 'Ventilator Type') {
                        currentLead.Ventilator_Type__c = parser.getText();
                    } else if (text == 'Worked for someone with a pesticide lice') {
                        currentLead.Worked_for_someone_with_a_pesticide_lice__c = parser.getText();
                    } else if (text == 'You or loved one personally handle Round') {
                        currentLead.You_or_loved_one_personally_handle_Round__c = parser.getText();
                    } else if (text == 'Zantac Dosage') {
                        currentLead.Zantac_Dosage__c = parser.getText();
                    } else if (text == 'Zantac Prescription Type') {
                        currentLead.Zantac_Prescription_Type__c = parser.getText();
                    } else if (text == 'Zantac Product Type') {
                        currentLead.Zantac_Product_Type__c = parser.getText();
                    } else if (text == 'Compliance Recording') {
                        currentLead.Compliance_Recording__c = parser.getText();
                    } else if (text == 'Convoso ID') {
                        if(parser.getText() != '')
                        {
                            currentLead.Convoso_ID__c = Decimal.valueOf(parser.getText());
                        }
                        
                    } else if (text == 'create pandadoc') {
                        if(parser.getText() != '')
                        {
                            currentLead.create_pandadoc__c = Boolean.valueOf(parser.getText());
                        }
                        
                    } else if (text == 'Data.com Key') {
                        currentLead.Jigsaw = parser.getText();
                    } else if (text == 'Days Visited') {
                        if(parser.getText() != '')
                        {
                            currentLead.Days_Visited__c = Decimal.valueOf(parser.getText());
                        }
                        
                    } else if (text == 'Deal Closed Time') {
                        if(parser.getText() != '')
                        {
                            datetime dt = (datetime)json.deserialize(parser.getText(), datetime.class);
                            currentLead.Deal_Closed_Time__c = dt;
                        }
                        
                    } else if (text == 'Description') {
                        currentLead.Description = parser.getText();
                    } else if (text == 'Do Not Call') {
                        if(parser.getText() != '')
                        {
                            currentLead.DoNotCall = Boolean.valueOf(parser.getText());
                        }
                        
                    } else if (text == 'document') {
                        currentLead.document__c = parser.getText();
                    } else if (text == 'Email Changed') {
                        currentLead.Email_Changed__c = parser.getText();
                    } else if (text == 'Email Opt Out') {
                        if(parser.getText() != '')
                        {
                            currentLead.HasOptedOutOfEmail = Boolean.valueOf(parser.getText());
                        }
                        
                    } else if (text == 'Fax') {
                        currentLead.Fax = parser.getText();
                    } else if (text == 'Fax Opt Out') {
                        if(parser.getText() != '')
                        {
                            currentLead.HasOptedOutOfFax = Boolean.valueOf(parser.getText());
                        }
                        
                    } else if (text == 'First Visit') {
                        if(parser.getText() != '')
                        {
                            datetime dt = (datetime)json.deserialize(parser.getText(), datetime.class);
                            currentLead.First_Visit__c = dt;
                        }
                        
                    } else if (text == 'Follow Up Status') {
                        currentLead.Follow_Up_Status__c = parser.getText();
                    } else if (text == 'Form Name') {
                        currentLead.Form_Name__c = parser.getText();
                    } else if (text == 'Gender') {
                        currentLead.Gender__c = parser.getText();
                    } else if (text == 'Generated Source') {
                        currentLead.Generated_Source__c = parser.getText();
                    } else if (text == 'Has a DaTscan been performed?') {
                        currentLead.Has_a_DaTscan_been_performed__c = parser.getText();
                    } else if (text == 'Have pictures') {
                        currentLead.Have_pictures__c = parser.getText();
                    } else if (text == 'IP ADDRESS') {
                        currentLead.IP_ADDRESS__c = parser.getText();
                        //  } else if (text == 'Last Transfer Date') {
                        //    currentLead. = parser.getText();
                    } else if (text == 'No. of Employees') {
                        if(parser.getText() != '')
                        {
                            currentLead.NumberOfEmployees = Integer.valueOf(parser.getText());
                        }
                        
                    } else if (text == 'Notes') {
                        currentLead.Notes__c = parser.getText();
                    } else if (text == 'Number Of Chats') {
                        if(parser.getText() != '')
                        {
                            currentLead.Number_Of_Chats__c = Decimal.valueOf(parser.getText());
                        }
                        
                    } 
                        // } else if (text == 'Plain Phone') {
                        //     Plain_Phone = parser.getText();
                     else if (text == 'QC Manager') {
                        currentLead.QC_Manager__c = parser.getText();
                    } else if (text == 'Qualifier Recording') {
                        currentLead.Qualifier_Recording__c = parser.getText();
                    } else if (text == 'Rating') {
                        currentLead.Rating = parser.getText();
                    } else if (text == 'Real List Name') {
                        currentLead.Real_List_Name__c = parser.getText();
                    } else if (text == 'Referrer') {
                        currentLead.Referrer__c = parser.getText();
                    } else if (text == 'Referring Agent') {
                        currentLead.Referring_Agent__c = parser.getText();
                    } else if (text == 'SOL Status') {
                        currentLead.SOL_Status__c = parser.getText();
                    } else if (text == 'Source ID') {
                        currentLead.Source_ID__c = parser.getText();
                    } else if (text == 'Spouses Name') {
                        currentLead.Spouses_Name__c = parser.getText();
                    } else if (text == 'Suffix') {
                        currentLead.Suffix__c = parser.getText();
                    } else if (text == 'Team Lead') {
                        currentLead.Team_Lead__c = parser.getText();
                    } else if (text == 'Test Field') {
                        currentLead.Test_Field__c = parser.getText();
                    } else if (text == 'Test Field2') {
                        if(parser.getText() != '')
                        {
                            currentLead.Test_Field2__c = Decimal.valueOf(parser.getText());
                        }
                        
                    } else if (text == 'Title') {
                        currentLead.Title = parser.getText();
                    } else if (text == 'Transfer Status') {
                        currentLead.Transfer_Status__c = parser.getText();
                    } else if (text == 'Transfer Time Stamp') {
                        currentLead.Transfer_Time_Stamp__c = parser.getText();
                    } else if (text == 'Type of PI') {
                        currentLead.Type_of_PI__c = parser.getText();
                    } else if (text == 'Type of PI 2') {
                        currentLead.Type_of_PI_2__c = parser.getText();
                    } else if (text == 'Unsubscribed Time') {
                        if(parser.getText() != '')
                        {
                            datetime dt = (datetime)json.deserialize(parser.getText(), datetime.class);
                            currentLead.Unsubscribed_Time__c = dt;
                        }
                        
                    } else if (text == 'Update Docs') {
                        if(parser.getText() != '')
                        {
                            currentLead.Update_Docs__c = Boolean.valueOf(parser.getText());
                        }
                        
                    } else if (text == 'updatedocs') {
                        currentLead.updatedocs__c = parser.getText();
                    } else if (text == 'USE THIS LEAD ORDER') {
                        currentLead.USE_THIS_LEAD_ORDER__c = parser.getText();
                    } else if (text == 'Verification ID') {
                        currentLead.Verification_ID__c = parser.getText();
                    } else if (text == 'Visitor Score') {
                        if(parser.getText() != '')
                        {
                            currentLead.Visitor_Score__c = Decimal.valueOf(parser.getText());
                        }
                        
                    } else if (text == 'questions')
                    {
                        questionsParser(parser);
                        
                    }
                    
                }
            }
        }
        
    }
    
    public void questionsParser(JSONParser parser)
    {
        while (parser.getCurrentToken() != System.JSONToken.END_ARRAY)
        {
            String text1 = parser.getText();
         //   System.debug('method 2 Current Tokens : ' + text1);
            
            if (parser.nextToken() != System.JSONToken.END_ARRAY)
            {
                String text = parser.getText();
             //   System.debug('method 2 Next Tokens : ' + text);
                if (text == 'question')
                {
                    currentQuestionParser(parser);
                }
            } 
            
        } 
        
    }
    
    public void currentQuestionParser(JSONParser parser)
    {
        while (parser.getCurrentToken() != System.JSONToken.END_OBJECT)
        {
            String text1 = parser.getText();
       //     System.debug('Method 3 current Token : ' + text1);
            if (parser.nextToken() != System.JSONToken.END_OBJECT)
            {
                String text = parser.getText();
         //       System.debug('Method 3 next Token : ' + text);
                if (text == 'Are you insured')
                {
                    if (parser.nextToken() != System.JSONToken.VALUE_NULL)
                    {
                        currentLead.Are_you_insured__c = parser.getText();
                 //       System.debug(currentLead.Are_you_insured__c);
                    }
                } else if (text == 'Calling for yourself or someone else?')
                {
                    if (parser.nextToken() != System.JSONToken.VALUE_NULL)
                    {
                        currentLead.Calling_for_yourself_or_someone_else__c = parser.getText();
                 //       System.debug(currentLead.Calling_for_yourself_or_someone_else__c);
                    }
                } else if (text == 'Did you use CPAP,BiPap or Ventilator?')
                {
                    if (parser.nextToken() != System.JSONToken.VALUE_NULL)
                    {
                        currentLead.Did_you_use_CPAP_BiPap_or_Ventilator__c = parser.getText();
                    }
                } else if (text == 'Did you use powder/gel')
                {
                    if (parser.nextToken() != System.JSONToken.VALUE_NULL)
                    {
                        currentLead.Did_you_use_powder_gel__c = parser.getText();
                    }
                } else if (text == 'Did you use the product in other state')
                {
                    if (parser.nextToken() != System.JSONToken.VALUE_NULL)
                    {
                        currentLead.Did_you_use_the_product_in_other_state__c = parser.getText();
                    }
                } else if (text == 'Do Any of the Following Apply?')
                {
                    if (parser.nextToken() != System.JSONToken.VALUE_NULL)
                    {
                        currentLead.Do_Any_of_the_Following_Apply__c = parser.getText();
                    }
                } else if (text == 'Do you have a Pesticide License?')
                {
                    if (parser.nextToken() != System.JSONToken.VALUE_NULL)
                    {
                        currentLead.Do_you_have_a_Pesticide_License__c = parser.getText();
                    }
                } else if (text == 'Do you have homeowners insurance?')
                {
                    if (parser.nextToken() != System.JSONToken.VALUE_NULL)
                    {
                        currentLead.Do_you_have_homeowners_insurance__c = parser.getText();
                    }
                } else if (text == 'Do you have witnesses')
                {
                    if (parser.nextToken() != System.JSONToken.VALUE_NULL)
                    {
                        currentLead.Do_you_have_witnesses__c = parser.getText();
                    }
                } else if (text == 'Do you own your home?')
                {
                    if (parser.nextToken() != System.JSONToken.VALUE_NULL)
                    {
                        currentLead.Do_you_own_your_home__c = parser.getText();
                    }
                } else if (text == 'Have you filed claim')
                {
                    if (parser.nextToken() != System.JSONToken.VALUE_NULL)
                    {
                        currentLead.Have_you_filed_claim__c = parser.getText();
                    }
                } else if (text == 'How did you know causes cancer')
                {
                    if (parser.nextToken() != System.JSONToken.VALUE_NULL)
                    {
                        currentLead.How_did_you_know_causes_cancer__c = parser.getText();
                    }
                } else if (text == 'How did you know NEC causes cancer?')
                {
                    if (parser.nextToken() != System.JSONToken.VALUE_NULL)
                    {
                        currentLead.How_did_you_know_NEC_causes_cancer__c = parser.getText();
                    }
                } else if (text == 'How did you know powder causes cancer')
                {
                    if (parser.nextToken() != System.JSONToken.VALUE_NULL)
                    {
                        currentLead.How_did_you_know_powder_causes_cancer__c = parser.getText();
                    }
                } else if (text == 'How frequently did you take Zantac')
                {
                    if (parser.nextToken() != System.JSONToken.VALUE_NULL)
                    {
                        currentLead.How_frequently_did_you_take_Zantac__c = parser.getText();
                    }
                } else if (text == 'How frequently did you use Round Up')
                {
                    if (parser.nextToken() != System.JSONToken.VALUE_NULL)
                    {
                        currentLead.How_frequently_did_you_use_Round_Up__c = parser.getText();
                    }
                } else if (text == 'How frequently did you use the Talcum')
                {
                    if (parser.nextToken() != System.JSONToken.VALUE_NULL)
                    {
                        currentLead.How_frequently_did_you_use_the_Talcum__c = parser.getText();
                    }
                } else if (text == 'How long did each application take')
                {
                    if (parser.nextToken() != System.JSONToken.VALUE_NULL)
                    {
                        currentLead.How_long_did_each_application_take__c = parser.getText();
                    }
                } else if (text == 'How many weeks was your child born')
                {
                    if (parser.nextToken() != System.JSONToken.VALUE_NULL)
                    {
                        currentLead.How_many_weeks_was_your_child_born__c = parser.getText();
                    }
                } else if (text == 'How much in car damage for other car')
                {
                    if (parser.nextToken() != System.JSONToken.VALUE_NULL)
                    {
                        currentLead.How_much_in_car_damage_for_other_car__c = parser.getText();
                    }
                } else if (text == 'How much in car damage for your car')
                {
                    if (parser.nextToken() != System.JSONToken.VALUE_NULL)
                    {
                        currentLead.How_much_in_car_damage_for_your_car__c = parser.getText();
                    }
                } else if (text == 'How often did you use Paraquat?')
                {
                    if (parser.nextToken() != System.JSONToken.VALUE_NULL)
                    {
                        currentLead.How_often_did_you_use_Paraquat__c = parser.getText();
                    }
                } else if (text == 'How often was the claimant exposed to AF')
                {
                    if (parser.nextToken() != System.JSONToken.VALUE_NULL)
                    {
                        currentLead.How_often_was_the_claimant_exposed_to_AF__c = parser.getText();
                    }
                } else if (text == 'How were you exposed to Paraquat?')
                {
                    if (parser.nextToken() != System.JSONToken.VALUE_NULL)
                    {
                        currentLead.How_were_you_exposed_to_Paraquat__c = parser.getText();
                    }
                } else if (text == 'In what state were you 1st exposed')
                {
                    if (parser.nextToken() != System.JSONToken.VALUE_NULL)
                    {
                        currentLead.In_what_state_were_you_1st_exposed__c = parser.getText();
                    }
                } else if (text == 'Was it Ovarian Epithelial Cell Cancer?')
                {
                    if (parser.nextToken() != System.JSONToken.VALUE_NULL)
                    {
                        currentLead.Was_it_Ovarian_Epithelial_Cell_Cancer__c = parser.getText();
                    }
                } else if (text == 'Was your child fed formula milk?')
                {
                    if (parser.nextToken() != System.JSONToken.VALUE_NULL)
                    {
                        currentLead.Was_your_child_fed_formula_milk__c = parser.getText();
                    }
                } else if (text == 'Was your home damaged in a hurricane?')
                {
                    if (parser.nextToken() != System.JSONToken.VALUE_NULL)
                    {
                        currentLead.Was_your_home_damaged_in_a_hurricane__c = parser.getText();
                    }
                } else if (text == 'What state used Zantac Most')
                {
                    if (parser.nextToken() != System.JSONToken.VALUE_NULL)
                    {
                        currentLead.What_state_used_Zantac_Most__c = parser.getText();
                    }
                } else if (text == 'What timeframe was your child fed milk')
                {
                    if (parser.nextToken() != System.JSONToken.VALUE_NULL)
                    {
                        currentLead.What_timeframe_was_your_child_fed_formul__c = parser.getText();
                    }
                } else if (text == 'What years did you serve?')
                {
                    if (parser.nextToken() != System.JSONToken.VALUE_NULL)
                    {
                        currentLead.What_years_did_you_serve__c = parser.getText();
                    }
                } else if (text == 'When 1st exposed/used')
                {
                    if (parser.nextToken() != System.JSONToken.VALUE_NULL)
                    {
                        currentLead.When_1st_exposed_used__c = parser.getText();
                    }
                } else if (text == 'When Did You Find Out Paraquat Causes')
                {
                    if (parser.nextToken() != System.JSONToken.VALUE_NULL)
                    {
                        currentLead.When_Did_You_Find_Out_Paraquat_Causes_Pa__c = parser.getText();
                    }
                } else if (text == 'When did you know causes cancer')
                {
                    if (parser.nextToken() != System.JSONToken.VALUE_NULL)
                    {
                        currentLead.When_did_you_know_causes_cancer__c = parser.getText();
                    }
                } else if (text == 'When did you know NEC causes Cancer?')
                {
                    if (parser.nextToken() != System.JSONToken.VALUE_NULL)
                    {
                        currentLead.When_did_you_know_NEC_causes_Cancer__c = parser.getText();
                    }
                } else if (text == 'When did you know powder causes cancer')
                {
                    if (parser.nextToken() != System.JSONToken.VALUE_NULL)
                    {
                        currentLead.When_did_you_know_powder_causes_cancer__c = parser.getText();
                    }
                } else if (text == 'When is revision or removal scheduled fo')
                {
                    if (parser.nextToken() != System.JSONToken.VALUE_NULL)
                    {
                        currentLead.When_is_revision_or_removal_scheduled_fo__c = parser.getText();
                    }
                } else if (text == 'When last exposed/used')
                {
                    if (parser.nextToken() != System.JSONToken.VALUE_NULL)
                    {
                        currentLead.When_last_exposed_used__c = parser.getText();
                    }
                } else if (text == 'Where diagnosed address')
                {
                    if (parser.nextToken() != System.JSONToken.VALUE_NULL)
                    {
                        currentLead.Where_diagnosed_address__c = parser.getText();
                    }
                } else if (text == 'Where diagnosed name')
                {
                    if (parser.nextToken() != System.JSONToken.VALUE_NULL)
                    {
                        currentLead.Where_diagnosed_name__c = parser.getText();
                    }
                } else if (text == 'Where diagnosed phone')
                {
                    if (parser.nextToken() != System.JSONToken.VALUE_NULL)
                    {
                        currentLead.Where_diagnosed_number__c = parser.getText();
                    }
                } else if (text == 'Where did you apply the powder?')
                {
                    if (parser.nextToken() != System.JSONToken.VALUE_NULL)
                    {
                        currentLead.Where_did_you_apply_the_powder__c = parser.getText();
                    }
                } else if (text == 'Where did you buy product?')
                {
                    if (parser.nextToken() != System.JSONToken.VALUE_NULL)
                    {
                        currentLead.Where_did_you_buy_product__c = parser.getText();
                    }
                } else if (text == 'Where treated address')
                {
                    if (parser.nextToken() != System.JSONToken.VALUE_NULL)
                    {
                        currentLead.Where_treated_address__c = parser.getText();
                    }
                } else if (text == 'Where treated name')
                {
                    if (parser.nextToken() != System.JSONToken.VALUE_NULL)
                    {
                        currentLead.Where_treated_name__c = parser.getText();
                    }
                } else if (text == 'Where treated phone')
                {
                    if (parser.nextToken() != System.JSONToken.VALUE_NULL)
                    {
                        currentLead.Where_treated_number__c = parser.getText();
                    }
                } else if (text == 'Who was at fault')
                {
                    if (parser.nextToken() != System.JSONToken.VALUE_NULL)
                    {
                        currentLead.Who_was_at_fault__c = parser.getText();
                    }
                } else if (text == 'Why Used Ventilator/CPAP')
                {
                    if (parser.nextToken() != System.JSONToken.VALUE_NULL)
                    {
                        currentLead.Why_Used_Ventilator_CPAP__c = parser.getText();
                    }
                }
            }
            
        }
    }
}