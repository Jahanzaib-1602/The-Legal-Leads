public class LegalCallsParaquatSR {
public static final String BOUNDARY = '----FormBoundary4Amf13kZd';
    public static final String EXTRABOUNDARY = '--' + BOUNDARY;

    
    @invocableMethod(label='LegalCalls_ParaquatSR')  
    public static void legalCallsParaquatSR(List<Id> clientId)
    {
        if(System.IsBatch() == false && System.isFuture() == false)
        { 
            // make your future call here 
            legalCallsParaquatSRFuture(clientId);
        }
    }
    @Future(callout=true)
    public static void legalCallsParaquatSRFuture(List<Id> clientId)
    {
        try
        {
            list<Api_Log__c> apiLogs=new List<Api_Log__c>();
            Id currentClientId=clientId[0];
            List<Id> attachmentIds = new List<Id>();
            List<String> filenames = new List<String>();
            
            List<ContentDocumentLink> contentDocumentList= [SELECT ContentDocumentId,Id,LinkedEntityId FROM ContentDocumentLink WHERE LinkedEntityId = :currentClientId];
            System.debug(contentDocumentList);
            
            List<Id> allIds = new List<Id>();
            
            for(ContentDocumentLink cdl:contentDocumentList)
            {
                Id currentId;
                currentId = cdl.ContentDocumentId;
                allIds.add(currentId);
            }
            
            List<ContentVersion> contentVersionList = [SELECT Id,Title,VersionData,FileType,ContentSize,ContentModifiedDate FROM ContentVersion WHERE ContentDocumentId IN :allIds AND (Title Like '%Retainer%' OR Title Like '%retainer%') ];
            System.debug(contentVersionList);
            
            ContentVersion currentContentVersion = null;
            if(contentVersionList.size()>0)
            {
                currentContentVersion = contentVersionList[0];
            }
            
            if(currentContentVersion!=null)
            {
                
                Blob retainerFileContent = currentContentVersion.VersionData;
                //         String retainerFileContent64 = EncodingUtil.base64Encode(retainerFileContent);
                
                Datetime dTime = currentContentVersion.ContentModifiedDate; 
                
                Client__c currentClient = [Select Name,Email__c,Phone__c,Social_Security__c, Phone_3__c, Alternative_Contact_Email__c,How_long_did_each_application_take__c, Secondary_treatment_date__c,
                                           Birth_Date__c,Gender__c,Street__c,City__c,State__c,Zip_Code__c,City_Diagnosed_in__c,
                                           Name_of_Claimant_if_calling_for_someone__c,Relationship_to_the_Deceased__c,Date_Deceased__c,Emergency_contact_name__c,Deceased__c,State_Diagnosed_In__c,
                                           Emergency_contact_phone__c,Emergency_contact_relationship__c,When_1st_exposed_used__c,Claimant_Age_At_Diagnosis__c,
                                           When_last_exposed_used__c,Calling_for_yourself_or_someone_else__c,Qualifier_Recording__c,How_often_did_you_use_this_product__c,
                                           In_what_state_were_you_1st_exposed_to__c,Where_was_the_product_used__c,Medication_End_Date__c,
                                           Date_Diagnosed_Injury_Date__c,Where_diagnosed_name__c,Where_diagnosed_address__c,Deceased_City__c,State_Diagnosed__c,
                                           Where_diagnosed_phone__c,Type_of_treatment_received__c,Treatment_Date_s__c,Deceased_State__c,Cause_of_Death__c,
                                           Where_treated_name__c,Where_treated_address__c,Where_treated_phone__c,How_did_you_know_causes_cancer__c,
                                           When_did_you_know_causes_cancer__c,Best_Contact_Time__c,Notes__c,Best_Contact_Method__c, Legal_Calls_Response__c,Name_of_Company__c,
                                           How_long_were_you_employed__c,How_long_did_they_live_work_on_the_farm__c,Exposure_Mixed_Sprayed_Applied_etc__c,You_or_loved_one_personally_handle_Round__c,
                                           Surfactant_or_adjuvant_mixed_with_PQ__c,Where_did_you_buy_product__c,Proof_Of_Purchase__c,Who_supplied_or_purchased_the_Paraquat__c,Paraquat_Type__c,
                                           Worked_for_someone_with_a_pesticide_lice__c,Supervisor_If_Yes_Name__c, Live_or_Work_on_a_farm_where_Paraquat__c, Name_of_Farm__c,Farm_Type_and_Address__c,
                                           Type_of_crops_grown_at_location__c,What_was_the_purpose_of_Paraquat_use__c,Explain_contact_and_why_believed_it_was__c,How_often_did_you_use_Paraquat__c,
                                           State_Injured__c,How_were_you_exposed__c,How_long_was_IP_exposed__c,Usage_Type__c,Medication__c, Type_of_Injury__c,Has_a_DaTscan_been_performed__c,
                                           Diagnosed_with_Parkinson_s_disease__c, Type_of_Paraquat_Cancer_Diagnosed_with__c, Treatment_Paraquat__c,Pharmacy_Name__c,Pharmacy_Phone__c,Pharmacy_Address_Street__c,
                                           Pharmacy_Address_State__c,Pharmacy_Address_Zip__c,Smoker__c,Tobacco_use_start_date__c, Tobacco_use_end_date__c, When_Did_You_Find_Out_Paraquat_Causes__c,
                                           Copy_of_death_certificate__c, If_indirect_how_was_IP_exposed__c, Did_IP_inhale_Paraquat__c, IP_handle_transport_Paraquat__c,
                                           IP_get_PQ_on_skin_clothes__c, Describe_environment_where_exposed__c, Willing_to_sign_Affidavit__c, Appointed_by_court_as_IP_s_rep__c, 
                                           Discuss_claim_Hx_with_emergency_contact__c, Have_bottles_or_containers__c, Neurologist_disorder_specialist_contact__c,
                                           Years_license_was_held__c, Total_number_of_days_used__c, Medication_date_range__c,Copy_of_court_docs_appointing_your_rep__c,Where_did_IP_live_when_exposed__c,
                                           Do_you_have_a_Pesticide_License__c, Did_IP_purchase_product__c, Served_in_Military__c, Stationed_at_which_military_base_s__c,
                                           Still_Employed__c, Symptoms_Start_Date__c,Did_you_have_or_had_any_of_the_following__c,Insurance_company_name__c

                                           from Client__c where id=:currentClientId];
                
                
                String lstName,fstName,nameOfCaller;
                
                if(currentClient.Name_of_Claimant_if_calling_for_someone__c!=null)
                {
                    List<String> comingNames = getNames(currentClient.Name_of_Claimant_if_calling_for_someone__c);
                    System.debug('Back into main');
                    Integer listSize = comingNames.size();
                    if(listSize==1)
                    {
                        fstName = null;
                        lstName = comingNames.get(0);
                    }
                    else
                    {
                        fstName = comingNames.get(0);
                        lstName = comingNames.get(listSize-1);
                    }
                    nameOfCaller = currentClient.Name==Null?'':currentClient.Name;
                }
                else
                {
                    System.debug('Client Name : ' + currentClient.Name);
                    List<String> comingNames = getNames(currentClient.Name);
                    Integer listSize = comingNames.size();
                    if(listSize==1)
                    {
                        fstName = null;
                        lstName = comingNames.get(0);
                    }
                    else
                    {
                        fstName = comingNames.get(0);
                        lstName = comingNames.get(listSize-1);
                    }
                    
                    
                }              
                
                
                String leadProvider = 'Express Marketing';
                String hear = 'Express Marketing';
                String caseType = '407 - Sheridan Ross PQ 50';
                
                String firstname=fstName==Null?'test':fstName;
                String lastname=lstName==Null?'test':lstName;
                String fullname = firstname + ' ' + lastname;
            
                String dateOfBirth = currentClient.Birth_Date__c==Null?'01/01/1700':checkDate(String.valueOf(currentClient.Birth_Date__c));
                String socialSecurityNumber = currentClient.Social_Security__c == Null?'000000000':currentClient.Social_Security__c;
                String phone=currentClient.Phone__c==Null?'000000000':currentClient.Phone__c;
                String EmergencyContactEmail=currentClient.Alternative_Contact_Email__c==Null?'noemail@noemail.com':currentClient.Alternative_Contact_Email__c;
                String phone3=currentClient.Phone_3__c==Null?'000000000':currentClient.Phone_3__c;
                String primaryemail=currentClient.Email__c==Null?'noemail@noemail.com':currentClient.Email__c;
                String street = currentClient.Street__c==Null?'':currentClient.Street__c;
                String city=currentClient.City__c==Null?'':currentClient.City__c;
                String textYou = 'Yes';
                String state=currentClient.State__c==Null?'':currentClient.State__c;
                String zip=currentClient.Zip_Code__c==Null?'':currentClient.Zip_Code__c;
                String country = 'US';
                String youOrLoveOneExposedParaquatGramoxone = 'Yes';
                String ipExposedIndustrialChemicals = 'No';
                String ifYesList = 'N/A';
                String readOrInformedSafety = 'No';
                String ifYesPublication = 'N/A';
                String preferedCorrespondence = 'Both';
                String representedByAttorney = 'No';
                String mailingAddress = street +'' + city +''+state +''+ ','+ zip;
                String bestContactTime1 = currentClient.Best_Contact_Time__c==Null?'':currentClient.Best_Contact_Time__c;
                String bestContactMethod = currentClient.Best_Contact_Method__c==Null?'':currentClient.Best_Contact_Method__c;
                String gender = currentClient.Gender__c==Null?'':currentClient.Gender__c;
                String injuredPartyName = currentClient.Name==Null?'':currentClient.Name;
                String emergencyName = currentClient.Emergency_contact_name__c==Null?'':currentClient.Emergency_contact_name__c;
                String emergencyPhone = currentClient.Emergency_contact_phone__c==Null?'':currentClient.Emergency_contact_phone__c;
                String emergencyPartyRelationship = currentClient.Emergency_contact_relationship__c==Null?'':currentClient.Emergency_contact_relationship__c;
                String discussClaimHxWithEmergencyContact = currentClient.Discuss_claim_Hx_with_emergency_contact__c == Null?'':currentClient.Discuss_claim_Hx_with_emergency_contact__c;
                String callingFor = currentClient.Calling_for_yourself_or_someone_else__c==Null?'':currentClient.Calling_for_yourself_or_someone_else__c;           
                String callerRelationship = currentClient.Relationship_to_the_Deceased__c==Null?'':currentClient.Relationship_to_the_Deceased__c;
                String deceased = currentClient.Deceased__c==Null?'':currentClient.Deceased__c;
                String selectInsurance = currentClient.Did_you_have_or_had_any_of_the_following__c == Null?'':currentClient.Did_you_have_or_had_any_of_the_following__c;
                String dateDeceased = currentClient.Date_Deceased__c==Null?'':currentClient.Date_Deceased__c;
                String stateDeceased = currentClient.Deceased_State__c==Null?'':currentClient.Deceased_State__c;
                String copyOfDeathCertificate = currentClient.Copy_of_death_certificate__c == Null? '':currentClient.Copy_of_death_certificate__c;
                String describeDuration = currentClient.How_long_was_IP_exposed__c == Null? '':currentClient.How_long_was_IP_exposed__c;
                String HowLongEachApplicationTake = currentClient.How_long_did_each_application_take__c == Null? '':currentClient.How_long_did_each_application_take__c;
                String causeOfDeath = currentClient.Cause_of_Death__c==Null?'':currentClient.Cause_of_Death__c; 
                String insuranceCompanyName = currentClient.Insurance_company_name__c == Null?'':currentClient.Insurance_company_name__c;         
                String appointedByCourtAsIpRep = currentClient.Appointed_by_court_as_IP_s_rep__c == Null?'':currentClient.Appointed_by_court_as_IP_s_rep__c;
                String copyOfCourtDocsAppointingRep = currentClient.Copy_of_court_docs_appointing_your_rep__c == Null?'':currentClient.Copy_of_court_docs_appointing_your_rep__c;
                String didInjuredPartyServedInMilitary = currentClient.Served_in_Military__c == Null?'':currentClient.Served_in_Military__c;
                String branchBasesStationed = currentClient.Stationed_at_which_military_base_s__c == Null?'':currentClient.Stationed_at_which_military_base_s__c;
                String willToSignAffidavit = currentClient.Willing_to_sign_Affidavit__c == Null?'':currentClient.Willing_to_sign_Affidavit__c;
                String currentlyEmployed = currentClient.Still_Employed__c == Null?'':currentClient.Still_Employed__c;
                String nameOfCompany = currentClient.Name_of_Company__c == Null?'':currentClient.Name_of_Company__c;
                String howLongDidLiveWorkOnFarm = currentClient.How_long_did_they_live_work_on_the_farm__c == Null?'':currentClient.How_long_did_they_live_work_on_the_farm__c;
                String ExposureMixedSprayedApplied = currentClient.Exposure_Mixed_Sprayed_Applied_etc__c == Null?'':currentClient.Exposure_Mixed_Sprayed_Applied_etc__c;
                String ipHandleTransportparaquat = currentClient.IP_handle_transport_Paraquat__c == Null?'':currentClient.IP_handle_transport_Paraquat__c;
                String youOrLoveOnePersonallyHandleRound = currentClient.You_or_loved_one_personally_handle_Round__c == Null?'':currentClient.You_or_loved_one_personally_handle_Round__c;
                String ifIndirectHowIpExposed = currentClient.If_indirect_how_was_IP_exposed__c == Null? '':currentClient.If_indirect_how_was_IP_exposed__c;
                String youOrLoveOnePersonallyPreparePQ = currentClient.You_or_loved_one_personally_handle_Round__c == Null?'':currentClient.You_or_loved_one_personally_handle_Round__c;
                String surfactantOrAdjuvantMixedPQ = currentClient.Surfactant_or_adjuvant_mixed_with_PQ__c == Null?'':currentClient.Surfactant_or_adjuvant_mixed_with_PQ__c;
                String didIpPurchaseProduct = currentClient.Did_IP_purchase_product__c == Null?'':currentClient.Did_IP_purchase_product__c;
                String whereBuyProduct = currentClient.Where_did_you_buy_product__c == Null?'':currentClient.Where_did_you_buy_product__c;
                String ProofOfPurchase = currentClient.Proof_Of_Purchase__c == Null?'':currentClient.Proof_Of_Purchase__c;
                String haveBottlesOrContainers = currentClient.Have_bottles_or_containers__c == Null?'':currentClient.Have_bottles_or_containers__c;
                String WhoSuppliedOrPurchasedParaquat = currentClient.Who_supplied_or_purchased_the_Paraquat__c == Null?'':currentClient.Who_supplied_or_purchased_the_Paraquat__c;
                String ParaquatType = currentClient.Paraquat_Type__c == Null?'':currentClient.Paraquat_Type__c;
                String doHavePesticideLicense = currentClient.Do_you_have_a_Pesticide_License__c ==Null?'':currentClient.Do_you_have_a_Pesticide_License__c;
                String yearsLicenseWasHeld = currentClient.Years_license_was_held__c ==Null?'':currentClient.Years_license_was_held__c;
                String workedForSomeoneWithPesticideLicen = currentClient.Worked_for_someone_with_a_pesticide_lice__c == Null?'':currentClient.Worked_for_someone_with_a_pesticide_lice__c;
                String supervisorName = currentClient.Supervisor_If_Yes_Name__c == Null?'':currentClient.Supervisor_If_Yes_Name__c;
                String whereOrWorkedOnFarm = currentClient.Live_or_Work_on_a_farm_where_Paraquat__c == Null?'':currentClient.Live_or_Work_on_a_farm_where_Paraquat__c;
                String whereDidIpLiveWhenexposed = currentClient.Where_did_IP_live_when_exposed__c == Null?'':currentClient.Where_did_IP_live_when_exposed__c;
                String nameOfFarm = currentClient.Name_of_Farm__c == Null?'':currentClient.Name_of_Farm__c;
                String FarmTypeandAddress = currentClient.Farm_Type_and_Address__c == Null?'':currentClient.Farm_Type_and_Address__c;
                String typeOfCropsGrownAtLocation = currentClient.Type_of_crops_grown_at_location__c == Null?'':currentClient.Type_of_crops_grown_at_location__c;
                String WhatwasthepurposeofParaquat = currentClient.What_was_the_purpose_of_Paraquat_use__c == Null?'':currentClient.What_was_the_purpose_of_Paraquat_use__c;
                String explainContactAndWhyBelieve = currentClient.Explain_contact_and_why_believed_it_was__c == Null?'':currentClient.Explain_contact_and_why_believed_it_was__c;
                String HowOftenUseParaquat = currentClient.How_often_did_you_use_Paraquat__c == Null?'':currentClient.How_often_did_you_use_Paraquat__c;
                String stateInjured = currentClient.State_Injured__c == Null?'':currentClient.State_Injured__c;
                String startDate = currentClient.When_1st_exposed_used__c==Null?'':currentClient.When_1st_exposed_used__c;
                String endDate = currentClient.When_last_exposed_used__c==Null?'':currentClient.When_last_exposed_used__c;
                String totalNumberOfDaysUsed = currentClient.Total_number_of_days_used__c == Null?'':currentClient.Total_number_of_days_used__c;
                String howWereYouExposed = currentClient.How_were_you_exposed__c == Null?'':currentClient.How_were_you_exposed__c;
                String ipGetPqOnSkinCloths = currentClient.IP_get_PQ_on_skin_clothes__c == Null?'':currentClient.IP_get_PQ_on_skin_clothes__c;
                String didIpInhaleParaquat = currentClient.Did_IP_inhale_Paraquat__c == Null? '':currentClient.Did_IP_inhale_Paraquat__c;
                String HowLongWasIpExposed = currentClient.How_long_was_IP_exposed__c == Null?'':currentClient.How_long_was_IP_exposed__c;
                String describeEnvironmentWhereExposed = currentClient.Describe_environment_where_exposed__c == Null?'':currentClient.Describe_environment_where_exposed__c;
                String UsageType = currentClient.Usage_Type__c == Null?'':currentClient.Usage_Type__c;              
                String UsStateExposed = currentClient.State_Injured__c == Null?'':currentClient.State_Injured__c;
                String medication = currentClient.Medication__c == Null?'':currentClient.Medication__c;
                String treatmentDate = currentClient.Treatment_Date_s__c==Null?'':currentClient.Treatment_Date_s__c;
                String typeOfInjury = currentClient.Type_of_Injury__c == Null?'':currentClient.Type_of_Injury__c;
                String symptomsStartDate = currentClient.Symptoms_Start_Date__c == Null?'':currentClient.Symptoms_Start_Date__c;
                String hasDatScanPerformed = currentClient.Has_a_DaTscan_been_performed__c == Null?'':currentClient.Has_a_DaTscan_been_performed__c;
                String diagnosedWithParkinsonsDisease = currentClient.Diagnosed_with_Parkinson_s_disease__c == Null?'':currentClient.Diagnosed_with_Parkinson_s_disease__c;
                String typeofParaquatCancer = currentClient.Type_of_Paraquat_Cancer_Diagnosed_with__c == Null?'':currentClient.Type_of_Paraquat_Cancer_Diagnosed_with__c;
                String dateDiagnosed = currentClient.Date_Diagnosed_Injury_Date__c==Null?'':currentClient.Date_Diagnosed_Injury_Date__c;
                String whereDiagnosedName = currentClient.Where_diagnosed_name__c==Null?'':currentClient.Where_diagnosed_name__c;
                String whereDiagnosedAddress = currentClient.Where_diagnosed_address__c==Null?'':(currentClient.Where_diagnosed_address__c).escapeJava();
                String whereDiagnosedPhone = currentClient.Where_diagnosed_phone__c==Null?'0000000000':currentClient.Where_diagnosed_phone__c;
                String typeOfTreatment = currentClient.Treatment_Paraquat__c == Null?'':currentClient.Treatment_Paraquat__c;
                String treatmentFacilityAddress = currentClient.Where_treated_address__c==Null?'':(currentClient.Where_treated_address__c).escapeJava();
                String treatmentFacilityPhone = currentClient.Where_treated_phone__c==Null?'0000000000':currentClient.Where_treated_phone__c;
                String treatmentFacilityName = currentClient.Where_treated_name__c==Null?'':currentClient.Where_treated_name__c;                
                String neurologistDisorderSpecialistContact = currentClient.Neurologist_disorder_specialist_contact__c == Null?'':currentClient.Neurologist_disorder_specialist_contact__c;
                String pharmacyName1 = currentClient.Pharmacy_Name__c == Null?'':currentClient.Pharmacy_Name__c;
                String pharmacyPhone = currentClient.Pharmacy_Phone__c == Null?'':currentClient.Pharmacy_Phone__c;
                String pharmacyStreet = currentClient.Pharmacy_Address_Street__c == Null?'':currentClient.Pharmacy_Address_Street__c;
                String pharmacyState = currentClient.Pharmacy_Address_State__c == Null?'':currentClient.Pharmacy_Address_State__c;
                String pharmacyZip = currentClient.Pharmacy_Address_Zip__c == Null?'':currentClient.Pharmacy_Address_Zip__c;
                String pharmacyName = pharmacyName1 + ', ' + pharmacyPhone + ', ' + pharmacyStreet + ', ' + pharmacyState + ', ' + pharmacyZip;
                String tobaccoProductUse = currentClient.Smoker__c == Null?'':currentClient.Smoker__c;
                String diagnosingPhysician = whereDiagnosedName + '' + whereDiagnosedAddress + '' + whereDiagnosedPhone;
                String smokingStart = currentClient.Tobacco_use_start_date__c == Null?'':currentClient.Tobacco_use_start_date__c;
                String smokingEnd = currentClient.Tobacco_use_end_date__c == Null?'':currentClient.Tobacco_use_end_date__c;
                String WhenDidYouFindOutParaquat = currentClient.When_Did_You_Find_Out_Paraquat_Causes__c == Null?'':currentClient.When_Did_You_Find_Out_Paraquat_Causes__c;
                String howDidYouMakeConnection = currentClient.How_did_you_know_causes_cancer__c;
                String farmDetails = nameOfFarm + ', ' + FarmTypeandAddress;
                String treatmentDateRange = currentClient.Secondary_treatment_date__c == Null?'':currentClient.Secondary_treatment_date__c;
                String otherDocs = currentClient.Secondary_treatment_date__c == Null?'':currentClient.Secondary_treatment_date__c; 
                String medicationStartDate = currentClient.Medication_date_range__c == Null?'':currentClient.Medication_date_range__c;
                String medicationEndDate = currentClient.Medication_End_Date__c == Null?'':currentClient.Medication_End_Date__c;                
                String callRecording = currentClient.Qualifier_Recording__c==Null?'':currentClient.Qualifier_Recording__c;
                String notes = currentClient.Notes__c==Null?'':(currentClient.Notes__c).escapeJava();    
                
                boolean flag = false;
                String body = '';
                String filename = lastname + ', ' + firstname + ' - Retainer Medical Authorization.pdf';
                
                if(currentContentVersion!=null)
                {
                    String mimeType = 'pdf';

                    body = '&LeadProvider=' + EncodingUtil.urlEncode(leadProvider,'UTF-8') + 
                        '&Hear=' +EncodingUtil.urlEncode(hear,'UTF-8')+ 
                        '&CaseType='+EncodingUtil.urlEncode(caseType,'UTF-8')+
                        '&FullName='+EncodingUtil.urlEncode(fullname,'UTF-8')+
                        '&Custom748='+EncodingUtil.urlEncode(callingFor,'UTF-8')+
                        '&Custom734='+EncodingUtil.urlEncode(gender,'UTF-8')+
                        '&Custom809='+EncodingUtil.urlEncode(dateOfBirth,'UTF-8')+
                        '&Address1='+EncodingUtil.urlEncode(street,'UTF-8')+
                        '&City='+EncodingUtil.urlEncode(city,'UTF-8')+
                        '&State='+EncodingUtil.urlEncode(state,'UTF-8')+
                        '&Zip='+EncodingUtil.urlEncode(zip,'UTF-8')+  
                        '&Custom813='+EncodingUtil.urlEncode(howWereYouExposed,'UTF-8')+                      
                        '&Custom736='+EncodingUtil.urlEncode(Phone3,'UTF-8')+
                        '&CellPhone='+EncodingUtil.urlEncode(phone,'UTF-8')+
                        '&PrimaryEmail='+EncodingUtil.urlEncode(primaryemail,'UTF-8')+ 
                        '&Custom746='+EncodingUtil.urlEncode(EmergencyContactEmail,'UTF-8')+ 
                        '&Custom763='+EncodingUtil.urlEncode(UsStateExposed,'UTF-8')+
                        '&Custom749='+EncodingUtil.urlEncode(injuredPartyName,'UTF-8')+                    
                        '&Custom743='+EncodingUtil.urlEncode(emergencyName,'UTF-8')+
                        '&Custom744='+EncodingUtil.urlEncode(emergencyPartyRelationship,'UTF-8')+
                        '&Custom745='+EncodingUtil.urlEncode(emergencyPhone,'UTF-8')+                        
                        '&Custom752='+EncodingUtil.urlEncode(deceased,'UTF-8')+
                        '&Custom753='+EncodingUtil.urlEncode(dateDeceased,'UTF-8')+
                        '&Custom755='+EncodingUtil.urlEncode(causeOfDeath,'UTF-8')+
                        '&Custom766='+EncodingUtil.urlEncode(HowLongEachApplicationTake,'UTF-8')+
                        '&Custom797='+EncodingUtil.urlEncode(insuranceCompanyName,'UTF-8')+
                        '&Custom811='+EncodingUtil.urlEncode(stateDeceased,'UTF-8')+
                        '&Custom813='+EncodingUtil.urlEncode(notes,'UTF-8')+
                        '&Country='+EncodingUtil.urlEncode(country,'UTF-8')+
                        '&Custom766='+EncodingUtil.urlEncode(describeDuration,'UTF-8')+
                        '&Custom772='+EncodingUtil.urlEncode(surfactantOrAdjuvantMixedPQ,'UTF-8')+
                        '&Custom775='+EncodingUtil.urlEncode(workedForSomeoneWithPesticideLicen,'UTF-8')+
                        '&Custom776='+EncodingUtil.urlEncode(supervisorName,'UTF-8')+
                        '&Custom784='+EncodingUtil.urlEncode(WhenDidYouFindOutParaquat,'UTF-8')+
                        '&Custom785='+EncodingUtil.urlEncode(howDidYouMakeConnection ,'UTF-8')+
                        '&Custom803='+EncodingUtil.urlEncode(typeOfInjury ,'UTF-8')+
                        '&Custom805='+EncodingUtil.urlEncode(medication ,'UTF-8')+
                        '&Custom821='+EncodingUtil.urlEncode(totalNumberOfDaysUsed ,'UTF-8')+    
                        '&Custom796='+EncodingUtil.urlEncode(selectInsurance ,'UTF-8')+                         
                        '&Custom757='+EncodingUtil.urlEncode(copyOfCourtDocsAppointingRep, 'UTF-8')+
                        '&Custom754='+EncodingUtil.urlEncode(copyOfDeathCertificate, 'UTF-8')+
                        '&Custom765='+EncodingUtil.urlEncode(ifIndirectHowIpExposed, 'UTF-8')+
                        '&Custom770='+EncodingUtil.urlEncode(didIpInhaleParaquat, 'UTF-8')+
                        '&Custom769='+EncodingUtil.urlEncode(ipGetPqOnSkinCloths, 'UTF-8')+
                        '&Custom767='+EncodingUtil.urlEncode(describeEnvironmentWhereExposed, 'UTF-8')+
                        '&Custom777='+EncodingUtil.urlEncode(willToSignAffidavit, 'UTF-8')+
                        '&Custom756='+EncodingUtil.urlEncode(appointedByCourtAsIpRep, 'UTF-8')+
                        '&Custom747='+EncodingUtil.urlEncode(discussClaimHxWithEmergencyContact, 'UTF-8')+
                        '&Custom782='+EncodingUtil.urlEncode(haveBottlesOrContainers, 'UTF-8')+
                        '&Custom812='+EncodingUtil.urlEncode(neurologistDisorderSpecialistContact, 'UTF-8')+
                        '&Custom762='+EncodingUtil.urlEncode(whereDidIpLiveWhenexposed, 'UTF-8')+
                        '&Custom774='+EncodingUtil.urlEncode(yearsLicenseWasHeld, 'UTF-8')+
                        '&Custom791='+EncodingUtil.urlEncode(currentlyEmployed, 'UTF-8')+
                        '&Custom790='+EncodingUtil.urlEncode(branchBasesStationed, 'UTF-8')+
                        '&Custom789='+EncodingUtil.urlEncode(didInjuredPartyServedInMilitary, 'UTF-8')+
                        '&Custom778='+EncodingUtil.urlEncode(didIpPurchaseProduct, 'UTF-8')+
                        '&Custom773='+EncodingUtil.urlEncode(doHavePesticideLicense, 'UTF-8')+
                        '&Custom761='+EncodingUtil.urlEncode(endDate, 'UTF-8')+
                        '&Custom760='+EncodingUtil.urlEncode(startDate, 'UTF-8')+
                        '&Custom786='+EncodingUtil.urlEncode(tobaccoProductUse, 'UTF-8')+
                        '&Custom787='+EncodingUtil.urlEncode(smokingStart, 'UTF-8')+
                        '&Custom788='+EncodingUtil.urlEncode(smokingEnd, 'UTF-8')+
                        '&Custom783='+EncodingUtil.urlEncode(ProofOfPurchase, 'UTF-8')+
                        '&Custom810='+EncodingUtil.urlEncode(socialSecurityNumber, 'UTF-8')+
                        '&Custom798='+EncodingUtil.urlEncode(diagnosedWithParkinsonsDisease, 'UTF-8')+
                        '&Custom792='+EncodingUtil.urlEncode(nameOfCompany, 'UTF-8')+
                        '&Custom799='+EncodingUtil.urlEncode(dateDiagnosed, 'UTF-8')+
                        '&Custom800='+EncodingUtil.urlEncode(diagnosingPhysician, 'UTF-8')+
                        '&Custom801='+EncodingUtil.urlEncode(treatmentDate, 'UTF-8')+
                        '&Custom802='+EncodingUtil.urlEncode(treatmentFacilityName, 'UTF-8')+
                        '&Custom771='+EncodingUtil.urlEncode(youOrLoveOnePersonallyPreparePQ, 'UTF-8')+
                        '&Custom764='+EncodingUtil.urlEncode(youOrLoveOnePersonallyHandleRound, 'UTF-8')+
                        '&Custom794='+EncodingUtil.urlEncode(howDidYouMakeConnection, 'UTF-8')+
                        '&Custom779='+EncodingUtil.urlEncode(whereBuyProduct, 'UTF-8')+
                        '&Custom807='+EncodingUtil.urlEncode(pharmacyName, 'UTF-8')+
                        '&Custom759='+EncodingUtil.urlEncode(youOrLoveOneExposedParaquatGramoxone, 'UTF-8')+
                        '&Custom780='+EncodingUtil.urlEncode(ipExposedIndustrialChemicals, 'UTF-8')+
                        '&Custom781='+EncodingUtil.urlEncode(ifYesList, 'UTF-8')+
                        '&Custom793='+EncodingUtil.urlEncode(readOrInformedSafety, 'UTF-8')+
                        '&Custom794='+EncodingUtil.urlEncode(ifYesPublication, 'UTF-8')+
                        '&Custom742='+EncodingUtil.urlEncode(preferedCorrespondence, 'UTF-8')+
                        '&Custom758='+EncodingUtil.urlEncode(representedByAttorney, 'UTF-8')+
                        '&Custom804='+EncodingUtil.urlEncode(symptomsStartDate, 'UTF-8')+
                        '&Custom814='+EncodingUtil.urlEncode(treatmentDateRange, 'UTF-8')+
                        '&Custom815='+EncodingUtil.urlEncode(otherDocs, 'UTF-8')+
                        '&Custom820='+EncodingUtil.urlEncode(ipHandleTransportparaquat, 'UTF-8')+
                        '&Custom823='+EncodingUtil.urlEncode(farmDetails, 'UTF-8')+
                        '&Custom806='+EncodingUtil.urlEncode(medicationStartDate + '-' + medicationEndDate, 'UTF-8')+                  
                        '&MailingAddress1='+EncodingUtil.urlEncode(mailingAddress, 'UTF-8')+
                        

                        '&ReturnJSON=True';                   
                    
                    flag = True;
                }
                
                if(flag)
                {
                    
                    LegalCall_API_Metadata__mdt metadata = [Select ApiUrl__c,ApiKey__c  from LegalCall_API_Metadata__mdt];
                    
                    String apiURL = metadata.ApiUrl__c;
                    String apiKey = metadata.ApiKey__c;
                    
                    String finalUrl = apiURL + '?Key=' + EncodingUtil.urlEncode(apiKey,'UTF-8') + body;
                    System.debug('Final Url : ' + finalUrl);    

                    Blob realBody = multiPartFormDataBody(retainerFileContent , '' , filename,new Map<String,String>());
                    Map<String,String> pHeader = new Map<String,String>();
                    pHeader.put('Content-Type', 'multipart/form-data; boundary=' + BOUNDARY);
                    
                    ApiCaller.ApiResponse getApiCall=ApiCaller.apiCallPleaseWork(finalUrl,'POST',realBody,pHeader);
                    apiLogs.add(getApiCall.apiLog);
                    System.debug(getApiCall);
                    System.debug('Response Body : ' + getApiCall.responseBody);
                    
                    Integer result = getApiCall.statuscode;
                    String resultResponse = getApiCall.responseBody;
                    
                    if(result==200)
                    {
                        currentClient.Legal_Calls_Response__c = resultResponse;
                    }
                    else
                    {
                        currentClient.Legal_Calls_Response__c = resultResponse ;
                    }
                    update currentClient;
                    
                    if(apiLogs.size()>0)
                    {
                        insert apiLogs;
                    }
                }
            }
            else
            {
                System.debug(currentContentVersion);
            }
        }
        catch(exception e)
        {
            System.debug('Error : ' + e.getMessage());
            List<String> errorEmails=new List<String>();
            errorEmails.add('michael.b@thelegalleads.com');
            Email_Logger.LogError('Error in LegalCallsParaquat - legalCallsParaquatFuture','Message: '+e.getMessage()+'<br/>StackTrace: '+e.getStackTraceString(),errorEmails);
        }
    }
    
    Public static List<String> getNames(String anyName)
    {
        System.debug('anyName : ' + anyName);
        List<String> names = new List<String>();
        String lName,fName;
        Integer whiteSpaces = anyName.countMatches(' ');
        if(whiteSpaces==0)
        {
            lName = anyName;
            System.debug('LastName is : ' + lName);
            names.add(anyName);
            return names;
        }
        else if(whiteSpaces>=1)
        {
            List<String> fullName = anyName.split(' ');
            fName = fullName.get(0);
            System.debug('First Name is : ' + fName);
            names.add(fName);
            lName = fullName.get(whiteSpaces);
            System.debug('Last Name is : ' + lName);
            names.add(lName);
            return names;
        }else
        {
            System.debug('In else');
            return null;
        }
    }
    
    
    public static String checkDate(String dateValue)
    {
        Integer day,month,year;
        List<String> parts = dateValue.split('/');
        if(parts.size()==3)
        {
            month = Integer.valueOf(parts.get(0));
            day = Integer.valueOf(parts.get(1));
            year = Integer.valueOf(parts.get(2));
            if((day<=31 && day>=01) && (month<=12 && month>=01) && (year<=System.Today().year()))
            {
                String returnDate = month + '/' + day + '/' + year;
                return returnDate;
            }
            else
            {
                return '';
            }
        }
        else
        {
            return '';
        }
        
    }
    
        /**
     * 
     *
     * @param file The file that will be uploaded.
     * @param contentType The content-type of the file.  Will default to application/octet-stream.
     * @param filename Name to give the file.
     * @param formDataMap Any extra metadata that you want to send.
     *
     * @return Blob of the complete multipart form.
     */

    public static Blob multiPartFormDataBody(Blob file, String contentType, String filename, Map<String, String> metadataMap) {
        contentType = contentType == '' ? 'application/octet-stream' : contentType;
        String bodyStartHex = EncodingUtil.convertToHex(Blob.valueOf(EXTRABOUNDARY + '\r\nContent-Disposition: form-data; name=\"data\"; filename="' + filename + '"\r\nContent-Type: ' + contentType + '\r\n\r\n'));
        String bodyEndHex = EncodingUtil.convertToHex(Blob.valueOf(EXTRABOUNDARY + '--\r\n'));
    
        bodyStartHex += EncodingUtil.convertToHex(file);
        if (metadataMap != null && metadataMap.size() != 0) {
            String formElements = '\r\n';
            for (String key : metadataMap.keySet()) {
                formElements += EXTRABOUNDARY + '\r\nContent-Disposition: form-data; name=\"' + key + '\"\r\n\r\n' + metadataMap.get(key) + '\r\n';
            }
            bodyStartHex += EncodingUtil.convertToHex(Blob.valueOf(formElements));
        } else {
            // the extra '--' at the end is crucial
            bodyEndHex = EncodingUtil.convertToHex(Blob.valueOf('\r\n' + EXTRABOUNDARY + '--'));
        }
        return EncodingUtil.convertFromHex(bodyStartHex + bodyEndHex);
    }
}