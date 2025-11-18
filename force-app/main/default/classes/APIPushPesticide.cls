public class APIPushPesticide {
    
    @invocableMethod(label='Adwire_Send')
    public static void adwireSend(List<Id> clientId)
    {
        if(System.IsBatch() == false && System.isFuture() == false)
        { 
            // make your future call here 
            adwireSendFuture(clientId);
        }
    }
    @Future(callout=true)
    public static void adwireSendFuture(List<Id> clientId)
    {
        try
        {
            Id currentId=clientId[0];
            System.debug(currentId);
            String result = adwireSendRelay(currentId);
            
            List<String> email = new List<String>{Label.Adwire_Failure_Email};
                
                boolean queryFailure = true;
            String queryFailureReason = '';
            
            if(result==null)
            {
                System.debug('error bad response');
                queryFailure = true;
                queryFailureReason = 'Error: Bad Response.';
            }
            else if(result!='success')
            {
                System.debug('did not get success from zoho');
                queryFailure = true;
                queryFailureReason = 'Error: Missing Success Code.';
            }
            else if(!result.contains('success'))
            {
                System.debug('some error from our function: adwireSendRelay');
                queryFailure = true;
                queryFailureReason = 'Error: Call to Custom Function not sucess.';
            }
            else if(result=='success')
            {
                System.debug('successful function call');
                queryFailure = false;
                queryFailureReason = 'success.';
            }
            else
            {
                System.debug('unknown failure');
                queryFailure = true;
                queryFailureReason = 'Unknown Error.';
            }
            
            if(queryFailure)
            {
                string emailBody = 'AdwireAPIPush ' + '<br>Contact Record ID:' + currentId + '<br>' + queryFailureReason;
                string subject = 'AdwireAPIPush ' + 'Failure' + currentId;
                Email_Logger.LogError(subject,emailBody,email);
            }
            else
            {
                system.debug('success - end');
            }
        }
        catch(exception e)
        { 
            
            List<String> errorEmails=new List<String>();
            errorEmails.add('exception@logicmount.com');
            errorEmails.add('hasan.ahmed@logicmount.com');
            Email_Logger.LogError('Error in AdwireAPIPush - adwireSend','Message: '+e.getMessage()+'<br/>StackTrace: '+e.getStackTraceString(),errorEmails);  
        }
    }
    
    public static String adwireSendRelay(Id clientId)
    {
        list<Api_Log__c> apiLogs=new List<Api_Log__c>();
        List<ContentDocumentLink> contentDocumentList= [SELECT ContentDocumentId,Id,LinkedEntityId FROM ContentDocumentLink WHERE LinkedEntityId = :clientId];
        
        System.debug(contentDocumentList);
        
        List<Id> allIds = new List<Id>();
        
        for(ContentDocumentLink cdl:contentDocumentList)
        {
            Id currentId;
            currentId = cdl.ContentDocumentId;
            allIds.add(currentId);
        }
        
        
        List<ContentVersion> retainerList = [SELECT Id,Title,VersionData,FileType,ContentSize FROM ContentVersion WHERE ContentDocumentId IN :allIds AND (Title Like '%Retainer%' OR Title Like '%retainer%') ];
        
        System.debug(retainerList);
        
        if(retainerList.size()==0)
        {
            String error = 'Error: No retainer found for Client Record ID:' + clientId;
            return error;
        }
        else
        {
            
            ContentVersion retainerVersion = retainerList[0];
            
            String retainerFileName = retainerVersion.Title;
            String retainerFileType = retainerVersion.FileType;
            Integer retainerFileSize = retainerVersion.ContentSize;
            
            Datetime retainerFileSignedTime = Datetime.now();
            Blob retainerFileContent = retainerVersion.VersionData;
            String retainerFileContent64 = EncodingUtil.base64Encode(retainerFileContent);
            
            System.debug(retainerVersion.Id);
            System.debug('File Name : ' + retainerFileName);
            System.debug('File Type : ' + retainerFileType);
            System.debug('File Size : ' + retainerFileSize);
            System.debug('File Content : ' + retainerFileContent);
            
            
            List<ContentVersion> intakeAppList = [SELECT Id,Title,VersionData,FileType,ContentSize FROM ContentVersion WHERE ContentDocumentId IN :allIds AND (Title Like '%Intake%' OR Title Like '%intake%') ORDER BY ContentVersion.CreatedDate DESC];
            
            String intakeFileContent64;
            
            if(intakeAppList.size()==0)
            {
                System.debug('No IntakeApp found for Contact Record ID: ' + clientId);
            }
            else
            {
                ContentVersion intakeVersion = intakeAppList[0];
                
                String intakeFileName = intakeVersion.Title;
                String intakeFileType = intakeVersion.FileType;
                Integer intakeFileSize = intakeVersion.ContentSize;
                
                Datetime intakeFileSignedTime = Datetime.now();
                Blob intakeFileContent = intakeVersion.VersionData;
                intakeFileContent64 = EncodingUtil.base64Encode(intakeFileContent);
                
                System.debug(intakeVersion.Id);
                System.debug('File Name : ' + intakeFileName);
                System.debug('File Type : ' + intakeFileType);
                System.debug('File Size : ' + intakeFileSize);
                System.debug('File Content : ' + intakeFileContent);
            }
            
            Client__c currentClient = [Select
                                       Name,
                                       Phone__c,
                                       Email__c,
                                       Street__c,
                                       City__c,
                                       State__c,
                                       Zip_Code__c,
                                       Birth_Date__c,
                                       Social_Security__c,
                                       Notes__c,
                                       Exposure_Mixed_Sprayed_Applied_etc__c,
                                       Pesticide_Type__c,
                                       Do_you_have_a_Pesticide_License__c,
                                       Worked_for_someone_with_a_pesticide_lice__c,
                                       Live_or_Work_on_a_farm_Pesticide_used__c,
                                       Licensed_Applicator_Name_License_info__c,
                                       Role_Employee_Farmer_Contractor_etc__c,
                                       How_long_did_they_live_work_on_the_farm__c,
                                       Supervisor_If_Yes_Name__c,
                                       // Sep 8 update: deleted Who_supplied_or_purchased_the_Pesticide__c to clear fields in client
                                       // Who_supplied_or_purchased_the_Pesticide__c,
                                       Name_of_Farm__c,
                                       Type_of_crops_grown_at_location__c,
                                       Farm_Type_and_Address__c,
                                       
                                       // Sep 8 update: deleted How_were_you_exposed_to_Pesticide__c to clear fields in client
                                       // How_were_you_exposed_to_Pesticide__c,
                                       // Sep 8 update: deleted What_was_purpose_of_Pesticide_use__c to clear fields in client
                                       // What_was_purpose_of_Pesticide_use__c,
                                       // Sep 8 update: deleted What_was_purpose_of_Pesticide_use__c to clear fields in client
                                       // How_often_did_you_use_Pesticide__c,
                                       When_1st_exposed_used__c,
                                       When_last_exposed_used__c,
                                       Usage_Type__c,
                                       Symptoms_Start_Date__c,
                                       Type_of_Injury__c,
                                       Type_of_Cancer_with_Pesticides__c,
                                       Date_Diagnosed_Injury_Date__c,
                                       Where_diagnosed_name__c,
                                       Where_diagnosed_address__c,
                                       Where_diagnosed_phone__c,
                                       Years_of_Remission_if_any__c,
                                       Have_you_had_a_cancer_recurrence__c,
                                       Type_of_treatment_received__c,
                                       Treatment_Pesticide__c,
                                       Treatment_Date_s__c,
                                       Where_treated_name__c,
                                       Where_treated_address__c,
                                       Where_treated_phone__c,
                                       // Sep 8 update: deleted When_Did_You_Find_Out_Pesticide_Causes__cto clear fields in client
                                       // When_Did_You_Find_Out_Pesticide_Causes__c,
                                       Qualifier_Recording__c
                                       from Client__c where id=:clientId];
            
            Map<String,String> fieldMap = new  Map<String,String>();
            
            String lName,fName;
            Integer whiteSpaces = currentClient.Name.countMatches(' ');
            if(whiteSpaces==0)
            {
                fName = null;
                lName = currentClient.Name;
                System.debug('LastName is : ' + lName);
            }
            else if(whiteSpaces>=1)
            {
                List<String> fullName = currentClient.Name.split(' ');
                fName = fullName.get(0);
                System.debug('First Name is : ' + fName);
                lName = fullName.get(whiteSpaces);
                System.debug('Last Name is : ' + lName);
            }else
            {
                System.debug('In else');
            }
            
            String attachmentFileName1 = lName + '_' + fName + ' - Retainer Medical Authorization.pdf';
            String attachmentFileName2 = lName + '_' + fName + ' - Intake.pdf';
            
            String option = 'com_submit&istest=1';
            String location = '6154';
            String firstname=fName==Null?'firstname':fName;
            String lastname=lName==Null?'lastname':lName;
            String dayphone=currentClient.Phone__c==Null?'0000000000':currentClient.Phone__c;
            String evephone='0000000000';
            String email=currentClient.Email__c==Null?'noemail@noemail.com':currentClient.Email__c;
            String street=currentClient.Street__c==Null?'N/A':currentClient.Street__c;
            String city=currentClient.City__c==Null?'N/A':currentClient.City__c;
            String state=currentClient.State__c==Null?'LA':currentClient.State__c;
            String zip=currentClient.Zip_Code__c==Null?'00000':currentClient.Zip_Code__c;
            String dateofbirth=currentClient.Birth_Date__c==Null?'01/01/1901':currentClient.Birth_Date__c;
            String socialSecurity=currentClient.Social_Security__c==Null?'0000':currentClient.Social_Security__c;
            String consent='yes';
            
            
            String exposureMixSprayApplied = currentClient.Exposure_Mixed_Sprayed_Applied_etc__c==Null?'N/A':currentClient.Exposure_Mixed_Sprayed_Applied_etc__c;               
            String pesticideType = currentClient.Pesticide_Type__c==Null?'N/A':currentClient.Pesticide_Type__c;                                                                 
            String doYouHaveLicense = currentClient.Do_you_have_a_Pesticide_License__c==Null?'N/A':currentClient.Do_you_have_a_Pesticide_License__c;                            
            String workedForSomeoneWLicense = currentClient.Worked_for_someone_with_a_pesticide_lice__c==Null?'N/A':currentClient.Worked_for_someone_with_a_pesticide_lice__c;  
            String liveOrWorkOnFarmPesticide = currentClient.Live_or_Work_on_a_farm_Pesticide_used__c==Null?'N/A':currentClient.Live_or_Work_on_a_farm_Pesticide_used__c;                                     
            String licenseApplicatorInfo = currentClient.Licensed_Applicator_Name_License_info__c==Null?'N/A':currentClient.Licensed_Applicator_Name_License_info__c;           
            String roleEmployeeFarmerContractor = currentClient.Role_Employee_Farmer_Contractor_etc__c==Null?'N/A':currentClient.Role_Employee_Farmer_Contractor_etc__c;        
            String timeLivingOnFarm= currentClient.How_long_did_they_live_work_on_the_farm__c==Null?'N/A':currentClient.How_long_did_they_live_work_on_the_farm__c;          
            String supervisorName = currentClient.Supervisor_If_Yes_Name__c==Null?'N/A':currentClient.Supervisor_If_Yes_Name__c;  
            // Sep 8 update: deleted Who_supplied_or_purchased_the_Pesticide__c to clear fields in client
            // String whoPurchasedThePesticide = currentClient.Who_supplied_or_purchased_the_Pesticide__c==Null?'N/A':currentClient.Who_supplied_or_purchased_the_Pesticide__c; 
            String nameOfFarmPesti = currentClient.Name_of_Farm__c==Null?'N/A':currentClient.Name_of_Farm__c;                                                                
            String typeOfCropsGrownAtLocation = currentClient.Type_of_crops_grown_at_location__c==Null?'N/A':currentClient.Type_of_crops_grown_at_location__c;               
            String farmTypeAndAddress = currentClient.Farm_Type_and_Address__c==Null?'N/A':currentClient.Farm_Type_and_Address__c;     
            // Sep 8 update: deleted How_were_you_exposed_to_Pesticide__c to clear fields in client
            //String howWereYouExposedToPesticide = currentClient.How_were_you_exposed_to_Pesticide__c==Null?'N/A':currentClient.How_were_you_exposed_to_Pesticide__c;
            // Sep 8 update: deleted What_was_purpose_of_Pesticide_use__c to clear fields in client
            // String whatWasPurposeOfPesticide = currentClient.What_was_purpose_of_Pesticide_use__c==Null?'N/A':currentClient.What_was_purpose_of_Pesticide_use__c;
            // Sep 8 update: deleted How_often_did_you_use_Pesticide__c to clear fields in client            
            // String howOftenDidYouUsePesticide = currentClient.How_often_did_you_use_Pesticide__c==Null?'N/A':currentClient.How_often_did_you_use_Pesticide__c;               
            String when1stExposedUsed = currentClient.When_1st_exposed_used__c==Null?'N/A':currentClient.When_1st_exposed_used__c;                                           
            String whenLastExposedUsed = currentClient.When_last_exposed_used__c==Null?'N/A':currentClient.When_last_exposed_used__c;                                        
            String usageTypePesticide = currentClient.Usage_Type__c==Null?'N/A':currentClient.Usage_Type__c;                                                                 
            String symptomsStartDate = currentClient.Symptoms_Start_Date__c==Null?'N/A':currentClient.Symptoms_Start_Date__c;                                                
            String typeOfInjurePesticide = currentClient.Type_of_Injury__c==Null?'N/A':currentClient.Type_of_Injury__c;                                                      
            String typeOfCancerPesti = currentClient.Type_of_Cancer_with_Pesticides__c==Null?'N/A':currentClient.Type_of_Cancer_with_Pesticides__c;                          
            String dateDiagnosedInjuredDatePesti = currentClient.Date_Diagnosed_Injury_Date__c==Null?'N/A':currentClient.Date_Diagnosed_Injury_Date__c;                      
            String clientWhereDiagnosedNamePesti = currentClient.Where_diagnosed_name__c==Null?'N/A':currentClient.Where_diagnosed_name__c;                                  
            String whereDiagnosedAddressPesti = currentClient.Where_diagnosed_address__c==Null?'N/A':currentClient.Where_diagnosed_address__c;                               
            String whereDiagnosedPhonePesti = currentClient.Where_diagnosed_phone__c==Null?'N/A':currentClient.Where_diagnosed_phone__c;                                     
            String yearsOfRemissionPesti = currentClient.Years_of_Remission_if_any__c==Null?'N/A':currentClient.Years_of_Remission_if_any__c;                                
            String haveYouHadCancerPesti = currentClient.Have_you_had_a_cancer_recurrence__c==Null?'N/A':currentClient.Have_you_had_a_cancer_recurrence__c;                  
            String typeOfTreatmentPesti = currentClient.Type_of_treatment_received__c==Null?'N/A':currentClient.Type_of_treatment_received__c;                               
            String treatmentPesti = currentClient.Treatment_Pesticide__c==Null?'N/A':currentClient.Treatment_Pesticide__c;                                                   
            String treatmentDatePesti = currentClient.Treatment_Date_s__c==Null?'N/A':currentClient.Treatment_Date_s__c;                                                     
            String treatedNamePesti = currentClient.Where_treated_name__c==Null?'N/A':currentClient.Where_treated_name__c;                                                   
            String treatedAddressPesti = currentClient.Where_treated_address__c==Null?'N/A':currentClient.Where_treated_address__c;                                          
            String treatedPhonePesti = currentClient.Where_treated_phone__c==Null?'N/A':currentClient.Where_treated_phone__c;   
			// Sep 8 update: deleted When_Did_You_Find_Out_Pesticide_Causes__cto clear fields in client
            // String dateOnPesticideEffects = currentClient.When_Did_You_Find_Out_Pesticide_Causes__c==Null?'N/A':currentClient.When_Did_You_Find_Out_Pesticide_Causes__c;     
            String qualifierRecordingPesti = currentClient.Qualifier_Recording__c==Null?'N/A':currentClient.Qualifier_Recording__c;                                          
            String NOTES=currentClient.Notes__c==Null?'N/A':currentClient.Notes__c;
            
            
            
            String typ='Web';
            String source='783';
            String responseType='Text';
            String filename1=attachmentFileName1;
            String filecontent1=retainerFileContent64;
            
            String insideBody =
                '{' +
                'Have you mixed, sprayed, transferred, or worked in a manufacturing where pesticides were used?;'+exposureMixSprayApplied+
                'Pesticide exposed to:'+pesticideType+
                'Do you or a loved one have pesticide license?' +doYouHaveLicense+
                'Worked for someone with pesticide license?' +workedForSomeoneWLicense+
                'Have you lived or worked on a farm where a pesticide was used?' +liveOrWorkOnFarmPesticide+
                'Was the pesticide appplied by a licensed applicator, if yes, please provide name and applicator license information:' +licenseApplicatorInfo+
                'Role?:' +roleEmployeeFarmerContractor+
                'How long did you live or work on the farm?:' +timeLivingOnFarm+
                'Did you have a supervisor? If yes, name?:' +supervisorName+
                
                 // Sep 8 update: deleted When_Did_You_Find_Out_Pesticide_Causes__cto clear fields in client
                 // 'Who supplied or purchased the pesticide you were exposed to?' +whoPurchasedThePesticide+
                 
                'Name of farm:' +nameOfFarmPesti+
                'Crops grown at time worked at this location:' +typeOfCropsGrownAtLocation+
                'Farm address:' +farmTypeAndAddress+
                
                 // Sep 8 update: deleted howWereYouExposedToPesticide to clear fields in client
                 // 'How were you exposed to the pesticide?:' +howWereYouExposedToPesticide+                
                 // Sep 8 update: deleted What_was_purpose_of_Pesticide_use__c to clear fields in client
                 // 'What was the purpose of pesticide use/application?:' +whatWasPurposeOfPesticide+
                 // Sep 8 update: deleted How_often_did_you_use_Pesticide__c to clear fields in client   
                 // 'How often were you exposed to the pesticide?:' +howOftenDidYouUsePesticide+
                 
                'when first exposed:' +when1stExposedUsed+
                'When last exposed:' +whenLastExposedUsed+
                'Usage type:' +usageTypePesticide+
                'Symptom start date:' +symptomsStartDate+
                'Type of injury/symptoms:' +typeOfInjurePesticide+
                'Type of disease/cancer diagnosed with?:' +typeOfCancerPesti+
                'Date diagnosed:' +dateDiagnosedInjuredDatePesti+
                'Where diagnosed name:' +clientWhereDiagnosedNamePesti+
                'Where diagnosed address:' +whereDiagnosedAddressPesti+
                'Where diagnosed phone:' +whereDiagnosedPhonePesti+
                'Years of remission, if any:' +yearsOfRemissionPesti+
                'Have you had a recurrence?:' +haveYouHadCancerPesti+
                'Did you undergo any of the following treatments?:' +typeOfTreatmentPesti+
                'Treatment:' +treatmentPesti+
                'Treatment date:' +treatmentDatePesti+
                'Name of treatment facility:' +treatedNamePesti+
                'Address of treatment facility:' +treatedAddressPesti+
                'Phone number of treatment facility:' +treatedPhonePesti+
                
                 // Sep 8 update: deleted When_Did_You_Find_Out_Pesticide_Causes__cto clear fields in client
                 // 'Exposure causation knowledge:' +dateOnPesticideEffects+
                 
                'Call recording link:' +qualifierRecordingPesti+
                'NOTES: '+ NOTES +
                '}';
            
            insideBody = insideBody.escapeJava();
            
            String apibody = '&location='+EncodingUtil.urlEncode(location,'UTF-8')+'&firstname='+EncodingUtil.urlEncode(firstname,'UTF-8')+'&lastname='+
                EncodingUtil.urlEncode(lastname,'UTF-8')+'&dayphone='+EncodingUtil.urlEncode(dayphone,'UTF-8')
                +'&evephone'+EncodingUtil.urlEncode(evephone,'UTF-8')+'&email='+EncodingUtil.urlEncode(email,'UTF-8')+'&street='+
                EncodingUtil.urlEncode(street,'UTF-8')+'&city='+EncodingUtil.urlEncode(city,'UTF-8')+'&state='+EncodingUtil.urlEncode(state,'UTF-8')+'&zip='+
                EncodingUtil.urlEncode(zip,'UTF-8')+'&dateofbirth='+EncodingUtil.urlEncode(dateofbirth,'UTF-8')+'&SocialSecurityNumber='+
                EncodingUtil.urlEncode(socialSecurity,'UTF-8')+'&consent='+EncodingUtil.urlEncode(consent,'UTF-8')+'&comments='+ EncodingUtil.urlEncode(insideBody,'UTF-8')
                +'&type='+EncodingUtil.urlEncode(typ,'UTF-8')+'&source='+EncodingUtil.urlEncode(source,'UTF-8') + 
                '&response_type='+EncodingUtil.urlEncode(responseType,'UTF-8')+'&filename1='+EncodingUtil.urlEncode(filename1,'UTF-8')+
                '&filecontent1='+EncodingUtil.urlEncode(filecontent1,'UTF-8');
            
            if(intakeAppList.size()!=0)
            {
                String filename2=attachmentFileName2;
                String filecontent2=intakeFileContent64;
                
                apibody = apibody + '&filename2='+EncodingUtil.urlEncode(filename2,'UTF-8')+'&filecontent2='+EncodingUtil.urlEncode(filecontent2,'UTF-8');
            }
            
            String apiURL = Label.AdwireApiUrl;
            
            Map<String,String> pHeader = new Map<String,String>();
            
            pHeader.put('content-type','application/x-www-form-urlencoded');
            
            ApiCaller.ApiResponse getApiCall=ApiCaller.apiCall(apiURL,'POST',apibody,pHeader);
            apiLogs.add(getApiCall.apiLog);
            System.debug(getApiCall);
            System.debug(getApiCall.responseBody);
            
            Integer maxSize = 131072;
            String apiResponseBody = getApiCall.responseBody;
            
            if(getApiCall.responseBody==null)
            {
                if(apiLogs.size()>0)
                {
                    insert apiLogs;
                }
                
                currentClient.Adwire_response__c = 'unknown error';
                update currentClient;
                String error = 'Error: Adwire API Error. Unknown Error. Contact Record ID: ' + currentClient.Id;
                return error;
            }
            else if(apiResponseBody.contains('Fail#'))
            {
                if(apiResponseBody.length()>maxSize)
                {
                    currentClient.Adwire_response__c = apiResponseBody.substring(0,maxSize);
                }
                else
                {
                    currentClient.Adwire_response__c = apiResponseBody;
                }
                
                if(apiLogs.size()>0)
                {
                    insert apiLogs;
                }
                
                update currentClient;
                String error = 'Error: Adwire API Error. Unknown Error. Contact Record ID: ' + currentClient.Id + ' Response ' + getApiCall.toString();
                return error;
            }
            else if(apiResponseBody.contains('Lead Received'))
            {
                if(apiResponseBody.length()>maxSize)
                {
                    currentClient.Adwire_response__c = apiResponseBody.substring(0,maxSize);
                }
                else
                {
                    currentClient.Adwire_response__c = apiResponseBody;
                }
                update currentClient;
                
                if(apiLogs.size()>0)
                {
                    insert apiLogs;
                }
                
                return 'success';
            }
            if(apiResponseBody.length()>maxSize)
            {
                currentClient.Adwire_response__c = apiResponseBody.substring(0,maxSize);
            }
            else
            {
                currentClient.Adwire_response__c = apiResponseBody;
            }
            update currentClient;
            
            if(apiLogs.size()>0)
            {
                insert apiLogs;
            }
            return 'success';   
        }
    }
}