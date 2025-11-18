public class CreateLeadTalcumVelawcity {
    @invocableMethod(label='Create_LeadTalcumVelawcity')
    public static void CreateLeadTalcumVelawcity(List<Id> clientId)
    {
        if(System.IsBatch() == false && System.isFuture() == false)
        { 
            // make your future call here 
            createLeadTalcumVelawcityFuture(clientId);
        }
    }
    @Future(callout=true)
    public static void createLeadTalcumVelawcityFuture(List<Id> clientId)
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
            if(contentVersionList.size()>0){
                currentContentVersion = contentVersionList[0];
            }
            
            if(currentContentVersion!=null)
            {
                Blob retainerFileContent = currentContentVersion.VersionData;
                String retainerFileContent64 = EncodingUtil.base64Encode(retainerFileContent);
                
                Datetime dTime = currentContentVersion.ContentModifiedDate;
                // Sep 11 change: field(s) deleted due to cleaning up: Does_the_Injured_Party_Have_an_Attorney__c
                Client__c currentClient = [Select Type_of_Talc_Cancer_Diagnosed_With__c,
                                           Name,Suffix__c,Email__c,Phone__c,Social_Security__c,Product_Type__c,
                                           Birth_Date__c,Gender__c,Street__c,City__c,State__c,Zip_Code__c,Best_Contact_Method__c,
                                           Name_of_Claimant_if_calling_for_someone__c,Other_driver_contact_number__c,IP_ADDRESS__c,Treatment_Date_s__c,
                                           Relationship_to_that_person__c,Date_Deceased__c,Emergency_contact_name__c,
                                           Emergency_contact_phone__c,Emergency_contact_relationship__c,When_1st_exposed_used__c,Type_of_treatment_received__c,
                                           When_last_exposed_used__c,Alternate_Name__c,Name_of_Medical_Provider_Doctor__c,
                                           Date_Diagnosed_Injury_Date__c,Where_diagnosed_address__c,States_you_took_Talcum_In__c,
                                           Convoso_ID__c,BRCA_Positive__c,Where_diagnosed_name__c,Relationship_to_the_Deceased__c,
                                           Where_treated_name__c,Where_treated_address__c,How_did_you_know_powder_causes_cancer__c,
                                           When_did_you_know_causes_cancer__c,Best_Contact_Time__c,Notes__c,Salesforce_Response__c,
                                           Claimant_Age_At_Diagnosis__c, How_frequently_did_you_use_Talcum_Powder__c
                                           from Client__c where id=:currentClientId];
                
                
                String lstName,fstName,fiduciaryName,phone,fiduciaryPhone;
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
                    fiduciaryName = currentClient.Name==Null?'':currentClient.Name;
                    fiduciaryPhone = currentClient.Phone__c==Null?'':currentClient.Phone__c;
                    phone = currentClient.Phone__c==Null?'000000000':currentClient.Phone__c;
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
                    fiduciaryPhone = '';
                    fiduciaryName = currentClient.Name_of_Claimant_if_calling_for_someone__c==Null?'':currentClient.Name_of_Claimant_if_calling_for_someone__c;
                    phone = currentClient.Phone__c==Null?'000000000':currentClient.Phone__c;
                }                
                
                
                String leadType = 'Talcum Powder';
                String subId = 'AQ';
                String channel = 'Unknown';
                String intakeSubID = '7';
                String timesent = String.valueOf(DateTime.now());
                String lawFirm = 'Neeley Law';
                String packetSignedTimeStamp = string.valueOfGmt(dTime);
                String insertionOrderNumber ='02290';
                String signedIpAddress = currentClient.IP_ADDRESS__c==Null?'':currentClient.IP_ADDRESS__c;
                String sourceLeadId = String.valueOf(currentClient.Convoso_ID__c)==Null?'':String.valueOf(currentClient.Convoso_ID__c);
                String firstName=fstName==Null?'test':fstName;
                //String middleName=mName==Null?'test':mName;
                String lastName=lstName==Null?'test':lstName;
                String suffix = currentClient.Suffix__c==Null?'':currentClient.Suffix__c;
                String socialSecurityNumber = currentClient.Social_Security__c==Null?'0000':currentClient.Social_Security__c;
                String dateOfBirth = !checkDate(currentClient.Birth_Date__c)?'01/01/1700':currentClient.Birth_Date__c;
                String gender = currentClient.Gender__c==Null?'N/A':currentClient.Gender__c;
                //String phone=currentClient.Phone__c==Null?'0000000000':currentClient.Phone__c;
                //String alternatePhone = '0000000000';
                String email=currentClient.Email__c==Null?'noemail@noemail.com':currentClient.Email__c;
                String address = currentClient.Street__c==Null?'N/A':currentClient.Street__c;
                String city=currentClient.City__c==Null?'N/A':currentClient.City__c;
                String state=currentClient.State__c==Null?'NA':currentClient.State__c;
                String zip=currentClient.Zip_Code__c==Null?'N/A':currentClient.Zip_Code__c;
                String country = 'US';
                String attorney = 'No';
                String brca = currentClient.BRCA_Positive__c==Null?'':currentClient.BRCA_Positive__c;
                String deceasedDate = !checkDate(currentClient.Date_Deceased__c)?'01/01/1700':currentClient.Date_Deceased__c;
                String bestContactMethod = currentClient.Best_Contact_Method__c==Null?'':currentClient.Best_Contact_Method__c;
                String bestContactTime1 = currentClient.Best_Contact_Time__c==Null?'':currentClient.Best_Contact_Time__c;
                String alternateName =currentClient.Alternate_Name__c==Null?'':currentClient.Alternate_Name__c;                          
                //String fiduciaryName = currentClient.Name_of_Claimant_if_calling_for_someone__c==Null?'':currentClient.Name_of_Claimant_if_calling_for_someone__c;
                //String fiduciaryPhone = currentClient.Other_driver_contact_number__c==Null?'':currentClient.Other_driver_contact_number__c;
                String fiduciaryPartyRelationship = currentClient.Relationship_to_the_Deceased__c==Null?'':currentClient.Relationship_to_the_Deceased__c;
                String emergencyName = currentClient.Emergency_contact_name__c==Null?'':currentClient.Emergency_contact_name__c;
                String emergencyPhone = currentClient.Emergency_contact_phone__c==Null?'':currentClient.Emergency_contact_phone__c;
                String emergencyPartyRelationship = currentClient.Emergency_contact_relationship__c==Null?'':currentClient.Emergency_contact_relationship__c;
                String startDate = !checkDate(currentClient.When_1st_exposed_used__c)?'01/01/1700':currentClient.When_1st_exposed_used__c;
                String endDate = !checkDate(currentClient.When_last_exposed_used__c)?'01/01/1700':currentClient.When_last_exposed_used__c;
                String usageFrequency =currentClient.How_frequently_did_you_use_Talcum_Powder__c==Null?'Daily':currentClient.How_frequently_did_you_use_Talcum_Powder__c;
                String product = currentClient.Product_Type__c==Null?'':currentClient.Product_Type__c;       
                String residentStateDuringUsage = currentClient.States_you_took_Talcum_In__c ==Null?'':currentClient.States_you_took_Talcum_In__c;                         
                String diagnosis = currentClient.Type_of_Talc_Cancer_Diagnosed_With__c==Null?'':currentClient.Type_of_Talc_Cancer_Diagnosed_With__c;
                String diagnosisDate = !checkDate(currentClient.Date_Diagnosed_Injury_Date__c)?'01/01/1700':currentClient.Date_Diagnosed_Injury_Date__c;                
                String diagnosingFacility = currentClient.Where_diagnosed_name__c==Null?'':currentClient.Where_diagnosed_name__c;                
                String diagnosisFacilityAddress = currentClient.Where_diagnosed_address__c==Null?'':(currentClient.Where_diagnosed_address__c).escapeJava();
                String diagnosisAge = currentClient.Claimant_Age_At_Diagnosis__c ==Null?'':currentClient.Claimant_Age_At_Diagnosis__c;
                String diagnosingPhysician = currentClient.Name_of_Medical_Provider_Doctor__c==Null?'':currentClient.Name_of_Medical_Provider_Doctor__c;                
                String treatment = currentClient.Type_of_treatment_received__c==Null?'':currentClient.Type_of_treatment_received__c;
                String treatmentDate = !checkDate(currentClient.Treatment_Date_s__c)?'01/01/1700':currentClient.Treatment_Date_s__c;
                String treatmentFacilityName = currentClient.Where_treated_name__c==Null?'':currentClient.Where_treated_name__c;
                String treatmentFacilityAddress = currentClient.Where_treated_address__c==Null?'':(currentClient.Where_treated_address__c).escapeJava();
                String causationKnowledge = currentClient.How_did_you_know_powder_causes_cancer__c==Null?'':currentClient.How_did_you_know_powder_causes_cancer__c;
                String causationKnowledgeStartDate = !checkDate(currentClient.When_did_you_know_causes_cancer__c)?'01/01/1700':currentClient.When_did_you_know_causes_cancer__c;
                String agentNotes = currentClient.Notes__c==Null?'N/A':(currentClient.Notes__c).escapeJava();

                
                
                String body = '';
                boolean flag = false;
                JSONGenerator gen = JSON.createGenerator(true);
                if(currentContentVersion!=null)
                {
                    String filename = lastName + ', ' + firstname + ' - Retainer Medical Authorization.pdf';
                    String mimeType = 'pdf';
                    String content = retainerFileContent64;


                    gen.writeStartObject();
                        gen.writeStringField('leadType', leadType);
                        gen.writeStringField('subId', subId);
                        gen.writeStringField('channel', channel );
                        gen.writeStringField('intakeSubID', intakeSubID);
                        gen.writeStringField('timeSent', timeSent);
                        gen.writeStringField('lawFirm', lawFirm);
                        gen.writeStringField('packetSignedTimeStamp', packetSignedTimeStamp);
                        gen.writeStringField('insertionOrderNumber', insertionOrderNumber);
                        gen.writeStringField('signedIpAddress', signedIpAddress);
                        gen.writeStringField('sourceLeadId', sourceLeadId);
                        gen.writeStringField('firstName', firstName);
                        gen.writeStringField('lastName', lastName);
                        gen.writeStringField('suffix', suffix);
                        gen.writeStringField('socialSecurityNumber', socialSecurityNumber);
                        gen.writeStringField('dateOfBirth', dateOfBirth);
                        gen.writeStringField('gender', gender);
                        gen.writeStringField('phone', phone);
                        gen.writeStringField('email', email);
                        gen.writeStringField('address', address);
                        gen.writeStringField('city', city);
                        gen.writeStringField('state', state);
                        gen.writeStringField('zip', zip);
                        gen.writeStringField('country', country);
                        gen.writeStringField('attorney', attorney);
                        gen.writeStringField('brca', brca);
                        gen.writeStringField('deceasedDate', deceasedDate);
                        gen.writeStringField('fiduciaryName', fiduciaryName);
                        gen.writeStringField('fiduciaryPhone', fiduciaryPhone);
                        gen.writeStringField('fiduciaryPartyRelationship', fiduciaryPartyRelationship);
                        gen.writeStringField('emergencyName', emergencyName);
                        gen.writeStringField('emergencyPhone', emergencyPhone);
                        gen.writeStringField('emergencyPartyRelationship', emergencyPartyRelationship);
                        gen.writeStringField('diagnosis', diagnosis);
                        gen.writeStringField('diagnosisFacilityAddress', diagnosisFacilityAddress);
                        gen.writeStringField('diagnosingFacility', diagnosingFacility);
                        gen.writeStringField('diagnosisDate', diagnosisDate);
                        gen.writeStringField('diagnosisAge', diagnosisAge);
                        gen.writeStringField('treatment', treatment);
                        gen.writeStringField('treatmentDate', treatmentDate);
                        gen.writeStringField('alternateName', alternateName);
                        gen.writeStringField('product', product);
                        gen.writeStringField('usageFrequency', usageFrequency);
                        gen.writeStringField('startDate', startDate);
                        gen.writeStringField('endDate', endDate);
                        gen.writeStringField('residentStateDuringUsage', residentStateDuringUsage);
                        gen.writeStringField('diagnosingPhysician', diagnosingPhysician);
                        gen.writeStringField('treatmentFacilityName', treatmentFacilityName);
                        gen.writeStringField('treatmentFacilityAddress', treatmentFacilityAddress);
                        gen.writeStringField('causationKnowledge', causationKnowledge);
                        gen.writeStringField('causationKnowledgeStartDate', causationKnowledgeStartDate);
                        gen.writeStringField('bestContactTime1', bestContactTime1);
                        gen.writeStringField('agentNotes', agentNotes);
                        gen.writeStringField('bestContactMethod', bestContactMethod);
                        gen.writeFieldName('attachmentsObject');
                        gen.writeStartArray();
                            gen.writeStartObject();
                                gen.writeStringField('filename', filename);
                                gen.writeStringField('mimetype', mimeType);
                                gen.writeStringField('content', content);
                            gen.writeEndObject();
                        gen.writeEndArray(); 





                    flag = true;
                }
                
                if(flag)
                {
                    String status = 'Signed';
                    
                    //String docBody = body + '"status":"'+ status.escapeJava() + '"}';
                    ////////////////////////////////////////////
                    gen.writeStringField('status', status);
                    gen.writeEndObject();
                    String docBody = gen.getAsString();
                    System.debug(docBody);
                    
                    Velawcity_API__mdt metadata = [Select Velawcity_Url__c,Velawcity_Key__c from Velawcity_API__mdt];
                    
                    String apiURL = metadata.Velawcity_Url__c;
                    String apiKey = metadata.Velawcity_Key__c;
                    
                    //       String apiURL = 'https://lead-services.azure-api.net/create/lead';
                    
                    Map<String,String> pHeader = new Map<String,String>();
                    
                    pHeader.put('content-type','application/json');
                    pHeader.put('Ocp-Apim-Subscription-Key',apiKey);
                    
                    ApiCaller.ApiResponse getApiCall=ApiCaller.apiCall(apiURL,'POST',docBody,pHeader);
                    apiLogs.add(getApiCall.apiLog);
                    System.debug(getApiCall);
                    System.debug('Response Body : ' + getApiCall.responseBody);
                    
                    Integer result = getApiCall.statuscode;
                    String resultResponse = getApiCall.responseBody;
                    String leadId;
                    
                    JSONParser parser = JSON.createParser(resultResponse);
                    while (parser.nextToken() != null) {
                        if ((parser.getCurrentToken() == JSONToken.FIELD_NAME) && 
                            (parser.getText() == 'leadID')) {
                                parser.nextToken();
                                leadId = parser.gettext();
                            }
                    }
                    system.debug(leadId);
                    
                    currentClient.Salesforce_Response__c = leadId;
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
            // errorEmails.add('exception@logicmount.com');
            // errorEmails.add('hasan.ahmed@logicmount.com');
            errorEmails.add('michael.b@thelegalleads.com');            
            errorEmails.add('ronald.n@thelegalleads.com');
            Email_Logger.LogError('Error in CreateLeadTalcumVelawcity - CreateLeadTalcumVelawcityFuture','Message: '+e.getMessage()+'<br/>StackTrace: '+e.getStackTraceString(),errorEmails);
        }
    }

    public static List<String> getNames(String anyName)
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

    static Boolean checkDate(String toDate)
    {
        try{
            Date getDate = Date.parse(toDate);
            return true;
        }
        catch(Exception e)
        {
            return false;
        }
    }
}