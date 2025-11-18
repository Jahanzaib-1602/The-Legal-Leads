public class AdwireAPIPush {
    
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
            
            
            
            Client__c currentClient = [Select Name,Phone__c,Email__c,Street__c,City__c,State__c,Zip_Code__c,Birth_Date__c,Type_of_Cancer_diagnosed_with__c,
                                       Did_you_use_CPAP_BiPap_or_other__c,Usage_Type__c,Medication__c,Ventilator_Type__c,When_1st_exposed_used__c,When_last_exposed_used__c,
                                       How_often_did_you_use_Paraquat__c,Date_Diagnosed_Injury_Date__c,How_were_you_exposed_to_Paraquat__c,
                                       Where_diagnosed_name__c,Where_diagnosed_address__c,Where_diagnosed_phone__c,
                                       Explain_contact_and_why_believed_it_was__c,Type_of_Injury__c,Paraquat_Type__c,When_Did_You_Find_Out_Paraquat_Causes__c,
                                       Type_of_Paraquat_Cancer_Diagnosed_with__c,Treatment_Date_s__c,Farm_Type_and_Address__c,
                                       Treatment_Paraquat__c,Name_of_Farm__c,Where_treated_name__c,Where_treated_address__c,Where_treated_phone__c,
                                       Qualifier_Recording__c,Social_Security__c,Notes__c from Client__c where id=:clientId];
            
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
            String location = '6107';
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
            
            String howOftenUseParaquat = currentClient.How_often_did_you_use_Paraquat__c==Null?'N/A':currentClient.How_often_did_you_use_Paraquat__c;
            String howWereYouExposed = currentClient.How_were_you_exposed_to_Paraquat__c==Null?'N/A':currentClient.How_were_you_exposed_to_Paraquat__c;
            String nameOfFarm = currentClient.Name_of_Farm__c==Null?'N/A':currentClient.Name_of_Farm__c;
            String farmAddress = currentClient.Farm_Type_and_Address__c==Null?'N/A':currentClient.Farm_Type_and_Address__c;
            String medication = currentClient.Medication__c==Null?'N/A':currentClient.Medication__c;
            String usageType = currentClient.Usage_Type__c==Null?'N/A':currentClient.Usage_Type__c;
            
            //  String typeOfDiagnosis = currentClient.Type_of_Cancer_diagnosed_with__c==Null?'N/A':currentClient.Type_of_Cancer_diagnosed_with__c;
            
            //     String didYouUseCPAP = currentClient.Did_you_use_CPAP_BiPap_or_other__c==Null?'N/A':currentClient.Did_you_use_CPAP_BiPap_or_other__c;
            //     String ventilatorType=currentClient.Ventilator_Type__c==Null?'N/A':currentClient.Ventilator_Type__c;
            String whenFirstExposed=currentClient.When_1st_exposed_used__c==Null?'N/A':currentClient.When_1st_exposed_used__c;
            String whenLastExposed=currentClient.When_last_exposed_used__c==Null?'N/A':currentClient.When_last_exposed_used__c;
            String dateDiagnosed=currentClient.Date_Diagnosed_Injury_Date__c==Null?'N/A':currentClient.Date_Diagnosed_Injury_Date__c;
            String whereDiagnosedName=currentClient.Where_diagnosed_name__c==Null?'N/A':currentClient.Where_diagnosed_name__c;
            String whereDiagnosedAddress=currentClient.Where_diagnosed_address__c==Null?'N/A':currentClient.Where_diagnosed_address__c;
            String whereDiagnosedPhone=currentClient.Where_diagnosed_phone__c==Null?'N/A':currentClient.Where_diagnosed_phone__c;
            String treatment=currentClient.Treatment_Paraquat__c==Null?'N/A':currentClient.Treatment_Paraquat__c;
            String typeOfParaquat=currentClient.Type_of_Paraquat_Cancer_Diagnosed_with__c==Null?'N/A':currentClient.Type_of_Paraquat_Cancer_Diagnosed_with__c;
            String ParaquatType=currentClient.Paraquat_Type__c==Null?'N/A':currentClient.Paraquat_Type__c;
            String typeOfInjury=currentClient.Type_of_Injury__c==Null?'N/A':currentClient.Where_diagnosed_phone__c;
            String whenDidYouFind=currentClient.When_Did_You_Find_Out_Paraquat_Causes__c==Null?'N/A':currentClient.When_Did_You_Find_Out_Paraquat_Causes__c;
            String explainContact=currentClient.Explain_contact_and_why_believed_it_was__c==Null?'N/A':currentClient.Explain_contact_and_why_believed_it_was__c;
            //        String treatmentDate=currentClient.Treatment_Date_s__c==Null?'N/A':currentClient.Treatment_Date_s__c;
            //        String whereTreatedName=currentClient.Where_treated_name__c==Null?'N/A':currentClient.Where_treated_name__c;
            //         String whereTreatedAddress=currentClient.Where_treated_address__c==Null?'N/A':currentClient.Where_treated_address__c;
            //         String whereTreatedPhone=currentClient.Where_treated_phone__c==Null?'N/A':currentClient.Where_treated_phone__c;
            String callRecordingLink=currentClient.Qualifier_Recording__c==Null?'N/A':currentClient.Qualifier_Recording__c;
            String NOTES=currentClient.Notes__c==Null?'N/A':currentClient.Notes__c;
            
            
            String typ='Web';
            String source='753';
            String responseType='Text';
            String filename1=attachmentFileName1;
            String filecontent1=retainerFileContent64;
            
            String insideBody = '{"How often did you use Paraquat?":"'+howOftenUseParaquat+
                '","How were you exposed to Paraquat?":"'+howWereYouExposed+'","Name of Farm?":"'+nameOfFarm+'","Farm Address?":"'+farmAddress+
                '","Medication":"'+medication+'","Usage Type?":"'+usageType+'","When 1st exposed?":"'+whenFirstExposed+
                '","When last exposed?":"'+whenLastExposed+'","Date Diagnosed?":"'+dateDiagnosed+'","Where diagnosed name:?":"'+whereDiagnosedName+
                '","Where diagnosed address?":"'+whereDiagnosedAddress+'","Where diagnosed phone?":"'+whereDiagnosedPhone+'","Treatment?":"'+treatment+
                '","Type of Paraquat Cancer Diagnosed with?":"'+typeOfParaquat+'","Paraquat Type?":"'+ParaquatType+
                '","Type of Injury?":"'+typeOfInjury+'","When Did You Find Out Paraquat Causes Parkinsons?":"'+whenDidYouFind+
                '","Explain contact and why believed it was Paraquat?":"'+explainContact+'","Call Recording Link?":"'+callRecordingLink+
                '","NOTES":"'+NOTES+'"}';  
            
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
            
            //        String apiURL = 'https://www.legalnationwide.com/lms/' + 'option='+ option +'&location='+location+'&firstname='+firstname+'&lastname='+lastname+'&dayphone='+
            //           dayphone+'&email='+email+'&state='+state+'&zip='+zip+'&consent='+consent+'&type='+typ+'&source='+source;
            
            
            /*          String docBody = '{"option":"'+option+'","location":"'+location+'","firstname":"'+firstname+'","lastname":"'+lastname+'","dayphone":"'+
						dayphone+'","evephone":"'+evephone+'","email":"'+email+'","street":"'+street+'","city":"'+city+'","state":"'+state+'","zip":"'+zip
						+'","dateofbirth":"'+dateofbirth+'","SocialSecurityNumber":"'+socialSecurity+'","consent":"'+consent+'","comments":"'+insideBody
						+'","type":"'+typ+'","source":"'+ source + '","response_type":"'+responseType+'","filename1":"'+filename1+'","filecontent1":"'+filecontent1+'"';   
			*/
            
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