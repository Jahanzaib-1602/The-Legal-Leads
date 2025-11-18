public class LeadPandaInt {
    
    public class ApiResponse{
        @AuraEnabled
        public Integer statusCode{get;set;}
        @AuraEnabled
        public String responseBody{get;set;}
    }
    @AuraEnabled
    public static ApiResponse createDocument(String leadId){
        try{
            PanaDoc_Api_Key__mdt authKey=[Select Id,Key__c from PanaDoc_Api_Key__mdt limit 1];
            Map<String,String> apiHeaders=new Map<String,String>();
            apiHeaders.put('Authorization',authKey.Key__c);
            apiHeaders.put('Content-Type','application/json');
            Lead leadRecord;
            Client__c clientRecord;
            String fName;
            String lName;
            String bDate;
            String fullName;
            String ssn;
            String email;
            String city;
            String state; 
            String zipCode;
            String street;
            String phone; 
            String bName;
            // Sep 8 update: In order to clear fields in Client, deleted: Fiduciary_Relationship__c
            // String fiduciaryRel;
            String dSent=Date.today().format();
            String firstExposed;  
            String lastExposed;
            String howExposed;
            String diagDate;
            String tempName;
            String insuranceCompanyName;
            String claimNumber;
            String DriversLicense;
            String policyNumber;
            String firmname;
            String dateOfAccident;
            String dateOfIncident;
            
            List<Account> firmIds = new List<Account>();
            List<Api_Log__c> allLogs=new List<Api_Log__c>();
            boolean clientRecordId=true;
            system.debug('leadId::'+leadId);
            String compare=leadId.substring(0,3);
            if(compare=='00Q')
            {
                clientRecordId=false;
            }
            system.debug(clientRecordId);
            if(!clientRecordId)
            {
                system.debug('lead');
                // Sep 8 update: In order to clear fields in Client, deleted: Fiduciary_Relationship__c, Homeowners_Insurance_Claim_Number__c, Homeowners_insurance_company_name__c
                leadRecord=[Select Id, FirstName, LastName,Driver_s_License_Number__c, Birth_Date__c, Name, Social_Security__c, Email,City__c, State__c,
                            City, State, Street__c, Phone, Name_of_Child__c, Zip_Code__c, When_1st_exposed_used__c,
                            When_last_exposed_used__c, How_were_you_exposed_to_Paraquat__c, Date_Diagnosed_Injury_Date__c,Date_of_Accident__c,Date_of_Incident__c,
                            Law_Firm_Group__c, Campaign_Type__c, document__c, firm__c, Other_Retainer__c from Lead Where Id=:leadId];
                
                system.debug(leadRecord.document__c);
                if(leadRecord.document__c!=null && leadRecord.document__c!='')
                {
                    ApiResponse existingDocument=new ApiResponse();
                    existingDocument.statusCode=200;
                    existingDocument.responseBody=leadRecord.document__c;
                    return existingDocument;
                }
                fName=leadRecord.FirstName==Null?'':leadRecord.FirstName;
                lName=leadrecord.LastName==Null?'':leadRecord.LastName;
                DriversLicense=leadrecord.Driver_s_License_Number__c==Null?'':leadRecord.Driver_s_License_Number__c;
                bDate=leadRecord.Birth_Date__c==Null?'':leadRecord.Birth_Date__c;
                fullName=leadRecord.Name==Null?'':leadRecord.Name;
                ssn=leadRecord.Social_Security__c==Null?'':leadRecord.Social_Security__c;
                email=leadRecord.Email==Null?'':leadRecord.Email;
                city=leadRecord.City__c==Null?'':leadRecord.City__c;
                state=leadRecord.State__c==Null?'':leadRecord.State__c;
                zipCode=leadRecord.Zip_Code__c==Null?'':leadRecord.Zip_Code__c;
                street=leadRecord.Street__c==Null?'':leadRecord.Street__c;
                phone=leadRecord.Phone==Null?'':leadRecord.Phone;
                bName=leadRecord.Name_of_Child__c==Null?'':leadRecord.Name_of_Child__c;
                // Sep 8 update: In order to clear fields in Client, deleted: Fiduciary_Relationship__c
                // fiduciaryRel=leadRecord.Fiduciary_Relationship__c==Null?'':leadRecord.Fiduciary_Relationship__c;
                firstExposed=leadRecord.When_1st_exposed_used__c==Null?'':leadRecord.When_1st_exposed_used__c;
                lastExposed=leadRecord.When_last_exposed_used__c==Null?'':leadRecord.When_last_exposed_used__c;
                howExposed=leadRecord.How_were_you_exposed_to_Paraquat__c==Null?'':leadRecord.How_were_you_exposed_to_Paraquat__c;
                diagDate=leadRecord.Date_Diagnosed_Injury_Date__c==Null?'':leadRecord.Date_Diagnosed_Injury_Date__c;
                // policyNumber=leadRecord.Homeowners_insurance_policy_number__c==Null?'':leadRecord.Homeowners_insurance_policy_number__c;
                // claimNumber=leadRecord.Homeowners_Insurance_Claim_Number__c==Null?'':leadRecord.Homeowners_Insurance_Claim_Number__c;
                // insuranceCompanyName=leadRecord.Homeowners_insurance_company_name__c==Null?'':leadRecord.Homeowners_insurance_company_name__c;
                dateOfAccident=leadRecord.Date_of_Accident__c==Null?'':String.valueOf(leadRecord.Date_of_Accident__c);
                dateOfIncident=leadRecord.Date_of_Incident__c==Null?'':String.valueOf(leadRecord.Date_of_Incident__c);                
                
                firmIds = [Select name from Account where id =:leadRecord.firm__c];
                system.debug('Yes' + firmIds);
                tempName=firmIds[0].name==Null?'':firmIds[0].name + ' ';
                tempName+=leadRecord.Law_Firm_Group__c==Null?'test':leadRecord.Law_Firm_Group__c+' ';
                tempName+=leadRecord.Campaign_Type__c==Null?'test':leadRecord.Campaign_Type__c;
                
                if (leadRecord.Other_Retainer__c == True) {
                    tempname+=' ' + 'Other';
                }

                system.debug(tempname);
              
            }
            else
            {
                system.debug('clientRecord');
                // Sep 8 update: In order to clear fields in Client, deleted: Fiduciary_Relationship__c, Homeowners_insurance_company_name__c, Homeowners_insurance_policy_number__c
                clientRecord=[select Id, First_Name__c,Driver_s_License_Number__c, Last_Name__c, Birth_Date__c, Name, Social_Security__c, Email__c, 
                              City__c, State__c, Street__c, Phone__c, Name_of_Child__c, Zip_Code__c, 
                              When_1st_exposed_used__c,Date_of_Accident__c,Date_of_Incident__c,
                              When_last_exposed_used__c, How_were_you_exposed_to_Paraquat__c, Date_Diagnosed_Injury_Date__c,
                              Law_Firm_Group__c, Campaign_Type__c, document__c, firm2__c, Other_Retainer__c from Client__c where id=:leadId];
                
                if(clientRecord.document__c!=null && clientRecord.document__c!='')
                {
                    ApiResponse existingDocument=new ApiResponse();
                    existingDocument.statusCode=200;
                    existingDocument.responseBody=clientRecord.document__c;
                    return existingDocument;
                }
                fName=clientRecord.First_Name__c==Null?'':clientRecord.First_Name__c;
                lName=clientRecord.Last_Name__c==Null?'':clientRecord.Last_Name__c;
                bDate=clientRecord.Birth_Date__c==Null?'':clientRecord.Birth_Date__c;
                fullName=clientRecord.Name==Null?'':clientRecord.Name;
                DriversLicense=clientRecord.Driver_s_License_Number__c==Null?'':clientRecord.Driver_s_License_Number__c;
                ssn=clientRecord.Social_Security__c==Null?'':clientRecord.Social_Security__c;
                email=clientRecord.Email__c==Null?'':clientRecord.Email__c;
                city=clientRecord.City__c==Null?'':clientRecord.City__c;
                state=clientRecord.State__c==Null?'':clientRecord.State__c;
                zipCode=clientRecord.Zip_Code__c==Null?'':clientRecord.Zip_Code__c;
                street=clientRecord.Street__c==Null?'':clientRecord.Street__c;
                phone=clientRecord.Phone__c==Null?'':clientRecord.Phone__c;
                bName=clientRecord.Name_of_Child__c==Null?'':clientRecord.Name_of_Child__c;
                // Sep 8 update: In order to clear fields in Client, deleted: Fiduciary_Relationship__c
                // fiduciaryRel=clientRecord.Fiduciary_Relationship__c==Null?'':clientRecord.Fiduciary_Relationship__c;
                firstExposed=clientRecord.When_1st_exposed_used__c==Null?'':clientRecord.When_1st_exposed_used__c;
                lastExposed=clientRecord.When_last_exposed_used__c==Null?'':clientRecord.When_last_exposed_used__c;
                howExposed=clientRecord.How_were_you_exposed_to_Paraquat__c==Null?'':clientRecord.How_were_you_exposed_to_Paraquat__c;
                diagDate=clientRecord.Date_Diagnosed_Injury_Date__c==Null?'':clientRecord.Date_Diagnosed_Injury_Date__c;
                // policyNumber=clientRecord.Homeowners_insurance_policy_number__c==Null?'':clientRecord.Homeowners_insurance_policy_number__c;
                // claimNumber=clientRecord.Homeowners_Insurance_Claim_Number__c==Null?'':clientRecord.Homeowners_Insurance_Claim_Number__c;
                // insuranceCompanyName=clientRecord.Homeowners_insurance_company_name__c==Null?'':clientRecord.Homeowners_insurance_company_name__c;
                dateOfAccident=clientRecord.Date_of_Accident__c==Null?'':String.valueOf(clientRecord.Date_of_Accident__c);
                dateOfIncident=clientRecord.Date_of_Incident__c==Null?'':String.valueOf(clientRecord.Date_of_Incident__c);                
                
                firmIds = [Select name from Account where id =:clientRecord.firm2__c]; 
                
                tempName=firmIds[0].name==Null?'':firmIds[0].name + ' ';
                tempName+=clientRecord.Law_Firm_Group__c==Null?'test':clientRecord.Law_Firm_Group__c+' ';
                tempName+=clientRecord.Campaign_Type__c==Null?'test':clientRecord.Campaign_Type__c;
                
                   if (clientRecord.Other_Retainer__c == True) {
                    tempname+=' ' + 'Other';
                }
                system.debug(tempname);
            }
            tempName=EncodingUtil.urlEncode(tempName,'UTF-8');
            ApiCaller.ApiResponse getTemplateApiCall=ApiCaller.apiCall('https://api.pandadoc.com/public/v1/templates?tag='+tempName,'GET',null,apiHeaders);
            allLogs.add(getTemplateApiCall.apiLog);
            PandaTempIdParser templateIdRes=PandaTempIdParser.parse(getTemplateApiCall.responseBody);
            if(getTemplateApiCall.statusCode==200 && templateIdRes.results.size()!=0)
            {
                String temName=templateIdRes.results[0].name;
                String temId=templateIdRes.results[0].id;
                ApiCaller.ApiResponse templateDetailsApiCall=ApiCaller.apiCall('https://api.pandadoc.com/public/v1/templates/'+temId+'/details','GET',null,apiHeaders);
                allLogs.add(templateDetailsApiCall.apiLog);
                if(templateDetailsApiCall.statusCode==200)
                {
                    PandaTempParser templateApiRes=PandaTempParser.parse(templateDetailsApiCall.responseBody);
                    String documentBody='{"name":"'+temName+'","template_uuid":"'+temId+'","recipients":[{"email":"'+email+'","first_name":"'+fName+'","last_name":"'+lName+
                        '","role":"Client"}';
                    for(PandaTempParser.Roles role:templateApiRes.roles)
                    {
                        if(role.preassigned_person!=Null)
                        {
                            documentBody+=',{"email":"'+role.preassigned_person.email+'"}';
                        }
                    }
                    
                    // Sep 8 update: In order to clear fields in Client, deleted: Fiduciary_Relationship__c
                    // {"name":"Lead.FiduciaryRelationship","value":"'+fiduciaryRel+'"},
                   
                    documentBody+='],"tokens":[{"name":"Lead.FullName","value":"'+fullName+'"},{"name":"Lead.BirthDate","value":"'+bDate+'"},{"name":"Lead.DateSentContract","value":"'+dSent+
                        '"},{"name":"Lead.SocialSecurity","value":"'+ssn+'"},{"name":"Lead.City","value":"'+city+'"},{"name":"Lead.Street","value":"'+street+
                        '"},{"name":"Lead.State","value":"'+state+'"},{"name":"Lead.ZipCode","value":"'+zipCode+'"},{"name":"Lead.Email","value":"'+email+
                        '"},{"name":"Lead.Phone","value":"'+phone+'"},{"name":"Lead.NameOfChild","value":"'+bName+'"},{"name":"Lead.When1stExposedUsed","value":"'+firstExposed+'"},{"name":"Lead.WhenLastExposedUsed","value":"'+lastExposed+
                        '"},{"name":"Lead.HowWereYouExposedToParaquat","value":"'+howExposed+'"},{"name":"Lead.DateDiagnosed","value":"'+diagDate+
                        '"},{"name":"Lead.DateOfAccident","value":"'+dateOfAccident+'"},{"name":"Lead.DateOfIncident","value":"'+dateOfIncident+
                        '"},{"name":"Lead.FirstName","value":"'+fName+'"},{"name":"Lead.LastName","value":"'+lName+'"},{"name":"Lead.DriversLicense","value":"'+DriversLicense+'"}]}';
                    ApiCaller.ApiResponse finalResponse=ApiCaller.apiCall('https://api.pandadoc.com/public/v1/documents','POST',documentBody,apiHeaders);
                    allLogs.add(finalResponse.apiLog);
                    if(finalResponse.statusCode==200 || finalResponse.statusCode==201)
                    {
                        PandaDocIdParser docIdRes=PandaDocIdParser.parse(finalResponse.responseBody);
                        ApiResponse createdDocId=new ApiResponse();
                        createdDocId.statusCode=201;
                        createdDocId.responseBody=docIdRes.id;
                        if(clientRecordId==false)
                        {
                            leadRecord.document__c=docIdRes.id;
                            update leadRecord;
                        }
                        else
                        {
                            clientRecord.document__c=docIdRes.id;
                            update clientRecord;
                        }
                        
                        if(allLogs.size()>0)
                        {
                            insert allLogs;
                        }
                        
                        return createdDocId;
                        
                    }
                    else
                    {
                        ApiResponse errorRes=new ApiResponse();
                        errorRes.statusCode=400;
                        system.debug(finalResponse.responseBody);
                        errorRes.responseBody=finalResponse.responseBody.remove('[').remove(']').remove('{').remove('}');
                        if(allLogs.size()>0)
                        {
                            insert allLogs;
                        }
                        return errorRes;
                        
                    }
                }
                
                else
                {
                    ApiResponse errorRes=new ApiResponse();
                    errorRes.statusCode=400;
                    errorRes.responseBody='Error in getting Template details from PandaDoc Api.';
                    if(allLogs.size()>0)
                    {
                        insert allLogs;
                    }
                    return errorRes;
                    
                }
            }
            else{
                ApiResponse errorRes=new ApiResponse();
                errorRes.statusCode=400;
                errorRes.responseBody=Label.PandaDoc_Template_Error_Message;
                if(allLogs.size()>0)
                {
                    insert allLogs;
                }
                return errorRes;
                
            }
        }
        catch(Exception e)
        {
            List<String> errorEmails=new List<String>();
            errorEmails.add('michael.b@thelegalleads.com');
            Email_Logger.LogError('Error in LeadPandaInt - createDocument','Message: '+e.getMessage()+'<br/>StackTrace: '+e.getStackTraceString(),errorEmails);
            ApiResponse errorRes=new ApiResponse();
            errorRes.statusCode=400;
            errorRes.responseBody='Error in Apex function trying to create Document in PandaDoc';
            return errorRes;
        } 
    }
    
}