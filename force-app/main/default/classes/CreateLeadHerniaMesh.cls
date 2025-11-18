public class CreateLeadHerniaMesh
{
    @invocableMethod(label='Create_LeadHerniaMesh')
    public static void createLeadHernia(List<Id> clientId)
    {
        if(System.IsBatch() == false && System.isFuture() == false)
        { 
            // make your future call here 
            createLeadHerniaFuture(clientId);
        }
    }
    
    
    @Future(callout=true)
    public static void createLeadHerniaFuture(List<Id> clientId)
    {
        Try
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
                
                
                Client__c currentClient = [Select Law_Firm_Group__c,Name,Suffix__c,Email__c,Phone__c,Social_Security__c,
                                           Birth_Date__c,Gender__c,Street__c,City__c,State__c,Zip_Code__c,
                                           Name_of_Claimant_if_calling_for_someone__c,Other_driver_contact_number__c,
                                           Relationship_to_that_person__c,Date_Deceased__c,Emergency_contact_name__c,
                                           Emergency_contact_phone__c,Emergency_contact_relationship__c,Date_received_Implant__c,
                                           Implant_Manufaturer__c,Implant_Hospital_Name__c,Implant_Hospital_Address__c,Implant_Hospital_Phone__c,
                                           Date_received_revision_or_removal__c,Corrective_Hospital_Name__c,Corrective_Hospital_Address__c,
                                           Corrective_Hospital_Phone__c,Correction_Scheduled__c,When_is_revision_or_removal_scheduled__c,
                                           Complications__c,Best_Contact_Time__c,Notes__c,Salesforce_Response__c from Client__c where id=:currentClientId];
                
                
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
                
                
                String frstname=fName==Null?'test':fName;
                
                
                String leadType = 'Hernia Mesh';
                String subId = 'AQ';
                String Source = 'Legal Leads';
                String channel = 'Unknown';
                String intakeSubID = '7';
                
                String packetSignedTimeStamp = string.valueOfGmt(dTime);
                
                String lawFirm = currentClient.Law_Firm_Group__c==Null?'':currentClient.Law_Firm_Group__c;
                String firsttname=fName==Null?'N/A':fName;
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
                String emergencyName = currentClient.Emergency_contact_name__c==Null?'N/A':currentClient.Emergency_contact_name__c;
                String emergencyPhone = currentClient.Emergency_contact_phone__c==Null?'0000000000':currentClient.Emergency_contact_phone__c;
                String emergencyPartyRelationship = currentClient.Emergency_contact_relationship__c==Null?'N/A':currentClient.Emergency_contact_relationship__c;
                String implant = 'Yes';
                
                
                String implantDate = currentClient.Date_received_Implant__c==Null?'01/01/1700':currentClient.Date_received_Implant__c;
                String totalImplantSurgeries = '3';
                String manufacturer = currentClient.Implant_Manufaturer__c==Null?'N/A':currentClient.Implant_Manufaturer__c;
                String implantHospitalName = currentClient.Implant_Hospital_Name__c==Null?'N/A':currentClient.Implant_Hospital_Name__c;
                String implantHospitalAddress = currentClient.Implant_Hospital_Address__c==Null?'N/A':currentClient.Implant_Hospital_Address__c;
                String implantHospitalPhone = currentClient.Implant_Hospital_Phone__c==Null?'0000000000':currentClient.Implant_Hospital_Phone__c;
                String firstCorrectiveSurgeryDate = currentClient.Date_received_revision_or_removal__c==Null?'01/01/1700':currentClient.Date_received_revision_or_removal__c;
                String firstCorrectiveHospitalName = currentClient.Corrective_Hospital_Name__c==Null?'':currentClient.Corrective_Hospital_Name__c;
                String firstCorrectiveHospitalAddress = currentClient.Corrective_Hospital_Address__c==Null?'':currentClient.Corrective_Hospital_Address__c;
                String firstCorrectiveHospitalPhone = currentClient.Corrective_Hospital_Phone__c==Null?'0000000000':currentClient.Corrective_Hospital_Phone__c;
                String scheduledCorrection = currentClient.Correction_Scheduled__c==Null?'':currentClient.Correction_Scheduled__c;
                String scheduledCorrectionDate = currentClient.When_is_revision_or_removal_scheduled__c==Null?'01/01/1700':currentClient.When_is_revision_or_removal_scheduled__c;
                String complications = currentClient.Complications__c==Null?'N/A':currentClient.Complications__c;
                String bestContactTime1 = currentClient.Best_Contact_Time__c==Null?'N/A':currentClient.Best_Contact_Time__c;
                String agentNotes = currentClient.Notes__c==Null?'N/A':currentClient.Notes__c;
                
                String body = '';
                boolean flag = false;
                
                if(currentContentVersion!=null)
                {
                    String filename = lName + ', ' + frstname + ' - Retainer Medical Authorization.pdf';
                    String mimeType = 'pdf';
                    String content = retainerFileContent64;
                    
                    body = '{"leadType":"' + leadType + '","subId":"' +subId+ '","Source":"'+Source+'","channel":"'+channel+'","intakeSubID":"'+intakeSubID
                        +'","packetSignedTimeStamp":"'+packetSignedTimeStamp+'","lawFirm":"'+lawFirm+'","firstName":"'+firsttname+'","lastName":"'+lastname
                        +'","suffix":"'+suffix+'","email":"'+email+'","phone":"'+phone+'","socialSecurityNumber":"'+socialSecurityNumber+'","dateOfBirth":"'+dateOfBirth
                        +'","gender":"'+gender+'","address":"'+address+'","city":"'+city+'","state":"'+state+'","zip":"'+zip+'","attorney":"'+attorney
                        +'","fiduciaryName":"'+fiduciaryName+'","fiduciaryPhone":"'+fiduciaryPhone+'","fiduciaryPartyRelationship":"'+fiduciaryPartyRelationship
                        +'","deceasedDate":"'+deceasedDate+'","emergencyName":"'+emergencyName+'","emergencyPhone":"'+emergencyPhone+'","emergencyPartyRelationship":"'+
                        emergencyPartyRelationship+'","implant":"'+implant+'","implantDate":"'+implantDate+'","totalImplantSurgeries":"'+totalImplantSurgeries
                        +'","manufacturer":"'+manufacturer+'","implantHospitalName":"'+implantHospitalName+'","implantHospitalAddress":"'+implantHospitalAddress
                        +'","implantHospitalPhone":"'+implantHospitalPhone+'","firstCorrectiveSurgeryDate":"'+firstCorrectiveSurgeryDate+'","firstCorrectiveHospitalName":"'+
                        firstCorrectiveHospitalName+'","firstCorrectiveHospitalAddress":"'+firstCorrectiveHospitalAddress+'","firstCorrectiveHospitalPhone":"'+
                        firstCorrectiveHospitalPhone+'","scheduledCorrection":"'+scheduledCorrection+'","scheduledCorrectionDate":"'+scheduledCorrectionDate
                        +'","complications":"'+complications+'","bestContactTime1":"'+bestContactTime1+'","agentNotes":"'+agentNotes+'","attachmentsObject":[{"filename":"'+filename+
                        '","mimetype":"'+mimeType+'","content":"'+content+'"}],';
                    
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
            Email_Logger.LogError('Error in CreateLeadHerniaMesh - createLeadHerniaFuture','Message: '+e.getMessage()+'<br/>StackTrace: '+e.getStackTraceString(),errorEmails);
        }
    }
}