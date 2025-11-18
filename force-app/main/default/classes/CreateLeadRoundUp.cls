public class CreateLeadRoundUp
{
    @invocableMethod(label='Create_LeadRoundUp')
    public static void createLeadRoundUp(List<Id> clientId)
    {
        if(System.IsBatch() == false && System.isFuture() == false)
        { 
            // make your future call here 
            createLeadRoundUpFuture(clientId);
        }
    }
    @Future(callout=true)
    public static void createLeadRoundUpFuture(List<Id> clientId)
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
                /*   String myString = 'StringToBlob';
Blob myBlob = Blob.valueof(myString);
String retainerFileContent64 = EncodingUtil.base64Encode(myBlob); */
                
                Blob retainerFileContent = currentContentVersion.VersionData;
                String retainerFileContent64 = EncodingUtil.base64Encode(retainerFileContent);
                
                Datetime dTime = currentContentVersion.ContentModifiedDate;
                
                Client__c currentClient = [Select Law_Firm_Group__c,Name,Suffix__c,Email__c,Phone__c,Social_Security__c,
                                           Birth_Date__c,Gender__c,Street__c,City__c,State__c,Zip_Code__c,
                                           Name_of_Claimant_if_calling_for_someone__c,Other_driver_contact_number__c,
                                           Relationship_to_the_Deceased__c,Date_Deceased__c,Emergency_contact_name__c,
                                           Emergency_contact_phone__c,Emergency_contact_relationship__c,When_1st_exposed_used__c,
                                           Date_received_Implant__c,When_last_exposed_used__c,How_frequently_did_you_use_Round_Up__c,
                                           In_what_state_were_you_1st_exposed_to__c,Types_of_roundup_used__c,Type_of_Cancer_diagnosed_with__c,
                                           Date_Diagnosed_Injury_Date__c,Where_diagnosed_name__c,Where_diagnosed_address__c,
                                           Where_diagnosed_phone__c,Type_of_treatment_received__c,Treatment_Date_s__c,
                                           Where_treated_name__c,Where_treated_address__c,Where_treated_phone__c,How_did_you_know_causes_cancer__c,
                                           IP_ADDRESS__c,When_did_you_know_causes_cancer__c,Best_Contact_Time__c,Notes__c,Insertion_Order__c,Best_Contact_Method__c, Salesforce_Response__c
                                           from Client__c where id=:currentClientId];
                
                
                String lstName,fstName,fiduciaryName;
                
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
                    
                    fiduciaryName = currentClient.Name_of_Claimant_if_calling_for_someone__c==Null?'':currentClient.Name_of_Claimant_if_calling_for_someone__c;
                }
                
                
                
                
                String leadType = 'Round Up';
                String subId = 'AQ';
                String source = 'Legal Leads';
                String channel = 'Unknown';
                String intakeSubID = '7';
                String country = 'US';
                
                String timeSent = String.valueOf(Date.today());
                String packetSignedTimeStamp = string.valueOfGmt(dTime);
                
                String signedIpAddress = currentClient.IP_ADDRESS__c==Null?'':currentClient.IP_ADDRESS__c;
                
                String lawFirm = currentClient.Law_Firm_Group__c==Null?'Ameen Law':currentClient.Law_Firm_Group__c;
                String firstname=fstName==Null?'test':fstName;
                String lastname=lstName==Null?'test':lstName;
                String suffix = currentClient.Suffix__c==Null?'':currentClient.Suffix__c;
                String email=currentClient.Email__c==Null?'noemail@noemail.com':currentClient.Email__c;
                String phone=currentClient.Phone__c==Null?'0000000000':currentClient.Phone__c;
                String socialSecurityNumber = currentClient.Social_Security__c==Null?'0000':currentClient.Social_Security__c;
                String dateOfBirth = currentClient.Birth_Date__c==Null?'01/01/1700':currentClient.Birth_Date__c;
                String gender = currentClient.Gender__c==Null?'':currentClient.Gender__c;
                String address = currentClient.Street__c==Null?'':currentClient.Street__c;
                String city=currentClient.City__c==Null?'':currentClient.City__c;
                String state=currentClient.State__c==Null?'':currentClient.State__c;
                String zip=currentClient.Zip_Code__c==Null?'':currentClient.Zip_Code__c;
                String attorney = 'No';
                
                
                String fiduciaryPhone = currentClient.Other_driver_contact_number__c==Null?'':currentClient.Other_driver_contact_number__c;
                String fiduciaryPartyRelationship = currentClient.Relationship_to_the_Deceased__c==Null?'':currentClient.Relationship_to_the_Deceased__c;
                String deceasedDate = currentClient.Date_Deceased__c==Null?'':currentClient.Date_Deceased__c;
                String emergencyName = currentClient.Emergency_contact_name__c==Null?'':currentClient.Emergency_contact_name__c;
                String emergencyPhone = currentClient.Emergency_contact_phone__c==Null?'0000000000':currentClient.Emergency_contact_phone__c;
                String emergencyPartyRelationship = currentClient.Emergency_contact_relationship__c==Null?'':currentClient.Emergency_contact_relationship__c;
                String initialExposure = currentClient.When_1st_exposed_used__c==Null?'01/01/1700':currentClient.When_1st_exposed_used__c;
                String lastExposure = currentClient.When_last_exposed_used__c==Null?'01/01/1700':currentClient.When_last_exposed_used__c;
                String exposureFrequency = currentClient.How_frequently_did_you_use_Round_Up__c==Null?'Daily':currentClient.How_frequently_did_you_use_Round_Up__c;
                
                String initialExposureLocation = currentClient.In_what_state_were_you_1st_exposed_to__c==Null?'':currentClient.In_what_state_were_you_1st_exposed_to__c;
                String usageType = currentClient.Types_of_roundup_used__c==Null?'':currentClient.Types_of_roundup_used__c;
                String diagnosis = currentClient.Type_of_Cancer_diagnosed_with__c==Null?'':currentClient.Type_of_Cancer_diagnosed_with__c;
                String diagnosisDate = currentClient.Date_Diagnosed_Injury_Date__c==Null?'01/01/1700':currentClient.Date_Diagnosed_Injury_Date__c;
                String hospitalName = currentClient.Where_diagnosed_name__c==Null?'':currentClient.Where_diagnosed_name__c;
                String hospitalAddress = currentClient.Where_diagnosed_address__c==Null?'':(currentClient.Where_diagnosed_address__c).escapeJava();
                String hospitalPhone = currentClient.Where_diagnosed_phone__c==Null?'0000000000':currentClient.Where_diagnosed_phone__c;
                String treatment = currentClient.Type_of_treatment_received__c==Null?'':currentClient.Type_of_treatment_received__c;
                String treatmentDate = currentClient.Treatment_Date_s__c==Null?'':currentClient.Treatment_Date_s__c;
                String treatmentFacilityName = currentClient.Where_treated_name__c==Null?'':currentClient.Where_treated_name__c;
                String treatmentFacilityAddress = currentClient.Where_treated_address__c==Null?'':(currentClient.Where_treated_address__c).escapeJava();
                String treatmentFacilityPhone = currentClient.Where_treated_phone__c==Null?'0000000000':currentClient.Where_treated_phone__c;
                String causationKnowledge = currentClient.How_did_you_know_causes_cancer__c==Null?'':currentClient.How_did_you_know_causes_cancer__c;
                String causationKnowledgeStartDate = currentClient.When_did_you_know_causes_cancer__c==Null?'':currentClient.When_did_you_know_causes_cancer__c;
                String bestContactTime1 = currentClient.Best_Contact_Time__c==Null?'':currentClient.Best_Contact_Time__c;
                String insertionOrderNumber = currentClient.Insertion_Order__c==Null?'':currentClient.Insertion_Order__c;
                String bestContactMethod = currentClient.Best_Contact_Method__c==Null?'':currentClient.Best_Contact_Method__c;
                
                
                String agentNotes = currentClient.Notes__c==Null?'':(currentClient.Notes__c).escapeJava();
                
                
                boolean flag = false;
                String body = '';
                if(currentContentVersion!=null)
                {
                    String filename = lastname + ', ' + firstname + ' - Retainer Medical Authorization.pdf';
                    String mimeType = 'pdf';
                    String content = retainerFileContent64;
                    
                    
                    body =  '{"leadType":"' + leadType + '","subId":"' +subId+ '","Source":"'+source+'","channel":"'+channel+'","intakeSubID":"'+intakeSubID +
                        '","timeSent":"'+timeSent+'","lawFirm":"'+lawFirm+'","firstName":"'+firstname+'","lastName":"'+lastname+'","packetSignedTimeStamp":"'+packetSignedTimeStamp+
                        '","insertionOrderNumber":"'+insertionOrderNumber+'","suffix":"'+suffix+'","fiduciaryName":"'+fiduciaryName+'","fiduciaryPhone":"'+fiduciaryPhone+
                        '","signedIpAddress":"'+signedIpAddress+'","socialSecurityNumber":"'+socialSecurityNumber+'","dateOfBirth":"'+dateOfBirth+'","gender":"'+gender+'","deceasedDate":"'+deceasedDate+
                        '","phone":"'+phone+'","email":"'+email+'","address":"'+address+'","city":"'+city+'","state":"'+state+'","zip":"'+zip+'","country":"'+country+'","attorney":"'+attorney+
                        '","initialExposure":"'+initialExposure+'","lastExposure":"'+lastExposure+'","exposureFrequency":"'+exposureFrequency+'","emergencyName":"'+emergencyName+
                        '","emergencyPhone":"'+emergencyPhone+'","emergencyPartyRelationship":"'+emergencyPartyRelationship+'","fiduciaryPartyRelationship":"'+fiduciaryPartyRelationship+
                        '","initialExposureLocation":"'+initialExposureLocation+'","usageType":"'+usageType+'","diagnosis":"'+diagnosis+'","diagnosisDate":"'+diagnosisDate+'","agentNotes":"'+agentNotes+
                        '","hospitalName":"'+hospitalName+'","hospitalAddress":"'+hospitalAddress+'","hospitalPhone":"'+hospitalPhone+'","treatment":"'+treatment+'","treatmentDate":"'+treatmentDate+
                        '","treatmentFacilityName":"'+treatmentFacilityName+'","treatmentFacilityAddress":"'+treatmentFacilityAddress+'","treatmentFacilityPhone":"'+treatmentFacilityPhone+
                        '","causationKnowledge":"'+causationKnowledge+'","causationKnowledgeStartDate":"'+causationKnowledgeStartDate+'","bestContactTime1":"'+bestContactTime1+
                        '","bestContactMethod":"'+bestContactMethod+'","attachmentsObject":[{"filename":"'+filename+'","mimetype":"'+mimeType+'","content":"'+content+'"}],';
                    
                    
                    /*    body =  '{' +'"leadType":"Round Up",'+'"subId":"AQ",'+'"channel":"Unknown",'+'"intakeSubID":"7",'+
'"timeSent":"'+timeSent+'",'+'"lawFirm":"Ameen Law",'+'"packetSignedTimeStamp":"'+packetSignedTimeStamp+'",'+
'"insertionOrderNumber":"'+insertionOrderNumber+'",'+'"signedIpAddress":"'+signedIpAddress+'",'+
'"sourceLeadId":"'+Source+'",'+'"firstName":"'+firstname+'",'+'"lastName":"'+lastname+'",'+
'"socialSecurityNumber":"'+socialSecurityNumber+'",'+'"dateOfBirth":"'+dateOfBirth+'",'+
'"gender":"'+gender+'",'+'"phone":"'+phone+'",'+'"email":"'+email+'",'+'"address":"'+address+'",'+
'"city":"'+city+'",'+'"state":"'+state+'",'+'"zip":"'+zip+'",'+'"country":"'+country+'",'+
'"attorney":"'+attorney+'",'+'"initialExposure":"'+initialExposure+'",'+'"lastExposure":"'+lastExposure+'",'+
'"exposureFrequency":"'+exposureFrequency+'",'+'"initialExposureLocation":"'+initialExposureLocation+'",'+
'"usageType":"'+usageType+'",'+'"diagnosis":"'+diagnosis+'",'+'"diagnosisDate":"'+diagnosisDate+'",'+
'"hospitalName":"'+hospitalName+'",'+'"hospitalAddress":"'+hospitalAddress+'",'+'"hospitalPhone":"'+hospitalPhone+'",'+
'"treatment":"'+treatment+'",'+'"treatmentFacilityName":"'+treatmentFacilityName+'",'+'"treatmentFacilityAddress":"'+treatmentFacilityAddress+'",'+
'"treatmentFacilityPhone":"'+treatmentFacilityPhone+'",'+'"causationKnowledge":"'+causationKnowledge+'",'+
'"causationKnowledgeStartDate":"'+causationKnowledgeStartDate+'",'+'"bestContactTime1":"'+bestContactTime1+'",'+
'"bestContactMethod":"'+bestContactMethod+'",'+'"attachmentsObject":[{"filename":"'+filename+'",' +
'"mimetype":"'+mimeType+'",' +'"content":"'+content+'"}],'; */
                    
                    
                    //                                'causationKnowledge:'+causationKnowledge +
                    //                                'causationKnowledgeStartDate:'+causationKnowledgeStartDate+
                    //                                'bestContactTime1:'+bestContactTime1+
                    //                                'agentNotes:'+agentNotes+
                    //                                'insertionOrderNumber:'+ insertionOrderNumber+
                    
                    //                                'attachmentsObject'+
                    //                                '[{'+
                    //                                'filename'+filename+
                    //                                'mimetype'+mimeType+
                    //                                'content'+content+
                    //                                '}]'+
                    //'}';
                    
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
            Email_Logger.LogError('Error in CreateLeadRoundUp - createLeadRoundUpFuture','Message: '+e.getMessage()+'<br/>StackTrace: '+e.getStackTraceString(),errorEmails);
        }
    }
    
    
    Public static List<String> getNames(String anyName)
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
}