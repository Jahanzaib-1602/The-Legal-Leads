public class LegalCallsHairProduct
{
    public static final String BOUNDARY = '----FormBoundary4Amf13kZd';
    public static final String EXTRABOUNDARY = '--' + BOUNDARY;

    @invocableMethod(label='LegalCalls_HairProduct')
    public static void legalCallsHairProduct(List<Id> clientId)
    {
        if(System.IsBatch() == false && System.isFuture() == false)
        { 
            // make your future call here 
            legalCallsHairProductFuture(clientId);
        }
    }
    @Future(callout=true)
    public static void legalCallsHairProductFuture(List<Id> clientId)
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
            if(contentVersionList.size()>0)
            {
                currentContentVersion = contentVersionList[0];
            }
            
            if(currentContentVersion!=null)
            {
                
                Blob retainerFileContent = currentContentVersion.VersionData;
                //         String retainerFileContent64 = EncodingUtil.base64Encode(retainerFileContent);
                
                Datetime dTime = currentContentVersion.ContentModifiedDate; 
                
                Client__c currentClient = [Select Name,Email__c,Phone__c,List_of_Hair_Products_Used__c,
                                           Birth_Date__c,Gender__c,Street__c,City__c,State__c,Zip_Code__c,Spouses_Name__c,City_Diagnosed_in__c,
                                           Name_of_Claimant_if_calling_for_someone__c,Relationship_to_the_Deceased__c,Date_Deceased__c,Emergency_contact_name__c,Deceased__c,State_Diagnosed_In__c,
                                           Emergency_contact_phone__c,Emergency_contact_relationship__c,When_1st_exposed_used__c,Claimant_Age_At_Diagnosis__c,
                                           When_last_exposed_used__c,Calling_for_yourself_or_someone_else__c,Qualifier_Recording__c,How_often_did_you_use_this_product__c,
                                           In_what_state_were_you_1st_exposed_to__c,Where_was_the_product_used__c,Type_of_Cancer_Diagnosed_with_Hair_Produ__c,
                                           Date_Diagnosed_Injury_Date__c,Where_diagnosed_name__c,Where_diagnosed_address__c,Deceased_City__c,State_Diagnosed__c,
                                           Where_diagnosed_phone__c,Type_of_treatment_received__c,Treatment_Date_s__c,Deceased_State__c,Cause_of_Death__c,
                                           Where_treated_name__c,Where_treated_address__c,Where_treated_phone__c,How_did_you_know_causes_cancer__c,
                                           When_did_you_know_causes_cancer__c,Best_Contact_Time__c,Notes__c,Best_Contact_Method__c, Legal_Calls_Response__c
                                           from Client__c where id=:currentClientId];
                
                
                String lstName,fstName,nameOfCaller;
                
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
                    nameOfCaller = currentClient.Name==Null?'':currentClient.Name;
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
                    
                    nameOfCaller = currentClient.Name_of_Claimant_if_calling_for_someone__c==Null?'':currentClient.Name_of_Claimant_if_calling_for_someone__c;
                }              
                
                
                String leadProvider = 'Express Marketing';
                String hear = 'Express Marketing';
                String caseType = '422 - Stephen Mitchell Hair Straightener - 35';
                
                String firstname=fstName==Null?'test':fstName;
                String lastname=lstName==Null?'test':lstName;
                String fullname = firstname + ' ' + lastname;
                String gender;
                if(currentClient.Gender__c!=Null)
                {
                    if(currentClient.Gender__c=='Male')
                    {
                        gender = 'M';
                    }
                    if(currentClient.Gender__c=='Female')
                    {
                        gender = 'F';
                    }
                }
                else
                {
                    gender='';
                }
                //     Date dateOfBirth = currentClient.Birth_Date__c==Null?Date.newInstance(1700, 01, 01):checkDate(currentClient.Birth_Date__c);
                String dateOfBirth = currentClient.Birth_Date__c==Null?'01/01/1700':checkDate(String.valueOf(currentClient.Birth_Date__c));
                String street = currentClient.Street__c==Null?'':currentClient.Street__c;
                String city=currentClient.City__c==Null?'':currentClient.City__c;
                String state=currentClient.State__c==Null?'':currentClient.State__c;
                String zip=currentClient.Zip_Code__c==Null?'':currentClient.Zip_Code__c;
                String country = 'US';
                //  String address = street + ' ' + city + ' ' + state + ' ' + zip + ' ' + country;
                String phone=currentClient.Phone__c==Null?'000000000':currentClient.Phone__c;
                String primaryemail=currentClient.Email__c==Null?'noemail@noemail.com':currentClient.Email__c;
                String bestContactTime1 = currentClient.Best_Contact_Time__c==Null?'':currentClient.Best_Contact_Time__c;
                String bestContactMethod = currentClient.Best_Contact_Method__c==Null?'':currentClient.Best_Contact_Method__c;
                String textYou = 'Yes';
                String nameOfSpouse = currentClient.Spouses_Name__c==Null?'':currentClient.Spouses_Name__c;
                String emergencyName = currentClient.Emergency_contact_name__c==Null?'':currentClient.Emergency_contact_name__c;
                String emergencyPhone = currentClient.Emergency_contact_phone__c==Null?'':currentClient.Emergency_contact_phone__c;
                String emergencyPartyRelationship = currentClient.Emergency_contact_relationship__c==Null?'':currentClient.Emergency_contact_relationship__c;
                String callingFor = currentClient.Calling_for_yourself_or_someone_else__c==Null?'':currentClient.Calling_for_yourself_or_someone_else__c;
                String callerRelationship = currentClient.Relationship_to_the_Deceased__c==Null?'':currentClient.Relationship_to_the_Deceased__c;
                String deceased = currentClient.Deceased__c==Null?'':currentClient.Deceased__c;
                String dateDeceased = currentClient.Date_Deceased__c==Null?'01/01/1700':checkDate(currentClient.Date_Deceased__c);
                String stateDeceased = currentClient.Deceased_State__c==Null?'':currentClient.Deceased_State__c;
                String cityDeceased = currentClient.Deceased_City__c==Null?'':currentClient.Deceased_City__c;
                String causeOfDeath = currentClient.Cause_of_Death__c==Null?'':currentClient.Cause_of_Death__c;
                String listOfProduct = currentClient.List_of_Hair_Products_Used__c==Null?'':currentClient.List_of_Hair_Products_Used__c;
                String doYouKnow = 'Yes';
                String whereWasProductUsed = currentClient.Where_was_the_product_used__c==Null?'':currentClient.Where_was_the_product_used__c;
                String startDate = currentClient.When_1st_exposed_used__c==Null?'01/01/1700':checkDate(currentClient.When_1st_exposed_used__c);
                String endDate = currentClient.When_last_exposed_used__c==Null?'01/01/1700':checkDate(currentClient.When_last_exposed_used__c);
                String usedStraightening = currentClient.How_often_did_you_use_this_product__c==Null?'':currentClient.How_often_did_you_use_this_product__c;
                String haveYouBeenDiagnosed = currentClient.Type_of_Cancer_Diagnosed_with_Hair_Produ__c==Null?'':currentClient.Type_of_Cancer_Diagnosed_with_Hair_Produ__c;
                String ageAtDiagnosis=currentClient.Claimant_Age_At_Diagnosis__c==Null?'':currentClient.Claimant_Age_At_Diagnosis__c;
                String dateDiagnosed = currentClient.Date_Diagnosed_Injury_Date__c==Null?'01/01/1700':checkDate(currentClient.Date_Diagnosed_Injury_Date__c);
                String stateDiagnosedIn = currentClient.State_Diagnosed_In__c==Null?'':currentClient.State_Diagnosed_In__c;
                String cityDiagnosedIn = currentClient.City_Diagnosed_in__c==Null?'':currentClient.City_Diagnosed_in__c;
                String stateDiagnosed = currentClient.State_Diagnosed__c==Null?'':currentClient.State_Diagnosed__c;
                String whereDiagnosedName = currentClient.Where_diagnosed_name__c==Null?'':currentClient.Where_diagnosed_name__c;
                String whereDiagnosedAddress = currentClient.Where_diagnosed_address__c==Null?'':(currentClient.Where_diagnosed_address__c).escapeJava();
                String whereDiagnosedPhone = currentClient.Where_diagnosed_phone__c==Null?'0000000000':currentClient.Where_diagnosed_phone__c;
                String treatmentDate = currentClient.Treatment_Date_s__c==Null?'01/01/1700':checkDate(currentClient.Treatment_Date_s__c);
                String treatmentFacilityName = currentClient.Where_treated_name__c==Null?'':currentClient.Where_treated_name__c;
                String treatmentFacilityAddress = currentClient.Where_treated_address__c==Null?'':(currentClient.Where_treated_address__c).escapeJava();
                String treatmentFacilityPhone = currentClient.Where_treated_phone__c==Null?'0000000000':currentClient.Where_treated_phone__c;
                String whenDidYouFirstRealize  = currentClient.When_did_you_know_causes_cancer__c==Null?'':currentClient.When_did_you_know_causes_cancer__c;
                String makeThatConnection = currentClient.How_did_you_know_causes_cancer__c==Null?'':currentClient.How_did_you_know_causes_cancer__c;
                String callRecording = currentClient.Qualifier_Recording__c==Null?'':currentClient.Qualifier_Recording__c;
                String notes = currentClient.Notes__c==Null?'':(currentClient.Notes__c).escapeJava();
                
                
                boolean flag = false;
                String body = '';
                String filename = lastname + ', ' + firstname + ' - Retainer Medical Authorization.pdf';
                
                if(currentContentVersion!=null)
                {
                    String mimeType = 'pdf';
                    //      String content = retainerFileContent64;
                    
                    
                    body = '&LeadProvider=' + EncodingUtil.urlEncode(leadProvider,'UTF-8') + 
                        '&Hear=' +EncodingUtil.urlEncode(hear,'UTF-8')+ 
                        '&CaseType='+EncodingUtil.urlEncode(caseType,'UTF-8')+
                        '&FullName='+EncodingUtil.urlEncode(fullname,'UTF-8')+
                        '&Default22='+EncodingUtil.urlEncode(gender,'UTF-8')+
                        '&DOB='+EncodingUtil.urlEncode(dateOfBirth,'UTF-8')+
                        '&Address1='+EncodingUtil.urlEncode(street,'UTF-8')+
                        '&City='+EncodingUtil.urlEncode(city,'UTF-8')+
                        '&State='+EncodingUtil.urlEncode(state,'UTF-8')+
                        '&Zip='+EncodingUtil.urlEncode(zip,'UTF-8')+
                        '&Country='+EncodingUtil.urlEncode(country,'UTF-8')+
                        '&CellPhone='+EncodingUtil.urlEncode(phone,'UTF-8')+
                        '&Email1='+EncodingUtil.urlEncode(primaryemail,'UTF-8')+
                        '&Default19='+EncodingUtil.urlEncode(bestContactTime1,'UTF-8')+
                        '&ContactMethod='+EncodingUtil.urlEncode(bestContactMethod,'UTF-8')+
                        '&Custom567='+EncodingUtil.urlEncode(textYou,'UTF-8')+
                        '&Custom568='+EncodingUtil.urlEncode(nameOfSpouse,'UTF-8')+
                        '&Custom569='+EncodingUtil.urlEncode(emergencyName,'UTF-8')+
                        '&Custom570='+EncodingUtil.urlEncode(emergencyPartyRelationship,'UTF-8')+
                        '&Custom571='+EncodingUtil.urlEncode(emergencyPhone,'UTF-8')+
                        '&Custom572='+EncodingUtil.urlEncode(callingFor,'UTF-8')+
                        '&Custom573='+EncodingUtil.urlEncode(nameOfCaller,'UTF-8')+
                        '&Custom574='+EncodingUtil.urlEncode(callerRelationship,'UTF-8')+
                        '&Custom575='+EncodingUtil.urlEncode(deceased,'UTF-8')+
                        '&Default91='+EncodingUtil.urlEncode(dateDeceased,'UTF-8')+
                        '&Custom576='+EncodingUtil.urlEncode(stateDeceased,'UTF-8')+
                        '&Custom577='+EncodingUtil.urlEncode(cityDeceased,'UTF-8')+
                        '&Custom578='+EncodingUtil.urlEncode(causeOfDeath,'UTF-8')+
                        '&Custom579='+EncodingUtil.urlEncode(listOfProduct,'UTF-8')+
                        '&Custom580='+EncodingUtil.urlEncode(doYouKnow,'UTF-8')+
                        '&Custom581='+EncodingUtil.urlEncode(whereWasProductUsed,'UTF-8')+
                        '&Custom582='+EncodingUtil.urlEncode(startDate,'UTF-8')+
                        '&Custom583='+EncodingUtil.urlEncode(endDate,'UTF-8')+ 
                        '&Custom584='+EncodingUtil.urlEncode(usedStraightening,'UTF-8')+ 
                        '&Custom585='+EncodingUtil.urlEncode(haveYouBeenDiagnosed,'UTF-8')+
                        '&Custom586='+EncodingUtil.urlEncode(ageAtDiagnosis,'UTF-8')+
                        '&Custom587='+EncodingUtil.urlEncode(dateDiagnosed,'UTF-8')+
                        '&Custom588='+EncodingUtil.urlEncode(cityDiagnosedIn,'UTF-8')+
                        '&Custom589='+EncodingUtil.urlEncode(stateDiagnosedIn,'UTF-8')+
                        '&Custom590='+EncodingUtil.urlEncode(whereDiagnosedName,'UTF-8')+
                        '&Custom591='+EncodingUtil.urlEncode(whereDiagnosedAddress,'UTF-8')+
                        '&Custom592='+EncodingUtil.urlEncode(whereDiagnosedPhone,'UTF-8')+
                        '&Custom593='+EncodingUtil.urlEncode(treatmentDate,'UTF-8')+
                        '&Custom594='+EncodingUtil.urlEncode(treatmentFacilityName,'UTF-8')+
                        '&Custom595='+EncodingUtil.urlEncode(treatmentFacilityAddress,'UTF-8')+
                        '&Custom596='+EncodingUtil.urlEncode(treatmentFacilityPhone,'UTF-8')+
                        '&Custom597='+EncodingUtil.urlEncode(whenDidYouFirstRealize,'UTF-8')+
                        '&Custom598='+EncodingUtil.urlEncode(makeThatConnection,'UTF-8')+
                        '&Custom599='+EncodingUtil.urlEncode(callRecording,'UTF-8')+
                        '&Custom600='+EncodingUtil.urlEncode(notes,'UTF-8')+
                        '&ReturnJSON=True';
                    //+
                    // '&attachmentsObject=[{filename='+EncodingUtil.urlEncode(filename,'UTF-8')+
                    //   '&filename='+EncodingUtil.urlEncode(filename,'UTF-8')+
                    //   '&mimetype='+EncodingUtil.urlEncode(mimeType,'UTF-8')+
                    //     '&content='+EncodingUtil.urlEncode(content,'UTF-8')+'}]';
                    
                    
                    flag = true;
                }
                
                if(flag)
                {
                    
                    LegalCall_API_Metadata__mdt metadata = [Select ApiUrl__c,ApiKey__c  from LegalCall_API_Metadata__mdt];
                    
                    String apiURL = metadata.ApiUrl__c;
                    String apiKey = metadata.ApiKey__c;
                    
                    String finalUrl = apiURL + '?Key=' + EncodingUtil.urlEncode(apiKey,'UTF-8') + body;
                    System.debug('Final Url : ' + finalUrl);
                    
                    /*String docBody = '------WebKitFormBoundary7MA4YWxkTrZu0gW\r\nContent-Disposition: form-data; name=\"data\"\r\n\r\n'+retainerFileContent+' filename="'+ filename +'"'+'\r\n------WebKitFormBoundary7MA4YWxkTrZu0gW\r\n';
                    System.debug(docBody);
                    */

                    Blob realBody = multiPartFormDataBody(retainerFileContent , '' , filename,new Map<String,String>());
                    Map<String,String> pHeader = new Map<String,String>();
                    
                    //pHeader.put('Content-Type','multipart/form-data; boundary=----WebKitFormBoundary7MA4YWxkTrZu0gW');
                    pHeader.put('Content-Type', 'multipart/form-data; boundary=' + BOUNDARY);
                    
                    ApiCaller.ApiResponse getApiCall=ApiCaller.apiCallPleaseWork(finalUrl,'POST',realBody,pHeader);
                    apiLogs.add(getApiCall.apiLog);
                    System.debug(getApiCall);
                    System.debug('Response Body : ' + getApiCall.responseBody);
                    
                    Integer result = getApiCall.statuscode;
                    String resultResponse = getApiCall.responseBody;
                    
                    if(result==200)
                    {
                        currentClient.Legal_Calls_Response__c = resultResponse;
                    }
                    else
                    {
                        currentClient.Legal_Calls_Response__c = resultResponse ;
                    }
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
            errorEmails.add('anastasia.s@peeklogic.com');
            Email_Logger.LogError('Error in LegalCallsHairProduct - legalCallsHairProductFuture','Message: '+e.getMessage()+'<br/>StackTrace: '+e.getStackTraceString(),errorEmails);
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
    
    
    public static String checkDate(String dateValue)
    {
        Integer day,month,year;
        List<String> parts = dateValue.split('/');
        if(parts.size()==3)
        {
            month = Integer.valueOf(parts.get(0));
            day = Integer.valueOf(parts.get(1));
            year = Integer.valueOf(parts.get(2));
            if((day<=31 && day>=01) && (month<=12 && month>=01) && (year<=System.Today().year()))
            {
                String returnDate = month + '/' + day + '/' + year;
                return returnDate;
            }
            else
            {
                return '';
            }
        }
        else
        {
            return '';
        }
        
    }
    /**
     * 
     *
     * @param file The file that will be uploaded.
     * @param contentType The content-type of the file.  Will default to application/octet-stream.
     * @param filename Name to give the file.
     * @param formDataMap Any extra metadata that you want to send.
     *
     * @return Blob of the complete multipart form.
     */
    public static Blob multiPartFormDataBody(Blob file, String contentType, String filename, Map<String, String> metadataMap) {
        contentType = contentType == '' ? 'application/octet-stream' : contentType;
        String bodyStartHex = EncodingUtil.convertToHex(Blob.valueOf(EXTRABOUNDARY + '\r\nContent-Disposition: form-data; name=\"data\"; filename="' + filename + '"\r\nContent-Type: ' + contentType + '\r\n\r\n'));
        String bodyEndHex = EncodingUtil.convertToHex(Blob.valueOf(EXTRABOUNDARY + '--\r\n'));
    
        bodyStartHex += EncodingUtil.convertToHex(file);
        if (metadataMap != null && metadataMap.size() != 0) {
            String formElements = '\r\n';
            for (String key : metadataMap.keySet()) {
                formElements += EXTRABOUNDARY + '\r\nContent-Disposition: form-data; name=\"' + key + '\"\r\n\r\n' + metadataMap.get(key) + '\r\n';
            }
            bodyStartHex += EncodingUtil.convertToHex(Blob.valueOf(formElements));
        } else {
            // the extra '--' at the end is crucial
            bodyEndHex = EncodingUtil.convertToHex(Blob.valueOf('\r\n' + EXTRABOUNDARY + '--'));
        }
        return EncodingUtil.convertFromHex(bodyStartHex + bodyEndHex);
    }

}