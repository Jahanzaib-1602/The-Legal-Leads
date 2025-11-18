public class LegalCallsParaquat {
    @invocableMethod(label='LegalCalls_Campaign_Paraquat' description='This method will return the Legal Calls Campaign Paraquat API response.')
    public static void campaignLegalCallsParaquat(List<Id> clientIds) {
        if(System.IsBatch() == false && System.isFuture() == false)
        { 
            // make your future call here 
            campaignLegalCallsParaquatFuture(clientIds);
        }
    }

    @future(callout=true)
    public static void campaignLegalCallsParaquatFuture(List<Id> clientIds){
        try{
            Id currentId = clientIds[0];
            System.debug('currentId: ' + currentId);
            String result = legalCallsCampaignRelayParaquat(currentId);
            System.debug('result: ' + result);
            if (result.contains('Contact IT')) {
                Client__c currentClient = [SELECT Salesforce_Response__c from Client__c WHERE Id = :currentId LIMIT 1];
                currentClient.Salesforce_Response__c = result;
                update currentClient;
            }
        }
        catch(exception e){
            Id currentId = clientIds[0];
            Client__c currentClient = [SELECT Salesforce_Response__c from Client__c WHERE Id = :currentId LIMIT 1];
            currentClient.Salesforce_Response__c = 'Contact IT: '+ e.getMessage();
            update currentClient;
        }
    }

    public static String legalCallsCampaignRelayParaquat(Id currentId){
        
        List<Api_Log__c> apiLogs = new List<Api_Log__c>();

        Client__c currentClient = [SELECT Id, Salesforce_Response__c, Name,Alternate_Name__c, Phone__c, Gender__c,
        Birth_Date__c, Social_Security__c, Mobile__c, Email__c, Street__c, City__c, State__c, Zip_Code__c, Best_Contact_Time__c,
        Best_Contact_Method__c, Emergency_contact_name__c, Emergency_contact_phone__c, Emergency_contact_relationship__c,
        Discuss_claim_Hx_with_emergency_contact__c, Calling_for_yourself_or_someone_else__c,
        Name_of_Claimant_if_calling_for_someone__c, Relationship_to_that_person__c, Relationship_to_the_Deceased__c,
        Deceased__c, Deceased_State__c, Date_Deceased__c, Copy_of_death_certificate__c, Cause_of_Death__c, Appointed_by_court_as_IP_s_rep__c,
        Copy_of_court_docs_appointing_your_rep__c, Product_Type__c, Usage_Type__c,
        When_1st_exposed_used__c, When_last_exposed_used__c, How_many_times_per_year_used__c, Total_number_of_days_used__c,
        Where_did_IP_live_when_exposed__c, Name_of_Farm__c, Farm_Type_and_Address__c, How_long_did_they_live_work_on_the_farm__c,
        State_Injured__c, Exposure_Mixed_Sprayed_Applied_etc__c, How_long_did_each_application_take__c, How_long_was_IP_exposed__c,
        Describe_environment_where_exposed__c, Type_of_crops_grown_at_location__c, IP_get_PQ_on_skin_clothes__c,
        Did_IP_inhale_the_product__c, Personally_prepare_handle_product__c, Surfactant_or_adjuvant_mixed_with_PQ__c,
        Did_IP_transport_the_product__c, Protective_gear_worn_during_exposure__c, Do_you_have_a_Pesticide_License__c,
        Years_license_was_held__c, Worked_for_someone_with_a_pesticide_lice__c, Supervisor_If_Yes_Name__c, Willing_to_sign_Affidavit__c,
        Did_IP_purchase_product__c, Where_did_you_buy_product__c, Proof_Of_Purchase__c, Have_bottles_or_containers__c,
        When_did_you_know_causes_cancer__c, How_did_you_know_causes_cancer__c, Smoker__c, Tobacco_use_start_date__c,
        Tobacco_use_end_date__c, Served_in_Military__c, Branch_of_service__c, Stationed_at_which_military_base_s__c,
        Still_Employed__c, Name_of_Company__c, How_long_were_you_employed__c, Did_you_have_or_had_any_of_the_following__c,
        Insurance_company_name__c, Name_of_Medical_Provider_Doctor__c, Where_diagnosed_name__c, Where_diagnosed_address__c,
        Where_diagnosed_phone__c, Treatment_Date_s__c, Has_a_DaTscan_MRI_been_performed__c, Name_of_Dr_who_ordered_diagnostic_test__c,
        Diagnostic_test_facility__c, Date_of_diagnostic_test__c, Neurologist_disorder_specialist_contact__c, Neurologist_treatment_date_s__c,
        Where_treated_name__c, Where_treated_address__c, Where_treated_phone__c, Type_of_treatment_received__c, Secondary_treatment_date__c,
        Diagnosis__c, Date_Diagnosed_Injury_Date__c, Medication__c, Type_of_proof__c, Medication_date_range__c, Pharmacy_Name__c,
        Pharmacy_Address_Street__c, Pharmacy_Address_City__c, Pharmacy_Address_State__c, Pharmacy_Address_Zip__c, Pharmacy_Phone__c, Notes__c,
        Age_at_Signup__c, Age_at_Diagnosis__c, Name_of_doctor_who_treated_IP__c, How_were_you_exposed__c, What_was_the_purpose_of_the_product_used__c 
        FROM Client__c WHERE Id = :currentId LIMIT 1];

        String fName, lName;
        Integer whiteSpaces = currentClient.Name.countMatches(' ');
        if(whiteSpaces==0){
            fName = null;
            lName = currentClient.Name;
            System.debug('LastName is : ' + lName);
        }
        else if(whiteSpaces>=1){
            List<String> fullName = currentClient.Name.split(' ');
            fName = fullName.get(0);
            System.debug('First Name is : ' + fName);
            lName = fullName.get(whiteSpaces);
            System.debug('Last Name is : ' + lName);
        }
        else{
            System.debug('Name In else');
        }

        String Name = currentClient.Name;
        String Phone = currentClient.Phone__c;
        if(Phone.contains('+1')){
            //Phone = '+1' + Phone;
        }
        else{
            Phone = '+1' + Phone;
        }
        String AlternateName = currentClient.Alternate_Name__c == null ? 'N/A' : currentClient.Alternate_Name__c;
        String Gender = currentClient.Gender__c == null ? 'N/A' : currentClient.Gender__c;
        String BirthDate = String.valueOf(currentClient.Birth_Date__c) == null ? 'N/A' : String.valueOf(currentClient.Birth_Date__c);
        String SocialSecurity = currentClient.Social_Security__c == null ? 'N/A' : currentClient.Social_Security__c;
        if(SocialSecurity.length() > 4 && SocialSecurity.length() < 10){
            SocialSecurity = SocialSecurity.substring(0, 3) + '-' + SocialSecurity.substring(3, 5) + '-' + SocialSecurity.substring(5);
        }
        else if(SocialSecurity.length() == 4){
            SocialSecurity = '000-00-' + SocialSecurity;
        }
        String Mobile = currentClient.Mobile__c == null ? 'N/A' : currentClient.Mobile__c;
        String Email = currentClient.Email__c == null ? 'N/A' : currentClient.Email__c;
        String Street = currentClient.Street__c == null ? 'N/A' : currentClient.Street__c;
        String City = currentClient.City__c == null ? 'N/A' : currentClient.City__c;
        String State = currentClient.State__c == null ? 'N/A' : currentClient.State__c;
        String ZipCode = currentClient.Zip_Code__c == null ? 'N/A' : currentClient.Zip_Code__c;
        String BestContactTime = currentClient.Best_Contact_Time__c == null ? 'N/A' : currentClient.Best_Contact_Time__c;
        String BestContactMethod = currentClient.Best_Contact_Method__c == null ? 'N/A' : currentClient.Best_Contact_Method__c;
        String EmergencyContactName = currentClient.Emergency_contact_name__c == null ? 'N/A' : currentClient.Emergency_contact_name__c;
        String EmergencyContactPhone = currentClient.Emergency_contact_phone__c == null ? 'N/A' : currentClient.Emergency_contact_phone__c;
        String EmergencyContactRelationship = currentClient.Emergency_contact_relationship__c == null ? 'N/A' : currentClient.Emergency_contact_relationship__c;
        String DiscussClaimHxWithEmergencyContact = currentClient.Discuss_claim_Hx_with_emergency_contact__c == null ? 'N/A' : currentClient.Discuss_claim_Hx_with_emergency_contact__c;
        String CallingForYourselfOrSomeoneElse = currentClient.Calling_for_yourself_or_someone_else__c == null ? 'N/A' : currentClient.Calling_for_yourself_or_someone_else__c;
        String NameOfClaimantIfCallingForSomeone = currentClient.Name_of_Claimant_if_calling_for_someone__c == null ? 'N/A' : currentClient.Name_of_Claimant_if_calling_for_someone__c;
        String RelationshipToThatPerson = currentClient.Relationship_to_that_person__c == null ? 'N/A' : currentClient.Relationship_to_that_person__c;
        String RelationshipToTheDeceased = currentClient.Relationship_to_the_Deceased__c == null ? 'N/A' : currentClient.Relationship_to_the_Deceased__c;
        String Deceased = currentClient.Deceased__c == null ? 'N/A' : currentClient.Deceased__c;
        String DeceasedState = currentClient.Deceased_State__c == null ? 'N/A' : currentClient.Deceased_State__c;
        String DateDeceased = String.valueOf(currentClient.Date_Deceased__c) == null ? 'N/A' : String.valueOf(currentClient.Date_Deceased__c);
        String CopyOfDeathCertificate = currentClient.Copy_of_death_certificate__c == null ? 'N/A' : currentClient.Copy_of_death_certificate__c;
        String CauseOfDeath = currentClient.Cause_of_Death__c == null ? 'N/A' : currentClient.Cause_of_Death__c;
        String AppointedByCourtAsIPsRep = currentClient.Appointed_by_court_as_IP_s_rep__c == null ? 'N/A' : currentClient.Appointed_by_court_as_IP_s_rep__c;
        String CopyOfCourtDocsAppointingYourRep = currentClient.Copy_of_court_docs_appointing_your_rep__c == null ? 'N/A' : currentClient.Copy_of_court_docs_appointing_your_rep__c;
        String HowDidYouKnowCausesCancer = currentClient.How_did_you_know_causes_cancer__c == null ? 'N/A' : currentClient.How_did_you_know_causes_cancer__c;
        String ProductType = currentClient.Product_Type__c == null ? 'N/A' : currentClient.Product_Type__c;
        String UsageType = currentClient.Usage_Type__c == null ? 'N/A' : currentClient.Usage_Type__c;
        String When1stExposedUsed = currentClient.When_1st_exposed_used__c == null ? 'N/A' : currentClient.When_1st_exposed_used__c;
        String WhenLastExposedUsed = currentClient.When_last_exposed_used__c == null ? 'N/A' : currentClient.When_last_exposed_used__c;
        String HowManyTimesPerYearUsed = currentClient.How_many_times_per_year_used__c == null ? 'N/A' : currentClient.How_many_times_per_year_used__c;
        String TotalNumberOfDaysUsed = currentClient.Total_number_of_days_used__c == null ? 'N/A' : currentClient.Total_number_of_days_used__c;
        String WhereDidIPLiveWhenExposed = currentClient.Where_did_IP_live_when_exposed__c == null ? 'N/A' : currentClient.Where_did_IP_live_when_exposed__c;
        String NameOfFarm = currentClient.Name_of_Farm__c == null ? 'N/A' : currentClient.Name_of_Farm__c;
        String FarmTypeAndAddress = currentClient.Farm_Type_and_Address__c == null ? 'N/A' : currentClient.Farm_Type_and_Address__c;
        String HowLongDidTheyLiveWorkOnTheFarm = currentClient.How_long_did_they_live_work_on_the_farm__c == null ? 'N/A' : currentClient.How_long_did_they_live_work_on_the_farm__c;
        String StateInjured = currentClient.State_Injured__c == null ? 'N/A' : currentClient.State_Injured__c;
        String ExposureMixedSprayedAppliedEtc = currentClient.Exposure_Mixed_Sprayed_Applied_etc__c == null ? 'N/A' : currentClient.Exposure_Mixed_Sprayed_Applied_etc__c;
        String HowLongDidEachApplicationTake = currentClient.How_long_did_each_application_take__c == null ? 'N/A' : currentClient.How_long_did_each_application_take__c;
        String HowLongWasIPExposed = currentClient.How_long_was_IP_exposed__c == null ? 'N/A' : currentClient.How_long_was_IP_exposed__c;
        String DescribeEnvironmentWhereExposed = currentClient.Describe_environment_where_exposed__c == null ? 'N/A' : currentClient.Describe_environment_where_exposed__c;
        String TypeOfCropsGrownAtLocation = currentClient.Type_of_crops_grown_at_location__c == null ? 'N/A' : currentClient.Type_of_crops_grown_at_location__c;
        String IPGetPQOnSkinClothes = currentClient.IP_get_PQ_on_skin_clothes__c == null ? 'N/A' : currentClient.IP_get_PQ_on_skin_clothes__c;
        String DidIPInhaleTheProduct = currentClient.Did_IP_inhale_the_product__c == null ? 'N/A' : currentClient.Did_IP_inhale_the_product__c;
        String PersonallyPrepareHandleProduct = currentClient.Personally_prepare_handle_product__c == null ? 'N/A' : currentClient.Personally_prepare_handle_product__c;
        String SurfactantOrAdjuvantMixedWithPQ = currentClient.Surfactant_or_adjuvant_mixed_with_PQ__c == null ? 'N/A' : currentClient.Surfactant_or_adjuvant_mixed_with_PQ__c;
        String DidIPTransportTheProduct = currentClient.Did_IP_transport_the_product__c == null ? 'N/A' : currentClient.Did_IP_transport_the_product__c;
        String ProtectiveGearWornDuringExposure = currentClient.Protective_gear_worn_during_exposure__c == null ? 'N/A' : currentClient.Protective_gear_worn_during_exposure__c;
        String DoYouHaveAPesticideLicense = currentClient.Do_you_have_a_Pesticide_License__c == null ? 'N/A' : currentClient.Do_you_have_a_Pesticide_License__c;
        String YearsLicenseWasHeld = currentClient.Years_license_was_held__c == null ? 'N/A' : currentClient.Years_license_was_held__c;
        String WorkedForSomeoneWithAPesticideLice = currentClient.Worked_for_someone_with_a_pesticide_lice__c == null ? 'N/A' : currentClient.Worked_for_someone_with_a_pesticide_lice__c;
        String SupervisorIfYesName = currentClient.Supervisor_If_Yes_Name__c == null ? 'N/A' : currentClient.Supervisor_If_Yes_Name__c;
        String WillingToSignAffidavit = currentClient.Willing_to_sign_Affidavit__c == null ? 'N/A' : currentClient.Willing_to_sign_Affidavit__c;
        String DidIPPurchaseProduct = currentClient.Did_IP_purchase_product__c == null ? 'N/A' : currentClient.Did_IP_purchase_product__c;
        String WhereDidYouBuyProduct = currentClient.Where_did_you_buy_product__c == null ? 'N/A' : currentClient.Where_did_you_buy_product__c;
        String ProofOfPurchase = currentClient.Proof_Of_Purchase__c == null ? 'N/A' : currentClient.Proof_Of_Purchase__c;
        String HaveBottlesOrContainers = currentClient.Have_bottles_or_containers__c == null ? 'N/A' : currentClient.Have_bottles_or_containers__c;
        String WhenDidYouKnowCausesCancer = currentClient.When_did_you_know_causes_cancer__c == null ? 'N/A' : currentClient.When_did_you_know_causes_cancer__c;
        String Smoker = currentClient.Smoker__c == null ? 'N/A' : currentClient.Smoker__c;
        String TobaccoUseStartDate = currentClient.Tobacco_use_start_date__c == null ? 'N/A' : currentClient.Tobacco_use_start_date__c;
        String TobaccoUseEndDate = currentClient.Tobacco_use_end_date__c == null ? 'N/A' : currentClient.Tobacco_use_end_date__c;
        String ServedInMilitary = currentClient.Served_in_Military__c == null ? 'N/A' : currentClient.Served_in_Military__c;
        String BranchOfService = currentClient.Branch_of_service__c == null ? 'N/A' : currentClient.Branch_of_service__c;
        String StationedAtWhichMilitaryBaseS = currentClient.Stationed_at_which_military_base_s__c == null ? 'N/A' : currentClient.Stationed_at_which_military_base_s__c;
        String StillEmployed = currentClient.Still_Employed__c == null ? 'N/A' : currentClient.Still_Employed__c;
        String NameOfCompany = currentClient.Name_of_Company__c == null ? 'N/A' : currentClient.Name_of_Company__c;
        String HowLongWereYouEmployed = currentClient.How_long_were_you_employed__c == null ? 'N/A' : currentClient.How_long_were_you_employed__c;
        String DidYouHaveOrHadAnyOfTheFollowing = currentClient.Did_you_have_or_had_any_of_the_following__c == null ? 'N/A' : currentClient.Did_you_have_or_had_any_of_the_following__c;
        String InsuranceCompanyName = currentClient.Insurance_company_name__c == null ? 'N/A' : currentClient.Insurance_company_name__c;
        String NameOfMedicalProviderDoctor = currentClient.Name_of_Medical_Provider_Doctor__c == null ? 'N/A' : currentClient.Name_of_Medical_Provider_Doctor__c;
        String WhereDiagnosedName = currentClient.Where_diagnosed_name__c == null ? 'N/A' : currentClient.Where_diagnosed_name__c;
        String WhereDiagnosedAddress = currentClient.Where_diagnosed_address__c == null ? 'N/A' : currentClient.Where_diagnosed_address__c;
        String WhereDiagnosedPhone = currentClient.Where_diagnosed_phone__c == null ? 'N/A' : currentClient.Where_diagnosed_phone__c;
        String TreatmentDates = currentClient.Treatment_Date_s__c == null ? 'N/A' : currentClient.Treatment_Date_s__c;
        String HasADaTscanBeenPerformed = currentClient.Has_a_DaTscan_MRI_been_performed__c == null ? 'N/A' : currentClient.Has_a_DaTscan_MRI_been_performed__c;
        String NameOfDrWhoOrderedDiagnosticTest = currentClient.Name_of_Dr_who_ordered_diagnostic_test__c == null ? 'N/A' : currentClient.Name_of_Dr_who_ordered_diagnostic_test__c;
        String DiagnosticTestFacility = currentClient.Diagnostic_test_facility__c == null ? 'N/A' : currentClient.Diagnostic_test_facility__c;
        String DateOfDiagnosticTest = String.valueOf(currentClient.Date_of_diagnostic_test__c) == null ? 'N/A' : String.valueOf(currentClient.Date_of_diagnostic_test__c);
        String NeurologistDisorderSpecialistContact = currentClient.Neurologist_disorder_specialist_contact__c == null ? 'N/A' : currentClient.Neurologist_disorder_specialist_contact__c;
        String NeurologistTreatmentDates = currentClient.Neurologist_treatment_date_s__c == null ? 'N/A' : currentClient.Neurologist_treatment_date_s__c;
        String WhereTreatedName = currentClient.Where_treated_name__c == null ? 'N/A' : currentClient.Where_treated_name__c;
        String WhereTreatedAddress = currentClient.Where_treated_address__c == null ? 'N/A' : currentClient.Where_treated_address__c;
        String WhereTreatedPhone = currentClient.Where_treated_phone__c == null ? 'N/A' : currentClient.Where_treated_phone__c;
        String TypeOfTreatmentReceived = currentClient.Type_of_treatment_received__c == null ? 'N/A' : currentClient.Type_of_treatment_received__c;
        String SecondaryTreatmentDates = currentClient.Secondary_treatment_date__c == null ? 'N/A' : currentClient.Secondary_treatment_date__c;
        String Diagnosis = currentClient.Diagnosis__c == null ? 'N/A' : currentClient.Diagnosis__c;
        String DateDiagnosedInjuryDate = String.valueOf(currentClient.Date_Diagnosed_Injury_Date__c) == null ? 'N/A' : String.valueOf(currentClient.Date_Diagnosed_Injury_Date__c);
        String Medication = currentClient.Medication__c == null ? 'N/A' : currentClient.Medication__c;
        String TypeOfProof = currentClient.Type_of_proof__c == null ? 'N/A' : currentClient.Type_of_proof__c;
        String MedicationDateRange = currentClient.Medication_date_range__c == null ? 'N/A' : currentClient.Medication_date_range__c;
        String PharmacyName = currentClient.Pharmacy_Name__c == null ? 'N/A' : currentClient.Pharmacy_Name__c;
        String PharmacyAddressStreet = currentClient.Pharmacy_Address_Street__c == null ? 'N/A' : currentClient.Pharmacy_Address_Street__c;
        String PharmacyAddressCity = currentClient.Pharmacy_Address_City__c == null ? 'N/A' : currentClient.Pharmacy_Address_City__c;
        String PharmacyAddressState = currentClient.Pharmacy_Address_State__c == null ? 'N/A' : currentClient.Pharmacy_Address_State__c;
        String PharmacyAddressZip = currentClient.Pharmacy_Address_Zip__c == null ? 'N/A' : currentClient.Pharmacy_Address_Zip__c;
        String PharmacyPhone = currentClient.Pharmacy_Phone__c == null ? 'N/A' : currentClient.Pharmacy_Phone__c;
        String Notes = currentClient.Notes__c == null ? 'N/A' : currentClient.Notes__c;
        String AgeAtSignup = String.valueOf(currentClient.Age_at_Signup__c) == null ? 'N/A' : String.valueOf(currentClient.Age_at_Signup__c);
        String AgeAtDiagnosis = String.valueOf(currentClient.Age_at_Diagnosis__c) == null ? 'N/A' : String.valueOf(currentClient.Age_at_Diagnosis__c);
        String NameOfDoctorWhoTreatedIP = currentClient.Name_of_doctor_who_treated_IP__c == null ? 'N/A' : currentClient.Name_of_doctor_who_treated_IP__c;
        String HowWereYouExposed = currentClient.How_were_you_exposed__c == null ? 'N/A' : currentClient.How_were_you_exposed__c;
        String WhatWasThePurposeOfTheProductUsed = currentClient.What_was_the_purpose_of_the_product_used__c == null ? 'N/A' : currentClient.What_was_the_purpose_of_the_product_used__c;

        Map<String, Object> jsonBody = new Map<String, Object>();
        jsonBody.put('Name', Name);
        jsonBody.put('fName', fName);
        jsonBody.put('lName', lName);
        jsonBody.put('Phone', Phone);
        // jsonBody.put('AlternateName', AlternateName); -- removed field
        jsonBody.put('Gender', Gender);
        jsonBody.put('BirthDate', BirthDate);
        // jsonBody.put('SocialSecurity', SocialSecurity); -- removed field
        jsonBody.put('Mobile', Mobile);
        jsonBody.put('Email', Email);
        jsonBody.put('Street', Street);
        jsonBody.put('City', City);
        jsonBody.put('State', State);
        jsonBody.put('ZipCode', ZipCode);
        jsonBody.put('BestContactTime', BestContactTime);
        jsonBody.put('BestContactMethod', BestContactMethod);
        jsonBody.put('EmergencyContactName', EmergencyContactName);
        jsonBody.put('EmergencyContactPhone', EmergencyContactPhone);
        jsonBody.put('EmergencyContactRelationship', EmergencyContactRelationship);
        // jsonBody.put('DiscussClaimHxWithEmergencyContact', DiscussClaimHxWithEmergencyContact); -- removed field
        jsonBody.put('CallingForYourselfOrSomeoneElse', CallingForYourselfOrSomeoneElse);
        jsonBody.put('NameOfClaimantIfCallingForSomeone', NameOfClaimantIfCallingForSomeone);
        jsonBody.put('RelationshipToThatPerson', RelationshipToThatPerson);
        jsonBody.put('RelationshipToTheDeceased', RelationshipToTheDeceased);
        jsonBody.put('Deceased', Deceased);
        jsonBody.put('DeceasedState', DeceasedState);
        jsonBody.put('DateDeceased', DateDeceased);
        jsonBody.put('CopyOfDeathCertificate', CopyOfDeathCertificate);
        jsonBody.put('CauseOfDeath', CauseOfDeath);
        jsonBody.put('AppointedByCourtAsIPsRep', AppointedByCourtAsIPsRep);
        jsonBody.put('CopyOfCourtDocsAppointingYourRep', CopyOfCourtDocsAppointingYourRep);
        // jsonBody.put('HowDidYouKnowCausesCancer', HowDidYouKnowCausesCancer); -- removed field
        jsonBody.put('ProductType', ProductType);
        jsonBody.put('UsageType', UsageType);
        jsonBody.put('When1stExposedUsed', When1stExposedUsed);
        jsonBody.put('WhenLastExposedUsed', WhenLastExposedUsed);
        jsonBody.put('HowManyTimesPerYearUsed', TotalNumberOfDaysUsed);
        jsonBody.put('TotalNumberOfDaysUsed', TotalNumberOfDaysUsed);
        // jsonBody.put('WhereDidIPLiveWhenExposed', WhereDidIPLiveWhenExposed); -- removed field
        jsonBody.put('NameOfFarm', NameOfFarm);
        jsonBody.put('FarmTypeAndAddress', FarmTypeAndAddress);
        jsonBody.put('HowLongDidTheyLiveWorkOnTheFarm', HowLongDidTheyLiveWorkOnTheFarm);
        jsonBody.put('StateInjured', StateInjured);
        jsonBody.put('ExposureMixedSprayedAppliedEtc', ExposureMixedSprayedAppliedEtc);
        jsonBody.put('HowLongDidEachApplicationTake', HowLongDidEachApplicationTake);
        jsonBody.put('HowLongWasIPExposed', HowLongWasIPExposed);
        // jsonBody.put('DescribeEnvironmentWhereExposed', DescribeEnvironmentWhereExposed); -- removed field
        // jsonBody.put('TypeOfCropsGrownAtLocation', TypeOfCropsGrownAtLocation); -- removed field
        // jsonBody.put('IPGetPQOnSkinClothes', IPGetPQOnSkinClothes); -- removed field
        // jsonBody.put('DidIPInhaleTheProduct', DidIPInhaleTheProduct); -- removed field
        jsonBody.put('PersonallyPrepareHandleProduct', PersonallyPrepareHandleProduct);
        // jsonBody.put('SurfactantOrAdjuvantMixedWithPQ', SurfactantOrAdjuvantMixedWithPQ); -- removed field
        // jsonBody.put('DidIPTransportTheProduct', DidIPTransportTheProduct); -- removed field
        // jsonBody.put('ProtectiveGearWornDuringExposure', ProtectiveGearWornDuringExposure); -- removed field
        jsonBody.put('DoYouHaveAPesticideLicense', DoYouHaveAPesticideLicense);
        jsonBody.put('YearsLicenseWasHeld', YearsLicenseWasHeld);
        jsonBody.put('WorkedForSomeoneWithAPesticideLice', WorkedForSomeoneWithAPesticideLice);
        jsonBody.put('SupervisorIfYesName', SupervisorIfYesName);
        jsonBody.put('WillingToSignAffidavit', WillingToSignAffidavit);
        // jsonBody.put('DidIPPurchaseProduct', DidIPPurchaseProduct); -- removed field
        // jsonBody.put('WhereDidYouBuyProduct', WhereDidYouBuyProduct); -- removed field
        // jsonBody.put('ProofOfPurchase', ProofOfPurchase); -- removed field
        // jsonBody.put('HaveBottlesOrContainers', HaveBottlesOrContainers); -- removed field
        // jsonBody.put('WhenDidYouKnowCausesCancer', WhenDidYouKnowCausesCancer); -- removed field
        // jsonBody.put('HowDidYouKnowCausesCancer', HowDidYouKnowCausesCancer);
        // jsonBody.put('Smoker', Smoker); -- removed field
        // jsonBody.put('TobaccoUseStartDate', TobaccoUseStartDate); -- removed field
        // jsonBody.put('TobaccoUseEndDate', TobaccoUseEndDate); -- removed field
        // jsonBody.put('ServedInMilitary', ServedInMilitary); -- removed field
        // jsonBody.put('BranchOfService', BranchOfService); -- removed field
        // jsonBody.put('StationedAtWhichMilitaryBaseS', StationedAtWhichMilitaryBaseS); -- removed field
        // jsonBody.put('StillEmployed', StillEmployed); -- removed field
        // jsonBody.put('NameOfCompany', NameOfCompany); -- removed field
        // jsonBody.put('HowLongWereYouEmployed', HowLongWereYouEmployed); -- removed field
        // jsonBody.put('DidYouHaveOrHadAnyOfTheFollowing', DidYouHaveOrHadAnyOfTheFollowing); -- removed field
        // jsonBody.put('InsuranceCompanyName', InsuranceCompanyName); -- removed field
        jsonBody.put('NameOfMedicalProviderDoctor', NameOfMedicalProviderDoctor);
        jsonBody.put('WhereDiagnosedName', WhereDiagnosedName);
        jsonBody.put('WhereDiagnosedAddress', WhereDiagnosedAddress);
        jsonBody.put('WhereDiagnosedPhone', WhereDiagnosedPhone);
        jsonBody.put('TreatmentDates', TreatmentDates);
        // jsonBody.put('HasADaTscanBeenPerformed', HasADaTscanBeenPerformed); -- removed field
        // jsonBody.put('NameOfDrWhoOrderedDiagnosticTest', NameOfDrWhoOrderedDiagnosticTest); -- removed field
        // jsonBody.put('DiagnosticTestFacility', DiagnosticTestFacility); -- removed field
        // jsonBody.put('DateOfDiagnosticTest', DateOfDiagnosticTest); -- removed field
        // jsonBody.put('NeurologistDisorderSpecialistContact', NeurologistDisorderSpecialistContact); -- removed field
        // jsonBody.put('NeurologistTreatmentDates', NeurologistTreatmentDates); -- removed field
        jsonBody.put('WhereTreatedName', WhereTreatedName);
        jsonBody.put('WhereTreatedAddress', WhereTreatedAddress);
        jsonBody.put('WhereTreatedPhone', WhereTreatedPhone);
        jsonBody.put('TypeOfTreatmentReceived', TypeOfTreatmentReceived);
        // jsonBody.put('SecondaryTreatmentDates', SecondaryTreatmentDates); -- removed field
        jsonBody.put('Diagnosis', Diagnosis);
        if(Diagnosis == 'Parkinson\'s Disease'){
            jsonBody.put('DiagnosedWithParkinsons', 'Yes');
        }
        else{
            jsonBody.put('DiagnosedWithParkinsons', 'No');
        }
        jsonBody.put('DateDiagnosedInjuryDate', DateDiagnosedInjuryDate);
        jsonBody.put('Medication', Medication);
        jsonBody.put('TypeOfProof', TypeOfProof);
        jsonBody.put('MedicationDateRange', MedicationDateRange);
        jsonBody.put('PharmacyName', PharmacyName);
        jsonBody.put('PharmacyAddressStreet', PharmacyAddressStreet);
        jsonBody.put('PharmacyAddressCity', PharmacyAddressCity);
        jsonBody.put('PharmacyAddressState', PharmacyAddressState);
        jsonBody.put('PharmacyAddressZip', PharmacyAddressZip);
        jsonBody.put('PharmacyPhone', PharmacyPhone);
        jsonBody.put('Notes', Notes);
        jsonBody.put('AgeAtSignup', AgeAtSignup);
        jsonBody.put('AgeAtDiagnosis', AgeAtDiagnosis);
        jsonBody.put('NameOfDoctorWhoTreatedIP', NameOfDoctorWhoTreatedIP);
        jsonBody.put('HowWereYouExposed', HowWereYouExposed);
        jsonBody.put('WhatWasThePurposeOfTheProductUsed', WhatWasThePurposeOfTheProductUsed);

        String jsonBodyString = JSON.serialize(jsonBody);
        System.debug('jsonBodyString: ' + jsonBodyString);

        try{
            String endpoint = 'https://hooks.zapier.com/hooks/catch/3977086/2o6zg15/';
            Map<String,String> pHeader = new Map<String,String>();
            ApiCaller.ApiResponse getApiCall=ApiCaller.apiCall(endpoint,'POST',jsonBodyString,pHeader);
            apiLogs.add(getApiCall.apiLog);
            insert apiLogs;
            Map<String,Object> responseMap = (Map<String,Object>)JSON.deserializeUntyped(getApiCall.responseBody);

            if(getApiCall.statusCode == 200){
                currentClient.Salesforce_Response__c = responseMap.get('status') + ': ' + responseMap.get('id');
                update currentClient;
            }
            else{
                currentClient.Salesforce_Response__c = 'Contact IT: ' + getApiCall.responseBody;
                update currentClient;
            }
        }
        catch(Exception e){
            System.debug('Exception: ' + e.getMessage());
            return 'Contact IT: ' + e.getMessage();
        }
        return currentClient.Salesforce_Response__c;
    }
}