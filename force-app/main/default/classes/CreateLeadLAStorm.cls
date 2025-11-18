public class CreateLeadLAStorm
{
    @invocableMethod(label='Create_LeadLAStorm')
    public static void createLeadLAStorm(List<Id> clientId)
    {
        if(System.IsBatch() == false && System.isFuture() == false)
        { 
            // make your future call here 
            createLeadLAStormFuture(clientId);
        }
    }
    @Future(callout=true)
    public static void createLeadLAStormFuture(List<Id> clientId)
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
                // Sep 11: Field(s) deleted due to cleaning up: Homeowners_Insurance_Claim_Number__c
                Client__c currentClient = [Select Type_of_Talc_Cancer_Diagnosed_With__c,Deceased_State__c,Proof_of_Use__c,Where_did_you_buy_product__c,
                                           Zantac_Prescription_Type__c,Type_of_Zant_Cancer__c,Premature_NEC__c,Was_your_child_fed_formula_milk__c,
                                           What_state_used_Zantac_Most__c,Law_Firm_Group__c,Name,Suffix__c,Email__c,Phone__c,Social_Security__c,
                                           Birth_Date__c,Gender__c,Street__c,City__c,State__c,Zip_Code__c,Complications_NEC__c,
                                           Name_of_Claimant_if_calling_for_someone__c,Other_driver_contact_number__c,How_did_you_know_NEC_causes_cancer__c,
                                           Relationship_to_that_person__c,Date_Deceased__c,Emergency_contact_name__c,When_did_you_know_NEC_causes_Cancer__c,
                                           Emergency_contact_phone__c,Emergency_contact_relationship__c,When_1st_exposed_used__c,
                                           Date_received_Implant__c,When_last_exposed_used__c,Date_of_incident__c,
                                           Brief_description_of_damage_done__c,Types_of_roundup_used__c,Type_of_Cancer_diagnosed_with__c,
                                           Date_Diagnosed_Injury_Date__c,Where_diagnosed_name__c,Where_diagnosed_address__c,Diagnosis_NEC__c,
                                           Where_diagnosed_phone__c,Treatment_Date_s__c,Complications_Start_Date__c,
                                           Where_treated_name__c,Where_treated_address__c,Where_treated_phone__c,
                                           Best_Contact_Time__c,Notes__c,Insertion_Order__c,Salesforce_Response__c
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
                
                
                String leadType = 'Storm Damage';
                String subId = 'AQ';
                String Source = 'Legal Leads';
                String channel = 'Unknown';
                String intakeSubID = '7';
                
                String packetSignedTimeStamp = string.valueOfGmt(dTime);
                
                String lawFirm = currentClient.Law_Firm_Group__c==Null?'':currentClient.Law_Firm_Group__c;
                String firstname=fName==Null?'test':fName;
                String lastname=lName==Null?'test':lName;
                String suffix = currentClient.Suffix__c==Null?'':currentClient.Suffix__c;
                String email=currentClient.Email__c==Null?'noemail@noemail.com':currentClient.Email__c;
                String phone=currentClient.Phone__c==Null?'0000000000':currentClient.Phone__c;
                String socialSecurityNumber = currentClient.Social_Security__c==Null?'0000':currentClient.Social_Security__c;
                String dateOfBirth = currentClient.Birth_Date__c==Null?'01/01/1700':currentClient.Birth_Date__c;
                String gender = currentClient.Gender__c==Null?'N/A':currentClient.Gender__c;
                String address = currentClient.Street__c==Null?'N/A':currentClient.Street__c;
                String city=currentClient.City__c==Null?'N/A':currentClient.City__c;
                String state=currentClient.State__c==Null?'N/A':currentClient.State__c;
                String zip=currentClient.Zip_Code__c==Null?'N/A':currentClient.Zip_Code__c;
                String attorney = 'No';
                String fiduciaryName = currentClient.Name_of_Claimant_if_calling_for_someone__c==Null?'N/A':currentClient.Name_of_Claimant_if_calling_for_someone__c;
                String fiduciaryPhone = currentClient.Other_driver_contact_number__c==Null?'N/A':currentClient.Other_driver_contact_number__c;
                String fiduciaryPartyRelationship = currentClient.Relationship_to_that_person__c==Null?'N/A':currentClient.Relationship_to_that_person__c;
                String deceasedDate = currentClient.Date_Deceased__c==Null?'01/01/1700':currentClient.Date_Deceased__c;
                
                //Changing
                
                String emergencyName = currentClient.Emergency_contact_name__c==Null?'N/A':currentClient.Emergency_contact_name__c;
                String emergencyPartyRelationship = currentClient.Emergency_contact_relationship__c==Null?'N/A':currentClient.Emergency_contact_relationship__c;
                String emergencyPhone = currentClient.Emergency_contact_phone__c==Null?'0000000000':currentClient.Emergency_contact_phone__c;
                String propertyLossAddress = address;
                String propertyLossCity = city;
                String propertyLossState = state;
                String propertyLossZip = zip;
                String relatedHurricane = 'Hurricane Ida';
                String lossDate = currentClient.Date_of_incident__c==Null?'01/01/1700':String.valueOf(currentClient.Date_of_incident__c);
                String damage = currentClient.Brief_description_of_damage_done__c==Null?'N/A':currentClient.Brief_description_of_damage_done__c;
                // String insuranceProvider = currentClient.Homeowners_insurance_company_name__c==Null?'N/A':currentClient.Homeowners_insurance_company_name__c;
                // String policyNumber = currentClient.Homeowners_insurance_policy_number__c==Null?'N/A':currentClient.Homeowners_insurance_policy_number__c;
                // String claimNumber = currentClient.Homeowners_Insurance_Claim_Number__c==Null?'N/A':currentClient.Homeowners_Insurance_Claim_Number__c;
                String referenceCode = 'MMAC';
                String bestContactTime1 = currentClient.Best_Contact_Time__c==Null?'N/A':currentClient.Best_Contact_Time__c;
                String agentNotes = currentClient.Notes__c==Null?'N/A':currentClient.Notes__c;
                
                String body = '';
                boolean flag = false;
                
                if(currentContentVersion!=null)
                {
                    String filename = lName + ', ' + firstname + ' - Retainer Medical Authorization.pdf';
                    String mimeType = 'pdf';
                    String content = retainerFileContent64;
                    
                    body = '{"leadType":"' + leadType + '","subId":"' +subId+ '","Source":"'+Source+'","channel":"'+channel+'","intakeSubID":"'+intakeSubID
                        +'","packetSignedTimeStamp":"'+packetSignedTimeStamp+'","lawFirm":"'+lawFirm+'","firstName":"'+firstname+'","lastName":"'+lastname
                        +'","suffix":"'+suffix+'","email":"'+email+'","phone":"'+phone+'","socialSecurityNumber":"'+socialSecurityNumber+'","dateOfBirth":"'+dateOfBirth
                        +'","gender":"'+gender+'","address":"'+address+'","city":"'+city+'","state":"'+state+'","zip":"'+zip+'","attorney":"'+attorney
                        +'","fiduciaryName":"'+fiduciaryName+'","fiduciaryPhone":"'+fiduciaryPhone+'","fiduciaryPartyRelationship":"'+fiduciaryPartyRelationship
                        +'","deceasedDate":"'+deceasedDate+'","emergencyName":"'+emergencyName
                        +'","emergencyPhone":"'+emergencyPhone+'","emergencyPartyRelationship":"'+emergencyPartyRelationship
                        +'","propertyLossAddress":"'+propertyLossAddress+
                        '","propertyLossCity":"'+propertyLossCity+'","propertyLossState":"'+propertyLossState
                        +'","propertyLossZip":"'+propertyLossZip+'","relatedHurricane":"'+relatedHurricane+'","lossDate":"'+ lossDate
                        +'","damage":"'+damage+'", "referenceCode":"'+referenceCode+'","bestContactTime1":"'+bestContactTime1
                        +'","agentNotes":"'+agentNotes+'","attachmentsObject":[{"filename":"'+filename+'","mimetype":"'+mimeType+'","content":"'+content+'"}],';
                    
                    flag = true;
                }
                
                if(flag)
                {
                    String status = 'Signed';
                    
                    String docBody = body + '"status":"'+status+ '"}';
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
            Email_Logger.LogError('Error in CreateLeadLAStorm - createLeadLAStormFuture','Message: '+e.getMessage()+'<br/>StackTrace: '+e.getStackTraceString(),errorEmails);
        }
    }
}