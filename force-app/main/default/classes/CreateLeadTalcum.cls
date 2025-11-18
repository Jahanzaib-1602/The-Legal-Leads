public class CreateLeadTalcum
{
    @invocableMethod(label='Create_LeadTalcum')
    public static void createLeadTalcum(List<Id> clientId)
    {
        if(System.IsBatch() == false && System.isFuture() == false)
        { 
            // make your future call here 
            createLeadTalcumFuture(clientId);
        }
    }
    @Future(callout=true)
    public static void createLeadTalcumFuture(List<Id> clientId)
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
                
                Client__c currentClient = [Select Type_of_Talc_Cancer_Diagnosed_With__c,Deceased_State__c,Proof_of_Use__c,Where_did_you_buy_product__c,Zantac_Prescription_Type__c,Type_of_Zant_Cancer__c,
                                           What_state_used_Zantac_Most__c,Law_Firm_Group__c,Name,Suffix__c,Email__c,Phone__c,Social_Security__c,Product_Type__c,
                                           Birth_Date__c,Gender__c,Street__c,City__c,State__c,Zip_Code__c,Tubal_Ligation_If_YES_when__c,Best_Contact_Method__c,
                                           Name_of_Claimant_if_calling_for_someone__c,Other_driver_contact_number__c,IP_ADDRESS__c,Date_of_Talc_Treatment__c,
                                           Relationship_to_that_person__c,Date_Deceased__c,Emergency_contact_name__c,When_did_you_know_powder_causes_cancer__c,
                                           Emergency_contact_phone__c,Emergency_contact_relationship__c,When_1st_exposed_used__c,Type_of_Talc_Treatment__c,
                                           Date_received_Implant__c,When_last_exposed_used__c,How_frequently_did_you_use_Round_Up__c,BRCA_Positive__c,
                                           In_what_state_were_you_1st_exposed_to__c,Types_of_roundup_used__c,Type_of_Cancer_diagnosed_with__c,
                                           Date_Diagnosed_Injury_Date__c,Where_diagnosed_name__c,Where_diagnosed_address__c,States_you_took_Talcum_In__c,
                                           Where_diagnosed_phone__c,Type_of_treatment_received__c,Treatment_Date_s__c,Convoso_ID__c,Date_of_Tubal_Ligation__c,
                                           Where_treated_name__c,Where_treated_address__c,Where_treated_phone__c,How_did_you_know_causes_cancer__c,
                                           When_did_you_know_causes_cancer__c,Best_Contact_Time__c,Notes__c,Insertion_Order__c,Salesforce_Response__c
                                           from Client__c where id=:currentClientId];
                
                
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
                
                
                String leadType = 'Talcum Powder';
                String subId = 'AQ';
                //            String Source = 'Legal Leads';
                String channel = 'Unknown';
                String intakeSubID = '7';
                String timesent = String.valueOf(DateTime.now());
                String lawFirm = 'Excelsior Dynamic';
                String packetSignedTimeStamp = string.valueOfGmt(dTime);
                String insertionOrderNumber ='01052';
                //        String signedIpAddress = currentClient.IP_ADDRESS__c==Null?'':currentClient.IP_ADDRESS__c;
                String sourceLeadId = String.valueOf(currentClient.Convoso_ID__c)==Null?'':String.valueOf(currentClient.Convoso_ID__c);
                String firstName=fName==Null?'test':fName;
                //         String middleName=mName==Null?'test':mName;
                String lastName=lName==Null?'test':lName;
                //          String suffix = currentClient.Suffix__c==Null?'':currentClient.Suffix__c;
                String socialSecurityNumber = currentClient.Social_Security__c==Null?'0000':currentClient.Social_Security__c;
                String dateOfBirth = currentClient.Birth_Date__c==Null?'01/01/1700':currentClient.Birth_Date__c;
                String gender = currentClient.Gender__c==Null?'N/A':currentClient.Gender__c;
                String phone=currentClient.Phone__c==Null?'0000000000':currentClient.Phone__c;
                String email=currentClient.Email__c==Null?'noemail@noemail.com':currentClient.Email__c;
                String address = currentClient.Street__c==Null?'N/A':currentClient.Street__c;
                String city=currentClient.City__c==Null?'N/A':currentClient.City__c;
                String state=currentClient.State__c==Null?'N/A':currentClient.State__c;
                String zip=currentClient.Zip_Code__c==Null?'N/A':currentClient.Zip_Code__c;
                String country = 'US';
                String attorney = 'No';
                //            String deceasedDate = currentClient.Date_Deceased__c==Null?'':currentClient.Date_Deceased__c;
                //            String fiduciaryName = currentClient.Name_of_Claimant_if_calling_for_someone__c==Null?'':currentClient.Name_of_Claimant_if_calling_for_someone__c;
                //            String fiduciaryPhone = currentClient.Other_driver_contact_number__c==Null?'':currentClient.Other_driver_contact_number__c;
                //            String fiduciaryPartyRelationship = currentClient.Relationship_to_that_person__c==Null?'':currentClient.Relationship_to_that_person__c;
                String residentStateDuringUsage = currentClient.States_you_took_Talcum_In__c ==Null?'':currentClient.States_you_took_Talcum_In__c;
                String emergencyName = currentClient.Emergency_contact_name__c==Null?'':currentClient.Emergency_contact_name__c;
                String emergencyPhone = currentClient.Emergency_contact_phone__c==Null?'':currentClient.Emergency_contact_phone__c;
                String emergencyPartyRelationship = currentClient.Emergency_contact_relationship__c==Null?'':currentClient.Emergency_contact_relationship__c;
                String diagnosis = currentClient.Type_of_Talc_Cancer_Diagnosed_With__c==Null?'Ovarian':currentClient.Type_of_Talc_Cancer_Diagnosed_With__c;
                String diagnosisDate = currentClient.Date_Diagnosed_Injury_Date__c==Null?'01/01/1700':currentClient.Date_Diagnosed_Injury_Date__c;
                String treatment = currentClient.Type_of_Talc_Treatment__c==Null?'':currentClient.Type_of_Talc_Treatment__c;
                String treatmentDate = String.valueOf(currentClient.Date_of_Talc_Treatment__c)==Null?'01/01/1700':String.valueOf(currentClient.Date_of_Talc_Treatment__c);
                String startDate = currentClient.When_1st_exposed_used__c==Null?'01/01/1700':currentClient.When_1st_exposed_used__c;
                String endDate = currentClient.When_last_exposed_used__c==Null?'01/01/1700':currentClient.When_last_exposed_used__c;
                //        String usageFrequency = 'Daily';
                String dateOfTreatment = String.valueOf(currentClient.Date_of_Tubal_Ligation__c) ==Null?'01/01/1700':String.valueOf(currentClient.Date_of_Tubal_Ligation__c);
                String brca = currentClient.BRCA_Positive__c==Null?'':currentClient.BRCA_Positive__c;
                String product = currentClient.Product_Type__c==Null?'':currentClient.Product_Type__c;
                String genitalApplication = 'Yes';
                String additionalTreatmentRequired = currentClient.Tubal_Ligation_If_YES_when__c==Null?'':currentClient.Tubal_Ligation_If_YES_when__c;
                String diagnosingFacility = currentClient.Where_diagnosed_name__c==Null?'':currentClient.Where_diagnosed_name__c;
                String diagnosisFacilityAddress = currentClient.Where_diagnosed_address__c==Null?'':currentClient.Where_diagnosed_address__c;
                // String diagnosingPhysicianPhone = currentClient.Where_diagnosed_phone__c==Null?'9999999999':currentClient.Where_diagnosed_phone__c;
                String treatmentFacilityName = currentClient.Where_treated_name__c==Null?'test':currentClient.Where_treated_name__c;
                String treatmentFacilityAddress = currentClient.Where_treated_address__c==Null?'test test':currentClient.Where_treated_address__c;
                //            String treatmentFacilityPhone = currentClient.Where_treated_phone__c==Null?'8787878787':currentClient.Where_treated_phone__c;
                String bestContactTime1 = currentClient.Best_Contact_Time__c==Null?'N/A':currentClient.Best_Contact_Time__c;
                String bestContactMethod = currentClient.Best_Contact_Method__c==Null?'N/A':currentClient.Best_Contact_Method__c;
                String causationKnowledge = currentClient.How_did_you_know_causes_cancer__c==Null?'':currentClient.How_did_you_know_causes_cancer__c;
                //          String causationKnowledgeStartDate = currentClient.When_did_you_know_causes_cancer__c==Null?'08/08/2011':currentClient.When_did_you_know_causes_cancer__c;
                String agentNotes = currentClient.Notes__c==Null?'N/A':currentClient.Notes__c;
                
                
                String body = '';
                boolean flag = false;
                
                if(currentContentVersion!=null)
                {
                    String filename = lName + ', ' + firstname + ' - Retainer Medical Authorization.pdf';
                    String mimeType = 'pdf';
                    String content = retainerFileContent64;
                    
                    /*              body = '{"leadType":"' + leadType + '","subId":"' +subId+ '","Source":"'+Source+'","channel":"'+channel+'","intakeSubID":"'+intakeSubID
+'","packetSignedTimeStamp":"'+packetSignedTimeStamp+'","lawFirm":"'+lawFirm+'","firstName":"'+firstname+'","lastName":"'+lastname
+'","suffix":"'+suffix+'","email":"'+email+'","phone":"'+phone+'","socialSecurityNumber":"'+socialSecurityNumber+'","dateOfBirth":"'+dateOfBirth
+'","gender":"'+gender+'","address":"'+address+'","city":"'+city+'","state":"'+state+'","zip":"'+zip+'","attorney":"'+attorney
+'","fiduciaryName":"'+fiduciaryName+'","fiduciaryPhone":"'+fiduciaryPhone+'","fiduciaryPartyRelationship":"'+fiduciaryPartyRelationship
+'","deceasedDate":"'+deceasedDate+'","residentStateWhenDeceased":"'+residentStateWhenDeceased+'","emergencyName":"'+emergencyName
+'","emergencyPhone":"'+emergencyPhone+'","emergencyPartyRelationship":"'+emergencyPartyRelationship+'","startDate":"'+startDate
+'","endDate":"'+endDate+'","usageFrequency":"'+usageFrequency+'","brca":"'+brca+'","diagnosis":"'+ diagnosis +'","diagnosisDate":"'+diagnosisDate
+'","diagnosisPhysician":"'+diagnosisPhysician+'","diagnosingPhysicianAddress":"'+diagnosingPhysicianAddress+'","diagnosingPhysicianPhone":"'+
diagnosingPhysicianPhone+'","treatment":"'+treatment+'","treatmentDate":"'+treatmentDate+'","treatmentFacilityName":"'+treatmentFacilityName
+'","treatmentFacilityAddress":"'+treatmentFacilityAddress+'","treatmentFacilityPhone":"'+treatmentFacilityPhone+'","causationKnowledge":"'+
causationKnowledge+'","causationKnowledgeStartDate":"'+causationKnowledgeStartDate+'","bestContactTime1":"'+bestContactTime1
+'","agentNotes":"'+agentNotes+'","attachmentsObject":[{"filename":"'+filename+'","mimetype":"'+mimeType+'","content":"'+content+'"}],';   */   
                    
                    body = '{"leadType":"' + leadType + '","subId":"' +subId+ '","channel":"'+channel+'","intakeSubID":"'+intakeSubID +'","timesent":"'+timesent +'","lawFirm":"'+lawFirm
                        +'","packetSignedTimeStamp":"'+packetSignedTimeStamp +'","insertionOrderNumber":"'+insertionOrderNumber
                        +'","sourceLeadId":"'+sourceLeadId+'","firstName":"'+firstname +'","lastName":"'+lastname
                        +'","email":"'+email+'","phone":"'+phone+'","socialSecurityNumber":"'+socialSecurityNumber+'","dateOfBirth":"'+dateOfBirth
                        +'","gender":"'+gender+'","address":"'+address+'","city":"'+city+'","state":"'+state+'","zip":"'+zip +'","country":"'+country+'","attorney":"'+attorney+'","additionalTreatmentRequired":"'+ additionalTreatmentRequired+'","diagnosingFacility":"'+ diagnosingFacility
                        +'","emergencyName":"'+emergencyName+'","diagnosisFacilityAddress":"'+ diagnosisFacilityAddress+'","bestContactTime1":"'+ bestContactTime1
                        +'","emergencyPhone":"'+emergencyPhone+'","emergencyPartyRelationship":"'+emergencyPartyRelationship+'","startDate":"'+startDate
                        +'","endDate":"'+endDate+'","diagnosis":"'+ diagnosis +'","diagnosisDate":"'+diagnosisDate +'","dateOfTreatment":"'+dateOfTreatment
                        +'","treatment":"'+treatment+'","treatmentDate":"'+treatmentDate+'","treatmentFacilityName":"'+treatmentFacilityName+'","genitalApplication":"'+genitalApplication+'","residentStateDuringUsage":"'+ residentStateDuringUsage+'","brca":"'+ brca+'","product":"'+ product+'","bestContactMethod":"'+ bestContactMethod+'","treatmentFacilityAddress":"'+treatmentFacilityAddress
                        +'","causationKnowledge":"'+causationKnowledge+'","agentNotes":"'+agentNotes
                        +'","attachmentsObject":[{"filename":"'+filename+'","mimetype":"'+mimeType+'","content":"'+content+'"}],';  
                    
                    flag = true;
                }
                
                if(flag)
                {
                    String status = 'Signed';
                    
                    String docBody = body + '"status":"'+status+ '"}';
                    System.debug(docBody);
                    
                    Velawcity_API__mdt metadata = [Select Velawcity_Url__c,Velawcity_Key__c from Velawcity_API__mdt];
                    
                    String apiURL = metadata.Velawcity_Url__c;
                    String apiKey = metadata.Velawcity_Key__c;
                    
                    //      String apiURL = 'https://velawcity.secure.force.com/services/apexrest/vcl';
                    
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
            errorEmails.add('exception@logicmount.com');
            errorEmails.add('hasan.ahmed@logicmount.com');
            Email_Logger.LogError('Error in CreateLeadTalcum - createLeadTalcumFuture','Message: '+e.getMessage()+'<br/>StackTrace: '+e.getStackTraceString(),errorEmails);
        }
    }
}