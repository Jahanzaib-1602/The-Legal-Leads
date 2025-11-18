public class CreateCampLejeune
{
    @invocableMethod(label='Create_CampLejeune')
    public static void createCampLejeune(List<Id> clientId)
    {
        if(System.IsBatch() == false && System.isFuture() == false)
        { 
            // make your future call here 
            createCampLejeuneFuture(clientId);
        }
    }
    @Future(callout=true)
    public static void createCampLejeuneFuture(List<Id> clientId)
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
                
                Client__c currentClient = [Select Law_Firm_Group__c,Name,Email__c,Phone__c,Social_Security__c,Convoso_ID__c,When_did_you_hear_about_toxic_water__c,
                                           Birth_Date__c,Gender__c,Street__c,City__c,State__c,Zip_Code__c,Secondary_Diagnosis__c,When_did_you_know_causes_cancer__c,
                                           Name_of_Claimant_if_calling_for_someone__c,Other_driver_contact_number__c,How_did_you_know_NEC_causes_cancer__c,
                                           Relationship_to_that_person__c,Date_Deceased__c,Emergency_contact_name__c,When_did_you_know_NEC_causes_Cancer__c,
                                           Emergency_contact_phone__c,Emergency_contact_relationship__c,When_1st_exposed_used__c,Complications_Start_Date__c,
                                           When_last_exposed_used__c,IP_ADDRESS__c,Diagnosis__c,Date_Diagnosed_Injury_Date__c,Where_diagnosed_name__c,Occupation__c,
                                           Where_diagnosed_address__c,Initial_Exposure_Location__c,Type_of_treatment_received__c,Treatment_Date_s__c,
                                           Where_treated_name__c,Where_treated_address__c,Best_Contact_Time__c,Notes__c,
                                           Salesforce_Response__c,Type__c,VaBenefits__c from Client__c where id=:currentClientId];
                
                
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
                
                String leadType = 'Camp Lejeune';
                String subId = 'AQ';
                String Source = 'Legal Leads';
                String channel = 'Unknown';
                String intakeSubID = '7';
                String attorney = 'No';
                String insertionOrder = '01345';
                String status = 'Signed';
                
                //       String timeSent = String.valueOf(Date.today());
                
                String packetSignedTimeStamp = string.valueOfGmt(dTime);
                //  String sourceLeadId = currentClientId; 
                String sourceLeadId = String.valueOf(currentClient.Convoso_ID__c)==Null?'':String.valueOf(currentClient.Convoso_ID__c);
                String signedIpAddress = currentClient.IP_ADDRESS__c==Null?'':currentClient.IP_ADDRESS__c;
                
                String lawFirm = currentClient.Law_Firm_Group__c==Null?'The Goss Law Firm':currentClient.Law_Firm_Group__c;
                String email=currentClient.Email__c==Null?'noemail@noemail.com':currentClient.Email__c;
                String phone=currentClient.Phone__c==Null?'0000000000':currentClient.Phone__c;
                String socialSecurityNumber = currentClient.Social_Security__c==Null?'0000':currentClient.Social_Security__c;
                // String dateOfBirth = currentClient.Birth_Date__c==Null?'01/01/1001':currentClient.Birth_Date__c;
                String dateOfBirth = currentClient.Birth_Date__c==Null?'01/01/1700':currentClient.Birth_Date__c;
                String gender = currentClient.Gender__c==Null?'N/A':currentClient.Gender__c;
                String address = currentClient.Street__c==Null?'N/A':currentClient.Street__c;
                String city=currentClient.City__c==Null?'N/A':currentClient.City__c;
                String state=currentClient.State__c==Null?'NA':currentClient.State__c;
                String zip=currentClient.Zip_Code__c==Null?'N/A':currentClient.Zip_Code__c;
                //     String country = 'US';
                
                String fiduciaryName = currentClient.Name_of_Claimant_if_calling_for_someone__c==Null?'':currentClient.Name_of_Claimant_if_calling_for_someone__c;
                //    String fiduciaryPhone = currentClient.Other_driver_contact_number__c==Null?'0000000000':currentClient.Other_driver_contact_number__c;
                String fiduciaryPhone = currentClient.Other_driver_contact_number__c==Null?'':currentClient.Other_driver_contact_number__c;
                //    String fiduciaryPartyRelationship = currentClient.Relationship_to_that_person__c==Null?'N/A':currentClient.Relationship_to_that_person__c;
                String fiduciaryPartyRelationship = currentClient.Relationship_to_that_person__c==Null?'':currentClient.Relationship_to_that_person__c;
                //     String deceasedDate = currentClient.Date_Deceased__c==Null?String.valueOf(date.newInstance(1001, 01, 01)):currentClient.Date_Deceased__c;
                String deceasedDate = currentClient.Date_Deceased__c==Null?'01/01/1700':currentClient.Date_Deceased__c;
                
                //Changing
                
                
                //     String emergencyName = currentClient.Emergency_contact_name__c==Null?'N/A':currentClient.Emergency_contact_name__c;
                String emergencyName = currentClient.Emergency_contact_name__c==Null?'':currentClient.Emergency_contact_name__c;
                //       String emergencyPhone = currentClient.Emergency_contact_phone__c==Null?'000000000':currentClient.Emergency_contact_phone__c;
                String emergencyPhone = currentClient.Emergency_contact_phone__c==Null?'':currentClient.Emergency_contact_phone__c;
                //        String emergencyPartyRelationship = currentClient.Emergency_contact_relationship__c==Null?'N/A':currentClient.Emergency_contact_relationship__c;
                String emergencyPartyRelationship = currentClient.Emergency_contact_relationship__c==Null?'':currentClient.Emergency_contact_relationship__c;
                //       String initialExposureLocation = currentClient.Initial_Exposure_Location__c==Null?'N/A':currentClient.Initial_Exposure_Location__c;
                String initialExposureLocation = currentClient.Initial_Exposure_Location__c==Null?'':currentClient.Initial_Exposure_Location__c;
                //      String occupation = currentClient.Occupation__c==Null?'N/A':currentClient.Occupation__c;
                String occupation = currentClient.Occupation__c==Null?'':currentClient.Occupation__c;
                //     String type1 = currentClient.Type__c==Null?'N/A':currentClient.Type__c;
                String type1 = currentClient.Type__c==Null?'':currentClient.Type__c;
                //       String vaBenefits = currentClient.VaBenefits__c==Null?'N/A':currentClient.VaBenefits__c;
                String vaBenefits = currentClient.VaBenefits__c==Null?'':currentClient.VaBenefits__c;
                //        String startDate = currentClient.When_1st_exposed_used__c==Null?String.valueOf(date.newInstance(1001, 01, 01)):currentClient.When_1st_exposed_used__c;
                //        String endDate = currentClient.When_last_exposed_used__c==Null?String.valueOf(date.newInstance(1001, 01, 01)):currentClient.When_last_exposed_used__c;
                String startDate = currentClient.When_1st_exposed_used__c==Null?'01/01/1700':currentClient.When_1st_exposed_used__c;
                String endDate = currentClient.When_last_exposed_used__c==Null?'01/01/1700':currentClient.When_last_exposed_used__c;
                //       String causationKnowledgeStartDate = currentClient.When_did_you_know_NEC_causes_Cancer__c==Null?String.valueOf(date.newInstance(1001, 01, 01)):currentClient.When_did_you_know_NEC_causes_Cancer__c;
                String causationKnowledgeStartDate = String.valueOf(currentClient.When_did_you_hear_about_toxic_water__c)==Null?'01/01/1700':String.valueOf(currentClient.When_did_you_hear_about_toxic_water__c);
                //       String causationKnowledge = currentClient.How_did_you_know_NEC_causes_cancer__c==Null?'N/A':currentClient.How_did_you_know_NEC_causes_cancer__c;
                String causationKnowledge = currentClient.When_did_you_know_causes_cancer__c==Null?'':currentClient.When_did_you_know_causes_cancer__c;
                
                /*       String secondaryDiagnosis = currentClient.Secondary_Diagnosis__c==Null?'N/A':currentClient.Secondary_Diagnosis__c;
String complicationsStartDate = currentClient.Complications_Start_Date__c==Null?'':currentClient.Complications_Start_Date__c;
String diagnosis = currentClient.Diagnosis__c==Null?'N/A':currentClient.Diagnosis__c;
String diagnosisDate = currentClient.Date_Diagnosed_Injury_Date__c==Null?String.valueOf(date.newInstance(1001, 01, 01)):currentClient.Date_Diagnosed_Injury_Date__c;                
String diagnosingFacility = currentClient.Where_diagnosed_name__c==Null?'N/A':currentClient.Where_diagnosed_name__c;
String diagnosisFacilityAddress = currentClient.Where_diagnosed_address__c==Null?'N/A':currentClient.Where_diagnosed_address__c;
String treatment = currentClient.Type_of_treatment_received__c==Null?'':currentClient.Type_of_treatment_received__c;
String treatmentDate = currentClient.Treatment_Date_s__c==Null?String.valueOf(date.newInstance(1001, 01, 01)):currentClient.Treatment_Date_s__c;
String treatmentFacilityName = currentClient.Where_treated_name__c==Null?'N/A':currentClient.Where_treated_name__c;
String treatmentFacilityAddress = currentClient.Where_treated_address__c==Null?'N/A':currentClient.Where_treated_address__c;
String bestContactTime1 = currentClient.Best_Contact_Time__c==Null?'N/A':currentClient.Best_Contact_Time__c;
String agentNotes = currentClient.Notes__c==Null?'N/A':currentClient.Notes__c; 
*/
                
                String diagnosis = currentClient.Diagnosis__c==Null?'':currentClient.Diagnosis__c;
                String diagnosisDate = currentClient.Date_Diagnosed_Injury_Date__c==Null?'01/01/1700':currentClient.Date_Diagnosed_Injury_Date__c;
                String diagnosingFacility = currentClient.Where_diagnosed_name__c==Null?'':currentClient.Where_diagnosed_name__c;
                String diagnosisFacilityAddress = currentClient.Where_diagnosed_address__c==Null?'':currentClient.Where_diagnosed_address__c;
                String treatment = currentClient.Type_of_treatment_received__c==Null?'':currentClient.Type_of_treatment_received__c;
                String treatmentDate = currentClient.Treatment_Date_s__c==Null?'01/01/1700':currentClient.Treatment_Date_s__c;
                String treatmentFacilityName = currentClient.Where_treated_name__c==Null?'':currentClient.Where_treated_name__c;
                String treatmentFacilityAddress = currentClient.Where_treated_address__c==Null?'':currentClient.Where_treated_address__c;
                String bestContactTime1 = currentClient.Best_Contact_Time__c==Null?'':currentClient.Best_Contact_Time__c;
                String agentNotes = currentClient.Notes__c==Null?'N/A':currentClient.Notes__c;
                
                String body = '';
                //   boolean flag = false;
                
                //   if(currentContentVersion!=null)
                //   {
                String filename = lName + '_' + fName + ' - Retainer Medical Authorization.pdf';
                String mimeType = 'pdf';
                String content = retainerFileContent64;
                
                /*        String docBody = '{"leadType":"' + leadType + '","subId":"' +subId+'","channel":"'+channel+'","intakeSubID":"'+intakeSubID+'","signedIpAddress":"'+signedIpAddress
+'","packetSignedTimeStamp":"'+packetSignedTimeStamp+'","lawFirm":"'+lawFirm+'","firstName":"'+fName+'","lastName":"'+lName+'","sourceLeadId":"'+sourceLeadId
+'","email":"'+email+'","phone":"'+phone+'","socialSecurityNumber":"'+socialSecurityNumber+'","dateOfBirth":"'+dateOfBirth
+'","gender":"'+gender+'","address":"'+address+'","city":"'+city+'","state":"'+state+'","zip":"'+zip+'","country":"'+country+'","attorney":"'+attorney
+'","fiduciaryName":"'+fiduciaryName+'","fiduciaryPhone":"'+fiduciaryPhone+'","fiduciaryPartyRelationship":"'+fiduciaryPartyRelationship
+'","deceasedDate":"'+deceasedDate+'","emergencyName":"'+emergencyName+'","timeSent":"'+timeSent+'","insertionOrderNumber":"'+insertionOrder
+'","emergencyPhone":"'+emergencyPhone+'","emergencyPartyRelationship":"'+emergencyPartyRelationship + '","complicationsStartDate":"'+complicationsStartDate
+'","diagnosisDate":"'+diagnosisDate+'","startDate":"'+startDate+'","endDate":"'+endDate+'","initialExposureLocation":"'+initialExposureLocation
+'","diagnosis":"'+ diagnosis+'","diagnosingFacility":"'+diagnosingFacility+'","diagnosisFacilityAddress":"'+diagnosisFacilityAddress+'","occupation":"'+occupation+
+'","treatment":"'+ treatment+'","treatmentDate":"'+treatmentDate+'","treatmentFacilityName":"'+treatmentFacilityName
+'","treatmentFacilityAddress":"'+treatmentFacilityAddress+'","causationKnowledge":"'+causationKnowledge+'","type":"'+type1+'","vaBenefits":"'+vaBenefits
+'","causationKnowledgeStartDate":"'+ causationKnowledgeStartDate +'","bestContactTime1":"'+bestContactTime1
+'","secondaryDiagnosis":"'+secondaryDiagnosis+'","agentNotes":"'+agentNotes
+'","attachmentsObject":[{"filename":"'+filename+'","mimetype":"'+mimeType+'","content":"'+content+'"}],"status":"'+status+ '"}'; */
                
                String docBody = '{"leadType":"' + leadType + '","subId":"' +subId+'","channel":"'+channel+'","intakeSubID":"'+intakeSubID+'","signedIpAddress":"'+signedIpAddress
                    +'","packetSignedTimeStamp":"'+packetSignedTimeStamp+'","lawFirm":"'+lawFirm+'","firstName":"'+fName+'","lastName":"'+lName+'","sourceLeadId":"'+sourceLeadId
                    +'","email":"'+email+'","phone":"'+phone+'","socialSecurityNumber":"'+socialSecurityNumber+'","dateOfBirth":"'+dateOfBirth
                    +'","gender":"'+gender+'","address":"'+address+'","city":"'+city+'","state":"'+state+'","zip":"'+zip+'","attorney":"'+attorney
                    +'","fiduciaryName":"'+fiduciaryName+'","fiduciaryPhone":"'+fiduciaryPhone+'","fiduciaryPartyRelationship":"'+fiduciaryPartyRelationship
                    +'","deceasedDate":"'+deceasedDate+'","emergencyName":"'+emergencyName+'","insertionOrderNumber":"'+insertionOrder
                    +'","emergencyPhone":"'+emergencyPhone+'","emergencyPartyRelationship":"'+emergencyPartyRelationship 
                    +'","diagnosisDate":"'+diagnosisDate+'","startDate":"'+startDate+'","endDate":"'+endDate+'","initialExposureLocation":"'+initialExposureLocation
                    +'","diagnosis":"'+ diagnosis+'","diagnosingFacility":"'+diagnosingFacility+'","diagnosisFacilityAddress":"'+diagnosisFacilityAddress+'","occupation":"'+occupation+
                    +'","treatment":"'+ treatment+'","treatmentDate":"'+treatmentDate+'","treatmentFacilityName":"'+treatmentFacilityName
                    +'","treatmentFacilityAddress":"'+treatmentFacilityAddress+'","causationKnowledge":"'+causationKnowledge+'","type":"'+type1+'","vaBenefits":"'+vaBenefits
                    +'","causationKnowledgeStartDate":"'+ causationKnowledgeStartDate +'","bestContactTime1":"'+bestContactTime1
                    +'","agentNotes":"'+agentNotes
                    +'","attachmentsObject":[{"filename":"'+filename+'","mimetype":"'+mimeType+'","content":"'+content+'"}],"status":"'+status+ '"}';
                
                //        flag = true;
                //    }
                
                //   if(flag)
                //    {
                //       String status = 'Signed';
                
                //     String docBody = body + ;
                System.debug(docBody);
                
                Velawcity_API__mdt metadata = [Select Velawcity_Url__c,Velawcity_Key__c  from Velawcity_API__mdt];
                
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
                
                Integer result = getApiCall.statuscode;
                String resultResponse = getApiCall.responseBody;
                System.debug(resultResponse);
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
            //  }
            //  else
            //  {
            //       System.debug(currentContentVersion);
            //  }
        }
        catch(exception e)
        {
            System.debug('Error : ' + e.getMessage());
            List<String> errorEmails=new List<String>();
            errorEmails.add('exception@logicmount.com');
            errorEmails.add('hasan.ahmed@logicmount.com');
            Email_Logger.LogError('Error in CreateCampLejeune - createCampLejeuneFuture','Message: '+e.getMessage()+'<br/>StackTrace: '+e.getStackTraceString(),errorEmails);
        }
    }
}