public class AdwireAPIPushCPAP {
    
    @invocableMethod(label='Adwire_CPAP_Send')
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
                string emailBody = 'AdwireAPIPushCPAP ' + '<br>Contact Record ID:' + currentId + '<br>' + queryFailureReason;
                string subject = 'AdwireAPIPushCPAP ' + 'Failure' + currentId;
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
            errorEmails.add('anastasia.s@peeklogic.com');
            // errorEmails.add('exception@logicmount.com');
            // errorEmails.add('hasan.ahmed@logicmount.com');
            Email_Logger.LogError('Error in AdwireAPIPushCPAP - adwireSend','Message: '+e.getMessage()+'<br/>StackTrace: '+e.getStackTraceString(),errorEmails);  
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
                //System.debug('No IntakeApp found for Contact Record ID: ' + clientId);
                String error = 'Error: No intake found for Client Record ID:' + clientId + 'Please verify and try again';
                return error;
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
            
  // 6/29/2023: Commented POA section out because POA doc is part of retainer pdf         
            //Generates a list of existing POA docs
 /*           List<ContentVersion> POAAppList = [SELECT Id,Title,VersionData,FileType,ContentSize FROM ContentVersion WHERE ContentDocumentId IN :allIds AND (Title Like '%POA%' OR Title Like '%POA%') ];
            
            String POAFileContent64;
            
            if(POAAppList.size()==0)
            {
                //System.debug('No IntakeApp found for Contact Record ID: ' + clientId);
                String error = 'Error: No POA file found for Client Record ID:' + clientId + 'Please verify and try again';
                return error;
            }
            else
            {
                ContentVersion POAVersion = POAAppList[0];
                
                String POAFileName = POAVersion.Title;
                String POAFileType = POAVersion.FileType;
                Integer POAFileSize = POAVersion.ContentSize;
                
                Datetime POAFileSignedTime = Datetime.now();
                Blob POAFileContent = POAVersion.VersionData;
                POAFileContent64 = EncodingUtil.base64Encode(POAFileContent);
                
                System.debug(POAVersion.Id);
                System.debug('File Name : ' + POAFileName);
                System.debug('File Type : ' + POAFileType);
                System.debug('File Size : ' + POAFileSize);
                System.debug('File Content : ' + POAFileContent);
            }
            */
            
            List<Client__c> clients = new List<Client__c>([Select 
                    Name,
                    Phone__c,
                    Email__c,
                    Street__c,
                    City__c,
                    State__c,
                    Zip_Code__c,
                    Birth_Date__c,
                    Gender__c,
                    Best_Contact_Time__c,
                    Best_Contact_Method__c,
                    Emergency_contact_name__c,
                    Emergency_contact_phone__c,
                    Emergency_contact_relationship__c,
                    Calling_for_yourself_or_someone_else__c,
                    Name_of_Claimant_if_calling_for_someone__c,
                    Relationship_to_the_Deceased__c,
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
                    Type_of_cancer_diagnosed_with_injury__c,Discuss_claim_Hx_with_emergency_contact__c,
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
                    Pharmacy_Address_Zip__c,
                    Qualifier_Recording__c,
                    Notes__c 
                from Client__c where id=:clientId LIMIT 1]);

            Client__c currentClient = clients[0]; 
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
            String attachmentFileName2 = lName + '_' + fName + ' - POA.pdf';
            String attachmentFileName3 = lName + '_' + fName + ' - Intake.pdf';
            
            String location = '6228';
            String firstname=fName==Null?'firstname':fName;
            String lastname=lName==Null?'lastname':lName;
            String dayphone=currentClient.Phone__c==Null?'0000000000':currentClient.Phone__c;
            String email=currentClient.Email__c==Null?'noemail@noemail.com':currentClient.Email__c;
            String street=currentClient.Street__c==Null?'N/A':currentClient.Street__c;
            String city=currentClient.City__c==Null?'N/A':currentClient.City__c;
            String state=currentClient.State__c==Null?'LA':currentClient.State__c;
            String zip=currentClient.Zip_Code__c==Null?'00000':currentClient.Zip_Code__c;
            String consent='Yes';
            String otherfield10 = 'Yes';
            String otherfield11 = 'Yes';
            String otherfield12 = 'Yes';
            String otherfield13 = currentClient.Type_of_cancer_diagnosed_with_injury__c==Null?'':currentClient.Type_of_cancer_diagnosed_with_injury__c; //Type_of_cancer_diagnosed_with_injury__c
            
            //Contact information
            String dateofbirth=currentClient.Birth_Date__c==Null?'01/01/1901':currentClient.Birth_Date__c;
            String gender=currentClient.Gender__c==Null?'':currentClient.Gender__c;
            String bestContactTime=currentClient.Best_Contact_Time__c==Null?'':currentClient.Best_Contact_Time__c;
            String bestContactMethod=currentClient.Best_Contact_Method__c==Null?'':currentClient.Best_Contact_Method__c;
            String emergencyContactName=currentClient.Emergency_contact_name__c==Null?'':currentClient.Emergency_contact_name__c;
            String emergencyContactPhone=currentClient.Emergency_contact_phone__c==Null?'':currentClient.Emergency_contact_phone__c;
            String emergencyContactRelationship=currentClient.Emergency_contact_relationship__c==Null?'':currentClient.Emergency_contact_relationship__c;
            
            //Lead information
            String callingFor=currentClient.Calling_for_yourself_or_someone_else__c==Null?'':currentClient.Calling_for_yourself_or_someone_else__c;
            String nameOfClaimant=currentClient.Name_of_Claimant_if_calling_for_someone__c==Null?'':currentClient.Name_of_Claimant_if_calling_for_someone__c;
            String relationship=currentClient.Relationship_to_the_Deceased__c==Null?'':currentClient.Relationship_to_the_Deceased__c;
            String deceased=currentClient.Deceased__c==Null?'':currentClient.Deceased__c;
            String dateDeceased=currentClient.Date_Deceased__c==Null?'01/01/1901':currentClient.Date_Deceased__c;
            
            //Intake
            String stateDeceased=currentClient.Deceased_State__c==Null?'':currentClient.Deceased_State__c;
            String representingCPAP='No';
            String useCPAPorBiPAP=currentClient.Did_you_use_CPAP_BiPap_or_other__c==Null?'':currentClient.Did_you_use_CPAP_BiPap_or_other__c;
            String whyUsedVentilator=currentClient.Why_Used_Ventilator_CPAP__c==Null?'':currentClient.Why_Used_Ventilator_CPAP__c;
            String ventilatorType=currentClient.Ventilator_Type__c==Null?'':currentClient.Ventilator_Type__c;
            String recallLetter=currentClient.Recall_Letter__c==Null?'':currentClient.Recall_Letter__c;
            String prescriptionDevice=currentClient.Prescription_for_Device__c==Null?'':currentClient.Prescription_for_Device__c;
            String dateDiagnosed=currentClient.Date_Diagnosed_Injury_Date__c==Null?'01/01/1901':currentClient.Date_Diagnosed_Injury_Date__c;
            String datePurchased=String.valueOf(currentClient.Date_Purchased__c)==Null?'01/01/1901':String.valueOf(currentClient.Date_Purchased__c);
            String cityPurchased=currentClient.Purchasing_City__c==Null?'':currentClient.Purchasing_City__c;
            String statePurchased=currentClient.Purchasing_State__c==Null?'':currentClient.Purchasing_State__c;
            String when1stExposed=currentClient.When_1st_exposed_used__c==Null?'01/01/1901':currentClient.When_1st_exposed_used__c;
            String whenLastExposed=currentClient.When_last_exposed_used__c==Null?'01/01/1901':currentClient.When_last_exposed_used__c;
            String typeOfInjury=currentClient.Type_of_cancer_diagnosed_with_injury__c==Null?'':currentClient.Type_of_cancer_diagnosed_with_injury__c;
            String whereDiagnosedName=currentClient.Where_diagnosed_name__c==Null?'':currentClient.Where_diagnosed_name__c;
            String whereDiagnosedAddress=currentClient.Where_diagnosed_address__c==Null?'':currentClient.Where_diagnosed_address__c;
            String whereDiagnosedPhone=currentClient.Where_diagnosed_phone__c==Null?'':currentClient.Where_diagnosed_phone__c;
            String nameOfDoctor=currentClient.Name_of_Medical_Provider_Doctor__c==Null?'':currentClient.Name_of_Medical_Provider_Doctor__c;
            String treatmentDate=currentClient.Treatment_Date_s__c==Null?'01/01/1901':currentClient.Treatment_Date_s__c;
            String whereTreatedName=currentClient.Where_treated_name__c==Null?'':currentClient.Where_treated_name__c;
            String whereTreatedAddress=currentClient.Where_treated_address__c==Null?'':currentClient.Where_treated_address__c;
            String whereTreatedPhone=currentClient.Where_treated_phone__c==Null?'':currentClient.Where_treated_phone__c;
            String medsRelated=currentClient.Meds_related_to_your_dx_If_yes_name__c==Null?'':currentClient.Meds_related_to_your_dx_If_yes_name__c;
            String pharmacyName=currentClient.Pharmacy_Name__c==Null?'':currentClient.Pharmacy_Name__c;
            String pharmacyAddress=currentClient.Pharmacy_Address_Street__c==Null?'':currentClient.Pharmacy_Address_Street__c;
            String pharmacyCity=currentClient.Pharmacy_Address_City__c==Null?'':currentClient.Pharmacy_Address_City__c;
            String pharmacyState=currentClient.Pharmacy_Address_State__c==Null?'':currentClient.Pharmacy_Address_State__c;
            String pharmacyZip=currentClient.Pharmacy_Address_Zip__c==Null?'':currentClient.Pharmacy_Address_Zip__c;
            String callRecordingLink=currentClient.Qualifier_Recording__c==Null?'':currentClient.Qualifier_Recording__c;
            String notes=currentClient.Notes__c==Null?'':currentClient.Notes__c;
               
            String typ='Web';
            String source='804';
            String responseType='Text';
            String filename1=attachmentFileName1;
            String filecontent1=retainerFileContent64;
            
            String insideBody = '{"Gender?":"'+gender
            +'","Best contact time?":"'+bestContactTime
            +'","Best contact method?":"'+bestContactMethod
            +'","Emergency contact name?":"'+emergencyContactName
            +'","Emergency contact phone?":"'+emergencyContactPhone
            +'","Emergency contact relationship?":"'+emergencyContactRelationship
            +'","Calling for?":"'+callingFor
            +'","Name of claimant (if calling for someone else)?":"'+nameOfClaimant
            +'","Relationship?":"'+relationship
            +'","Deceased?":"'+deceased 
            +'","Date deceased?":"'+dateDeceased
            +'","State deceased?":"'+stateDeceased
            +'","Have you been ever been represented regarding CPAP?":"'+representingCPAP
            +'","Did You Use Phillips CPAP, BiPap or Other Ventilator?":"'+useCPAPorBiPAP
            +'","Were you issued the device for sleep apnea or as a life-sustaining ventilator?":"'+whyUsedVentilator
            +'","Ventilator model?":"'+ventilatorType
            +'","Have you received a recall letter?":"'+recallLetter
            +'","Did you have a prescription for your device?":"'+prescriptionDevice
            +'","Date diagnosed or injury date?":"'+dateDiagnosed
            +'","Date purchased?":"'+datePurchased
            +'","City purchased?":"'+cityPurchased
            +'","State purchased?":"'+statePurchased
            +'","When first exposed?":"'+when1stExposed
            +'","When last exposed?":"'+whenLastExposed
            +'","Type of injury?":"'+typeOfInjury
            +'","Where diagnosed name?":"'+whereDiagnosedName
            +'","Where diagnosed address?":"'+whereDiagnosedAddress
            +'","Where diagnosed phone?":"'+whereDiagnosedPhone
            +'","What is the name of the doctor who diagnosed you with the above injury?":"'+nameOfDoctor
            +'","Treatment date?":"'+treatmentDate
            +'","Where treated name?":"'+whereTreatedName
            +'","Where treated address?":"'+whereTreatedAddress
            +'","Where treated phone?":"'+whereDiagnosedPhone
            +'","Have you consumed any medication related to your diagnosis? If yes, name of medication?":"'+medsRelated
            +'","Pharmacy name?":"'+pharmacyName
            +'","Pharmacy address?":"'+pharmacyAddress
            +'","Pharmacy city?":"'+pharmacyCity
            +'","Pharmacy state?":"'+pharmacyState
            +'","Pharmacy zip code?":"'+pharmacyZip
            +'","Call Recording Link?":"'+callRecordingLink
            +'","NOTES":"'+notes+'"}';  
            
            insideBody = insideBody.escapeJava();  
            
            
            String apibody = '&location='+EncodingUtil.urlEncode(location,'UTF-8')
                +'&firstname='+EncodingUtil.urlEncode(firstname,'UTF-8')
                +'&lastname='+ EncodingUtil.urlEncode(lastname,'UTF-8')
                +'&dayphone='+EncodingUtil.urlEncode(dayphone,'UTF-8')
                +'&email='+EncodingUtil.urlEncode(email,'UTF-8')
                +'&street='+EncodingUtil.urlEncode(street,'UTF-8')
                +'&city='+EncodingUtil.urlEncode(city,'UTF-8')
                +'&state='+EncodingUtil.urlEncode(state,'UTF-8')
                +'&zip='+EncodingUtil.urlEncode(zip,'UTF-8')
                +'&consent='+EncodingUtil.urlEncode(consent,'UTF-8')
                +'&otherfield10='+EncodingUtil.urlEncode(otherfield10,'UTF-8')
                +'&otherfield11='+EncodingUtil.urlEncode(otherfield11,'UTF-8')
                +'&otherfield12='+EncodingUtil.urlEncode(otherfield12,'UTF-8')
                +'&otherfield13='+EncodingUtil.urlEncode(otherfield13,'UTF-8')
                //+'&comments='+ EncodingUtil.urlEncode(insideBody,'UTF-8')
                +'&type='+EncodingUtil.urlEncode(typ,'UTF-8')
                +'&source='+EncodingUtil.urlEncode(source,'UTF-8') 
                +'&response_type='+EncodingUtil.urlEncode(responseType,'UTF-8')
                +'&filename1='+EncodingUtil.urlEncode(filename1,'UTF-8')
                +'&filecontent1='+EncodingUtil.urlEncode(filecontent1,'UTF-8');
            
            
        /*    if(POAAppList.size()!=0)
            {
                String filename2=attachmentFileName2;
                String filecontent2=POAFileContent64;
                
                apibody = apibody + '&filename2='+EncodingUtil.urlEncode(filename2,'UTF-8')+'&filecontent2='+EncodingUtil.urlEncode(filecontent2,'UTF-8');
           */     
            
           if (IntakeAppList.size()!=0)
                {
                    String filename3=attachmentFileName3;
                    String filecontent3=IntakeFileContent64;
                    
                    apibody = apibody + '&filename3='+EncodingUtil.urlEncode(filename3,'UTF-8')+'&filecontent3='+EncodingUtil.urlEncode(filecontent3,'UTF-8');
                }
        //    }
            
            
            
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

    public static Boolean checkInjury(String injury){
        List<String> accepted = new List<String>();
        accepted.add('New or Worsening Asthma');
        accepted.add('COPD');
        accepted.add('Pulmonary Fibrosis');
        accepted.add('Pneumontis');
        accepted.add('Sarcoidosis');
        accepted.add('Hypopharynx Cancer');
        accepted.add('Larynx Cancer');
        accepted.add('Nasal Cavity/Sinus Cancer');
        accepted.add('Nasopharynx Cancer');
        accepted.add('Oral Cavity Cancer');
        accepted.add('Oropharynx Cancer');
        accepted.add('Salivary Cancer');
        accepted.add('Lung Cancer');

        if(accepted.contains(injury)) return true;

        return false;
    }
}