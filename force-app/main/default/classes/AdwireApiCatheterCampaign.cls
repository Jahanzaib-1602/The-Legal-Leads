public class AdwireApiCatheterCampaign {
   
    @invocableMethod(label='Adwire_Catheter_Send')
    // call the new flow that we will need have 'Michael to review this one here'
    public static void adwireSend(List<Id> clientId)
    {
        if(System.IsBatch() == false && System.isFuture() == false)
        { 
            // make your future call here 
            adwireSendFuture(clientId);
        }
    }
   	@Future(callout=true)
   	// @AuraEnabled
    public static void adwireSendFuture(List<Id> clientId)
    {
        
        try
        {
            Id currentId=clientId[0];
            System.debug(currentId);
            
            String result = adwireSendRelay(currentId);
            
            
            System.debug('result is' + result);
            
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
    
    
    @AuraEnabled
    public static String adwireSendRelay(Id clientId)
    {
        list<Api_Log__c> apiLogs=new List<Api_Log__c>();
       
        List<ContentDocumentLink> contentDocumentList= [SELECT ContentDocumentId,Id,LinkedEntityId FROM ContentDocumentLink WHERE LinkedEntityId =:clientId];
        
        // System.debug(contentDocumentList);
        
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
            
            
            System.debug(retainerVersion.Id);
            System.debug('File Name : ' + retainerFileName);
            System.debug('File Type : ' + retainerFileType);
            System.debug('File Size : ' + retainerFileSize);
            System.debug('File Content : ' + retainerFileContent);
            
            
            List<ContentVersion> intakeAppList = [SELECT Id,Title,VersionData,FileType,ContentSize FROM ContentVersion WHERE ContentDocumentId IN :allIds AND (Title Like '%Intake%' OR Title Like '%intake%') ORDER BY ContentVersion.CreatedDate DESC];
            
            String intakeFileContent64;
            String retainerFileContent64 = EncodingUtil.base64Encode(retainerFileContent);
            
            if(intakeAppList.size()==0)
            {
                // Sep 6
				String error = 'No intake found for Client Record ID:' + clientId + 'Please verify and try again';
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
            
            
            // here neeed to update the cliet info based on the mini app  
            // Aug 31 change: Type of treatment_received__c to Description_of_Treatment_Received__c
            // Sep 12 update: new field added:Was_there_a_removal_surgery__c
            Client__c currentClient = [Select Name, First_Name__c, Last_Name__c, Phone__c, Email__c, Street__c, City__c, State__c, Zip_Code__c, Date_received_Implant__c,
                                       Implant_injury__c, Reason_for_implant__c, Type_of_implant__c, Complications_due_to_implant__c, Date_Diagnosed_Injury_Date__c,
                                       Reason_for_prescription__c, Description_of_Treatment_Received__c, How_long_were_you_hospitalized_for__c, Notes__c,  
                                       When_did_you_know_causes_cancer__c, Treatment_Date_s__c from Client__c where id=:clientId];

            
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

            String firstname=fName==Null?'firstname':fName;
            String lastname=lName==Null?'lastname':lName;
            String dayphone=currentClient.Phone__c==Null?'0000000000':currentClient.Phone__c;
            String evephone='0000000000';
            String email=currentClient.Email__c==Null?'noemail@noemail.com':currentClient.Email__c;
            String street=currentClient.Street__c==Null?'N/A':currentClient.Street__c;
            String city=currentClient.City__c==Null?'N/A':currentClient.City__c;
            String state=currentClient.State__c==Null?'N/A':currentClient.State__c;
            String zip=currentClient.Zip_Code__c==Null?'00000':currentClient.Zip_Code__c;
            // String dateofbirth=currentClient.Birth_Date__c==Null?'01/01/1901':currentClient.Birth_Date__c;
            // String socialSecurity=currentClient.Social_Security__c==Null?'0000':currentClient.Social_Security__c;
            String consent='yes';
            // Date of implant
            String dateOfImplant = currentClient.Date_received_Implant__c==Null?'01/01/1901':currentClient.Date_received_Implant__c;
            // How long after implant was injury diagnosed?
            String howLongAfterImplantwasDiagnosed = 'Greater than 2 months';
            // Did you or your loved one have a port-a-cath implanted for the administration of medication, nutrition, or blood transfusions?
            String youOrLovedHaveaPortACath = 'yes';
            // Was the “Port” implanted in your chest?
            String portImpantinChest='yes';
            // Description of ailment that required port-a-cath implantation?
            String ailmentRequired = currentClient.Reason_for_implant__c==Null?'N/A':currentClient.Reason_for_implant__c;
            // Do you know what type of catheter or port was implanted
            String typeOfCatheter=currentClient.Type_of_implant__c==Null?'N/A':currentClient.Type_of_implant__c;
            // Did the catheter or implanted port cause one of the following injury
            // Aug 29 updated
            String catheterCauseInjury = currentClient.Implant_injury__c==Null?'N/A':currentClient.Implant_injury__c;
            
            // What was the medical condition for which the port or catheter was prescribed?
            // String medicalConditionForPrescription = currentClient.Reason_for_prescription__c == Null?'N/A':currentClient.Reason_for_prescription__c;
            
            // Did you or your loved one experience any of the following complications?
            // Aug 29 updated
            String lovedOneExperienceComplication = currentClient.Complications_due_to_implant__c==Null ? 'N/A': currentClient.Complications_due_to_implant__c;
            // Date diagnosed or injury date
            String dateInjuryDiagnose = currentClient.Date_Diagnosed_Injury_Date__c==Null?'N/A':currentClient.Date_Diagnosed_Injury_Date__c;
            // What treatment did you receive for the injuries described above?
            String typeOfTreatment = currentClient.Description_of_Treatment_Received__c==Null?'N/A':currentClient.Description_of_Treatment_Received__c;
            // Date(s) of above treatment
            String treatmentDate = currentClient.Treatment_Date_s__c==Null?'N/A':currentClient.Treatment_Date_s__c;
            // How long were you hospitalized for?
            String howLongHospitalized = currentClient.How_long_were_you_hospitalized_for__c==Null?'N/A':currentClient.How_long_were_you_hospitalized_for__c;
            // When did you first gain knowledge of the connection between your injury and the defective design of the catheter?
            String gainKnowledge = currentClient.When_did_you_know_causes_cancer__c==Null?'N/A':currentClient.When_did_you_know_causes_cancer__c;
            // Are you already represented by another law firm for this specific issue?
            String anotherLawFirm = 'no';
            // Do you have any additional case notes that you could like to share with the law firm?
            String caseNotes = currentClient.Notes__c==Null?'N/A':currentClient.Notes__c;
			// Was there a removal surgery?
			// String removalSurgery = currentClient.Was_there_a_removal_surgery__c == Null?'No':Was_there_a_removal_surgery__c;
            
            String attachmentFileName1 = lName + '_' + fName + ' - Retainer Medical Authorization.pdf';
            String attachmentFileName2 = lName + '_' + fName + ' - Intake.pdf';
            String filename1=attachmentFileName1;
            String filename2=attachmentFileName2;

                            
            // Here source need to update to When posting, use source=826, type=Web, and location=6305. When testing please ensure that you are using ISTEST=1 
            String typ='Web';
            String source='826';
            String responseType='Text';
            // &istest=1 is only for testing
            String option = 'com_submit';
            String location = '6305';
            String filecontent1=retainerFileContent64;
            // Sep 6 was retainerFileContent64, moved to the end check if there is an intake file
           	// String filecontent2=intakeFileContent64;
            
            String insideBody = '{' +
                                '"Location":"' + location + '",' +
                                '"First Name":"' + firstname + '",' +
                                '"Last Name":"' + lastname + '",' +
                                '"Day Phone":"' + dayphone + '",' +
                                '"Evening Phone":"' + evephone + '",' +
                                '"Email":"' + email + '",' +
                                '"Street Address":"' + street + '",' +
                                '"City":"' + city + '",' +
                                '"State":"' + state + '",' +
                                '"Zip Code":"' + zip + '",' +
                                '"Consent":"' + consent + '",' +
                                '"Date of implant":"' + dateOfImplant + '",' +
                                '"How long after implant was injury diagnosed?":"' + howLongAfterImplantwasDiagnosed + '",' +
                                '"Did you or your loved one have a port-a-cath implanted for the administration of medication, nutrition, or blood transfusions?":"' + youOrLovedHaveaPortACath + '",' +
                                '"Was the “Port” implanted in your chest?":"' + portImpantinChest + '",' +
                                '"Description of ailment that required port-a-cath implantation?":"' + ailmentRequired + '",' +
                                '"Do you know what type of catheter or port was implanted?":"' + typeOfCatheter + '",' +
                                '"Did the catheter or implanted port cause one or more of the following?":"' + catheterCauseInjury + '",' +
                                // '"What was the medical condition for which the port or catheter was prescribed?":"' + medicalConditionForPrescription + '",' +
                                '"Did you or your loved one experience any of the following complications?":"' + lovedOneExperienceComplication + '",' +
                                '"Date Injury was Diagnosed?":"' + dateInjuryDiagnose + '",' +
                                '"What treatment did you receive for the injuries described above?":"' + typeOfTreatment + '",' +
                                '"Date(s) of above-described treatment?":"' + treatmentDate + '",' +
                                '"How long were you hospitalized for?":"' + howLongHospitalized + '",' +
                                '"When did you first gain knowledge of the connection between your injury and the defective design of the catheter?":"' + gainKnowledge + '",' +
                                '"Are you already represented by another law firm for this specific issue?":"' + anotherLawFirm + '",' +
                				// '"Was there a removal surgery?":"' + removalSurgery + '",' +
                                '"Filename (ex. Retainer)":"",' + filename1 +
                                // '"Upload PDF file":"",' +
                                '"Filename (ex. HIPAA)":"",' + filename2 +
                                // '"Upload PDF file":"",' +
                                '"Type":"' + typ + '",' +
                                '"Source":"' + source + '",' +
                                '"Response Type":"' + responseType + '",' +
                                '"Option":"' + option + '"' +
                            '}';          
            insideBody = insideBody.escapeJava(); 
            
            String apibody = '&location=' + EncodingUtil.urlEncode(location, 'UTF-8')
                + '&firstname=' + EncodingUtil.urlEncode(firstname, 'UTF-8')
                + '&lastname=' + EncodingUtil.urlEncode(lastname, 'UTF-8')
                + '&dayphone=' + EncodingUtil.urlEncode(dayphone, 'UTF-8')
                + '&email=' + EncodingUtil.urlEncode(email, 'UTF-8')
                + '&street=' + EncodingUtil.urlEncode(street, 'UTF-8')
                + '&city=' + EncodingUtil.urlEncode(city, 'UTF-8')
                + '&state=' + EncodingUtil.urlEncode(state, 'UTF-8')
                + '&zip=' + EncodingUtil.urlEncode(zip, 'UTF-8')
                + '&consent=' + EncodingUtil.urlEncode(consent, 'UTF-8')
                + '&otherfield5=' + EncodingUtil.urlEncode(dateOfImplant, 'UTF-8')
                + '&otherfield6=' + EncodingUtil.urlEncode(howLongAfterImplantwasDiagnosed, 'UTF-8')
                + '&otherfield7=' + EncodingUtil.urlEncode(youOrLovedHaveaPortACath, 'UTF-8')
                + '&otherfield8=' + EncodingUtil.urlEncode(portImpantinChest, 'UTF-8')
                + '&otherfield9=' + EncodingUtil.urlEncode(ailmentRequired, 'UTF-8')
                + '&otherfield10=' + EncodingUtil.urlEncode(typeOfCatheter, 'UTF-8')
                + '&desc_acc_injury=' + EncodingUtil.urlEncode(catheterCauseInjury, 'UTF-8')
                + '&otherfield13=' + EncodingUtil.urlEncode(lovedOneExperienceComplication, 'UTF-8')
                + '&otherfield14=' + EncodingUtil.urlEncode(dateInjuryDiagnose, 'UTF-8')
                + '&otherfield16=' + EncodingUtil.urlEncode(typeOfTreatment, 'UTF-8')
                + '&otherfield17=' + EncodingUtil.urlEncode(treatmentDate, 'UTF-8')
                + '&otherfield19=' + EncodingUtil.urlEncode(howLongHospitalized, 'UTF-8')
                + '&otherfield20=' + EncodingUtil.urlEncode(gainKnowledge, 'UTF-8')
                + '&otherfield21=' + EncodingUtil.urlEncode(anotherLawFirm, 'UTF-8')
                + '&filename1=' + EncodingUtil.urlEncode(filename1, 'UTF-8')
                + '&filecontent1='+EncodingUtil.urlEncode(filecontent1,'UTF-8')
                // Sep 6: we check if there is an intake file
                /*
                + '&filename2=' + EncodingUtil.urlEncode(filename2, 'UTF-8')
               	+ '&filecontent2='+EncodingUtil.urlEncode(filecontent2,'UTF-8')
				*/
                + '&type=' + EncodingUtil.urlEncode(typ, 'UTF-8')
                + '&source=' + EncodingUtil.urlEncode(source, 'UTF-8');

            if (intakeAppList.size()!=0)
                {
                    String filecontent2=intakeFileContent64;
                    apibody = apibody + '&filename2='+EncodingUtil.urlEncode(filename2,'UTF-8')+'&filecontent2='+EncodingUtil.urlEncode(filecontent2,'UTF-8');
                }
            
            //        String apiURL = 'https://www.legalnationwide.com/lms/' + 'option='+ option +'&location='+location+'&firstname='+firstname+'&lastname='+lastname+'&dayphone='+
            //           dayphone+'&email='+email+'&state='+state+'&zip='+zip+'&consent='+consent+'&type='+typ+'&source='+source;
            
            
            /*          String docBody = '{"option":"'+option+'","location":"'+location+'","firstname":"'+firstname+'","lastname":"'+lastname+'","dayphone":"'+
                        dayphone+'","evephone":"'+evephone+'","email":"'+email+'","street":"'+street+'","city":"'+city+'","state":"'+state+'","zip":"'+zip
                        +'","dateofbirth":"'+dateofbirth+'","SocialSecurityNumber":"'+socialSecurity+'","consent":"'+consent+'","comments":"'+insideBody
                        +'","type":"'+typ+'","source":"'+ source + '","response_type":"'+responseType+'","filename1":"'+filename1+'","filecontent1":"'+filecontent1+'"';   
            */

            
            String apiURL = Label.AdwireApiUrl;
            //String apiURL = 'https://ping.expressmarketinginc.com/echo/';
            
            Map<String,String> pHeader = new Map<String,String>();
            
            pHeader.put('content-type','application/x-www-form-urlencoded');
            
            /*        public class ApiResponse
                {
                    public Integer statusCode{get;set;}
                    public String responseBody{get;set;}
                    public Api_Log__c apiLog{get;set;} 
                }
            */
            
            ApiCaller.ApiResponse getApiCall=ApiCaller.apiCall(apiURL,'POST',apibody,pHeader);
            
            apiLogs.add(getApiCall.apiLog);
            System.debug(getApiCall);
            System.debug(getApiCall.responseBody);
            
            Integer maxSize = 131072;
            String apiResponseBody = getApiCall.responseBody;
            // System.debug('Responsebody is: ' + apiResponseBody);
            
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
    /*
    public class Details{
        @AuraEnabled
        public String ErrorMessage;
        @AuraEnabled
        public String SuccessMessage;
    }
	*/
}