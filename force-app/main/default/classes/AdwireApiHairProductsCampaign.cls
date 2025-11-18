public class AdwireApiHairProductsCampaign {
   
    @invocableMethod(label='Adwire_Hair_Products_Send')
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
            Client__c currentClient = [Select Name, First_Name__c, Last_Name__c, Phone__c, Email__c, Zip_Code__c, 
                                       Type_of_Cancer_Diagnosed_with_Hair_Produ__c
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

            String firstname=fName==Null?'firstname':fName;
            String lastname=lName==Null?'lastname':lName;
            String dayphone=currentClient.Phone__c==Null?'0000000000':currentClient.Phone__c;
            String email=currentClient.Email__c==Null?'noemail@noemail.com':currentClient.Email__c;
            String zip=currentClient.Zip_Code__c==Null?'00000':currentClient.Zip_Code__c;
            String consent='Yes';
            
            // Have you been diagnosed with a qualifying medical condition in 2010 or after? 'only yes is accepted'
            String otherField5 = 'Yes';
            // Were you age 60 or under when you were diagnosed with qualifying injury?   'yes/no' 
            String otherField7 = 'Yes';
            // Have you used hair relaxers at least 4 times per year for at least 3 years? 'only yes is accepted'
            String otherField8 = 'Yes';
            // Are you a female? 
            String otherField9 = 'Yes';
            // Were you diagnosed within 10 years of usage of Hair Relaxer product?''only yes is accepted''
            String  otherField10 = 'Yes';
            // Qualifying Injuries 'Uterine Cancer	Endometrial Cancer	Ovarian Cancer'	
			String desc_acc_injury = currentClient.Type_of_Cancer_Diagnosed_with_Hair_Produ__c == Null ? 'N/A' : currentClient.Type_of_Cancer_Diagnosed_with_Hair_Produ__c;
            // Did you use a hair relaxer product other than Revlon? 'only yes is accepted'
            String otherField11 = 'Yes';
            // Was the diagnosis date within 3 years after the time you started using the products? 'only yes is accepted'
            String otherField13 = 'Yes';   
            // Are the SOL criteria specified met?
            String otherField14 = 'Yes';
            
            String attachmentFileName1 = lName + '_' + fName + ' - Retainer Medical Authorization.pdf';
            String attachmentFileName2 = lName + '_' + fName + ' - Intake.pdf';
            String filename1=attachmentFileName1;
            String filename2=attachmentFileName2;

                             
            String typ='Web';
            String source='835';
            String responseType='Text';
            // &istest=1 is only for testing
            String option = 'com_submit';
            String location = '6309';
            String filecontent1=retainerFileContent64;
            // Sep 6 was retainerFileContent64, moved to the end check if there is an intake file
           	// String filecontent2=intakeFileContent64;
            
            String insideBody = '{' +
                                '"Location":"' + location + '",' +
                                '"First Name":"' + firstname + '",' +
                                '"Last Name":"' + lastname + '",' +
                                '"Day Phone":"' + dayphone + '",' +
                                '"Email":"' + email + '",' +
                                '"Zip Code":"' + zip + '",' +
                                '"Consent":"' + consent + '",' +
                                '"Have you been diagnosed with a qualifying medical condition in 2010 or after?":"' + otherField5 + '",' +
                                '"Were you age 60 or under when you were diagnosed with qualifying injury?":"' + otherField7 + '",' +
                                '"Have you used hair relaxers at least 4 times per year for at least 3 years?":"' + otherField8 + '",' +
                                '"Are you a female?":"' + otherField9 + '",' +
                                '"Were you diagnosed within 10 years of usage of Hair Relaxer product?":"' + otherField10 + '",' +
                                '"Qualifying Injuries":"' + desc_acc_injury + '",' +
                                '"Did you use a hair relaxer product other than Revlon?":"' + otherField11 + '",' +
                                '"Was the diagnosis date within 3 years after the time you started using the products?":"' + otherField13 + '",' +
                				'"Are the SOL criteria specified met?":"' + otherField14 + '",' +
                                '"Filename (ex. Retainer)":"",' + filename1 +
                                // '"Upload PDF file":"",' +
                                '"Filename (ex. Intake)":"",' + filename2 +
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
                + '&zip=' + EncodingUtil.urlEncode(zip, 'UTF-8')
                + '&consent=' + EncodingUtil.urlEncode(consent, 'UTF-8')
                + '&otherfield5=' + EncodingUtil.urlEncode(otherField5, 'UTF-8')
                + '&otherfield7=' + EncodingUtil.urlEncode(otherField7, 'UTF-8')
                + '&otherfield8=' + EncodingUtil.urlEncode(otherField8, 'UTF-8')
                + '&otherfield9=' + EncodingUtil.urlEncode(otherField9, 'UTF-8')
                + '&otherfield10=' + EncodingUtil.urlEncode(otherField10, 'UTF-8')
                + '&desc_acc_injury=' + EncodingUtil.urlEncode(desc_acc_injury, 'UTF-8') 
                + '&otherfield11=' + EncodingUtil.urlEncode(otherField11, 'UTF-8')
                + '&otherfield13=' + EncodingUtil.urlEncode(otherField13, 'UTF-8')
                + '&otherfield14=' + EncodingUtil.urlEncode(otherField14, 'UTF-8')
                
                + '&filename1=' + EncodingUtil.urlEncode(filename1, 'UTF-8')
                + '&filecontent1='+EncodingUtil.urlEncode(filecontent1,'UTF-8')
                + '&type=' + EncodingUtil.urlEncode(typ, 'UTF-8')
                + '&source=' + EncodingUtil.urlEncode(source, 'UTF-8');

            if (intakeAppList.size()!=0)
                {
                    String filecontent2=intakeFileContent64;
                    apibody = apibody + '&filename2='+EncodingUtil.urlEncode(filename2,'UTF-8')+'&filecontent2='+EncodingUtil.urlEncode(filecontent2,'UTF-8');
                }
            
            
            String apiURL = Label.AdwireApiUrl;
            // String apiURL = 'https://ping.expressmarketinginc.com/echo/';
            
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