public with sharing class WeitzLuxAPIClientHandler {

    public class FlowInput {
        @InvocableVariable(label='Client Record ID' description='The ID of the Client record' required=true)
        public Id recordId;
    }

    @InvocableMethod(label='Send Client to Weitz & Luxenberg API')
    public static void processClients(List<FlowInput> inputs) {
        System.debug('WeitzLuxAPIClientHandler.processClients starting for ' + inputs.size() + ' inputs.');
        List<Id> clientIds = new List<Id>();
        for (FlowInput fi : inputs) {
            clientIds.add(fi.recordId);
        }
        
        if (!clientIds.isEmpty()) {
            sendToWeitzLux(clientIds);
        } else {
            System.debug('WeitzLuxAPIClientHandler.processClients: No client IDs to process.');
        }
    }

    @future(callout=true)
    public static void sendToWeitzLux(List<Id> clientIds) {
        System.debug('Executing sendToWeitzLux future method for ' + clientIds.size() + ' client(s).');
        System.debug('Client IDs: ' + String.join(clientIds, ', '));

        Map<String, String> stateAbbreviationMap = new Map<String, String>{
            'AL' => 'Alabama', 'AK' => 'Alaska', 'AZ' => 'Arizona', 'AR' => 'Arkansas', 
            'CA' => 'California', 'CO' => 'Colorado', 'CT' => 'Connecticut', 'DE' => 'Delaware',
            'FL' => 'Florida', 'GA' => 'Georgia', 'HI' => 'Hawaii', 'ID' => 'Idaho',
            'IL' => 'Illinois', 'IN' => 'Indiana', 'IA' => 'Iowa', 'KS' => 'Kansas',
            'KY' => 'Kentucky', 'LA' => 'Louisiana', 'ME' => 'Maine', 'MD' => 'Maryland',
            'MA' => 'Massachusetts', 'MI' => 'Michigan', 'MN' => 'Minnesota', 'MS' => 'Mississippi',
            'MO' => 'Missouri', 'MT' => 'Montana', 'NE' => 'Nebraska', 'NV' => 'Nevada',
            'NH' => 'New Hampshire', 'NJ' => 'New Jersey', 'NM' => 'New Mexico', 'NY' => 'New York',
            'NC' => 'North Carolina', 'ND' => 'North Dakota', 'OH' => 'Ohio', 'OK' => 'Oklahoma',
            'OR' => 'Oregon', 'PA' => 'Pennsylvania', 'RI' => 'Rhode Island', 'SC' => 'South Carolina',
            'SD' => 'South Dakota', 'TN' => 'Tennessee', 'TX' => 'Texas', 'UT' => 'Utah',
            'VT' => 'Vermont', 'VA' => 'Virginia', 'WA' => 'Washington', 'WV' => 'West Virginia',
            'WI' => 'Wisconsin', 'WY' => 'Wyoming',
            'DC' => 'District of Columbia', 'AS' => 'American Samoa', 'GU' => 'Guam',
            'MP' => 'Northern Mariana Islands', 'PR' => 'Puerto Rico', 'VI' => 'U.S. Virgin Islands'
        };

        List<Api_Log__c> apiLogs = new List<Api_Log__c>();
        List<Client__c> clientsToUpdate = new List<Client__c>();

        for (Client__c clientRecord : [
            SELECT 
                Id, Campaign_Type__c, Last_Name__c, First_Name__c, Middle_Name__c, Birth_Date__c, Date_Deceased__c,
                Gender__c, Phone__c, Primary_Phone__c, Email__c, Street__c, City__c, State__c, Zip_Code__c,
                External_Client_GUID__c,
                Calling_for_yourself_or_someone_else__c, Relationship_to_that_person__c,
                Deceased__c, Deceased_State__c, Calling_for_a_minor__c, Are_you_their_parent_or_guardian__c,
                In_which_state_was_the_estate_set_up__c, What_s_the_estate_representative_s_name__c,
                Is_there_an_estate_representative__c, Was_an_estate_established__c, Did_the_decedent_have_a_will__c,
                Diagnosed_with_any_of_the_following__c, Diagnosis__c, Time_between_first_exposure_and_dx_date__c,
                Social_Security__c, SalesforceIntakeId__c,  OBO_First_Name__c, OBO_Middle_Name__c, OBO_Last_Name__c, 
            	OBO_Phone__c, OBO_Street__c, OBO_City__c, OBO_State__c, OBO_Zip_Code__c, OBO_Birth_Date__c, OBO_Gender__c
            FROM Client__c
            WHERE Id IN :clientIds
        ]) {
            System.debug('Processing Client ID: ' + clientRecord.Id);

            Boolean isUpdate = String.isNotBlank(clientRecord.SalesforceIntakeId__c);
            String apiEndpoint = isUpdate ? Label.W_L_API_Update_Endpoint : Label.W_L_API_Create_Endpoint;

            Api_Log__c currentLog = new Api_Log__c(
                Client__c = clientRecord.Id,
                Method_Type__c = 'POST',
                Endpoint__c = apiEndpoint
            );

            try {
                // Questionnaire
                List<QuestionnaireItem> questionnaireItems = new List<QuestionnaireItem>();
                
                String lovedOneStatus = '';
                if (clientRecord.Deceased__c == 'No') lovedOneStatus = 'Alive';
                else if (clientRecord.Deceased__c == 'Yes') lovedOneStatus = 'Deceased';
                
                String callingFor = '';
                if (clientRecord.Calling_for_yourself_or_someone_else__c == 'Myself' || clientRecord.Calling_for_yourself_or_someone_else__c == 'Self claim')
                    callingFor = 'Self';
                else if (clientRecord.Calling_for_yourself_or_someone_else__c == 'Loved one' || clientRecord.Calling_for_yourself_or_someone_else__c == 'Someone Else')
                    callingFor = 'Someone Else';

                // Original questionnaire items
                addQuestionnaireItem(questionnaireItems, 'a341a000002rCrEAAU','a321a000000Hn6QAAS','Are you calling for yourself or someone else?', callingFor);
                addQuestionnaireItem(questionnaireItems, 'a341a000002rCrEAAU','a321a000000HnCzAAK','What is your relationship to the person you\'re calling for?', clientRecord.Relationship_to_that_person__c);
                addQuestionnaireItem(questionnaireItems, 'a341a000002rCrEAAU','a321a000000Hn6SAAS','Is your loved one alive or deceased?', lovedOneStatus);
                addQuestionnaireItem(questionnaireItems, 'a341a000002rCrEAAU','a321a000000HnD4AAK','What is the approximate date of death of your loved one?', clientRecord.Date_Deceased__c);
                addQuestionnaireItem(questionnaireItems, 'a341a000002rCrEAAU','a32UO000000CUOvYAO','In what state did your loved one\'s death occur?', clientRecord.Deceased_State__c);        
                addQuestionnaireItem(questionnaireItems, 'a341a000002rCrEAAU','a321a000000Hn6oAAC','Did the decedent have a will?', clientRecord.Did_the_decedent_have_a_will__c);
                addQuestionnaireItem(questionnaireItems, 'a341a000002rCrEAAU','a321a000000Hn6pAAC','Was an estate established?', clientRecord.Was_an_estate_established__c);
                addQuestionnaireItem(questionnaireItems, 'a341a000002rCrEAAU','a321a000000Hn6qAAC','Is there an estate representative?', clientRecord.Is_there_an_estate_representative__c);
                addQuestionnaireItem(questionnaireItems, 'a341a000002rCrEAAU','a321a000000Hn6rAAC','What is the estate representative\'s name?', clientRecord.What_s_the_estate_representative_s_name__c);
                addQuestionnaireItem(questionnaireItems, 'a341a000002rCrEAAU','a321a000000Hn9RAAS','In which state was the estate set up?', clientRecord.In_which_state_was_the_estate_set_up__c);
                addQuestionnaireItem(questionnaireItems, 'a341a000002rCrEAAU','a324z00000EiagLAAR','Are you calling on behalf of someone who is a minor (17 or under)?', clientRecord.Calling_for_a_minor__c);
                addQuestionnaireItem(questionnaireItems, 'a341a000002rCrEAAU','a324z00000EiagQAAR','Are you their parent or guardian?', clientRecord.Are_you_their_parent_or_guardian__c);
                addQuestionnaireItem(questionnaireItems, 'a341a000002rCrEAAU','a32UO000000DSEbYAO','Have you retained other counsel to represent you in this matter and do they continue [to represent you]?', 'No');
                addQuestionnaireItem(questionnaireItems, 'a341a000002rCrEAAU','a321P000000XwFDQA0','Do you consent to receive and exchange communications via text messaging (SMS)?', 'Yes');

                // Dupixent questions
                addQuestionnaireItem(questionnaireItems, 'a34UO00000CtnUDYAZ','a32UO00000138WjYAI','Were you prescribed Dupixent (Dupilumab)?','Yes');
                addQuestionnaireItem(questionnaireItems, 'a34UO00000CtnUDYAZ','a32UO00000138YLYAY','Did you use Dupixent for at least one month?','Yes');
                addQuestionnaireItem(questionnaireItems, 'a34UO00000CtnUDYAZ','a32UO00000138ZxYAI','Have you been diagnosed with Cutaneous T-Cell Lymphoma (CTCL)?', clientRecord.Diagnosis__c);
                addQuestionnaireItem(questionnaireItems, 'a34UO00000CtnUDYAZ','a32UO0000013gQLYAY','If "Yes," was the diagnosis before or after the initiation of use of Dupixent?', clientRecord.Time_between_first_exposure_and_dx_date__c);
                addQuestionnaireItem(questionnaireItems, 'a34UO00000CtnUDYAZ','a32UO00000138bZYAQ','Were you previously diagnosed with Hodgkin\'s Lymphoma, non-Hodgkin\'s Lymphoma, non-follicular lymphoma, or leukemia before using Dupixent?', clientRecord.Diagnosed_with_any_of_the_following__c);

                // Build main payload
                ApiPayload payload = new ApiPayload();
                
                // Contact mapping - Only populate if calling for someone else
                Boolean isOBO = (clientRecord.Calling_for_yourself_or_someone_else__c != null && 
                               (clientRecord.Calling_for_yourself_or_someone_else__c.contains('Someone Else') || 
                                clientRecord.Calling_for_yourself_or_someone_else__c.contains('Loved one'))) || (!String.isBlank(clientRecord.Date_Deceased__c)) ;
                
                if (isOBO) {
   				// OBO CASE
                payload.RelationshipToClient = clientRecord.Relationship_to_that_person__c;
                // Part 1: Populating the CLIENT section from the OBO_* fields
                payload.ClientLastName = clientRecord.OBO_Last_Name__c;
                payload.ClientMiddleName = clientRecord.OBO_Middle_Name__c;
                payload.ClientFirstName = clientRecord.OBO_First_Name__c;
                payload.ClientDateOfBirth = clientRecord.OBO_Birth_Date__c;
                payload.ClientDateOfDeath = clientRecord.Date_Deceased__c;
                payload.ClientGender = String.isBlank(clientRecord.OBO_Gender__c) ? 'Unknown' : clientRecord.OBO_Gender__c;
                payload.ClientPhone = clientRecord.OBO_Phone__c;
                payload.ClientHomePhone = clientRecord.OBO_Phone__c;
                payload.ClientCellPhone = clientRecord.OBO_Phone__c;
                payload.ClientEmailAddress = clientRecord.Email__c;   
                payload.ClientAddress1 = clientRecord.OBO_Street__c;
                payload.ClientCity = clientRecord.OBO_City__c;
                payload.ClientZip = clientRecord.OBO_Zip_Code__c;
                if (clientRecord.OBO_State__c != null && stateAbbreviationMap.containsKey(clientRecord.OBO_State__c.toUpperCase())) {
                    payload.ClientState = stateAbbreviationMap.get(clientRecord.OBO_State__c.toUpperCase());
                } else {
                    payload.ClientState = clientRecord.OBO_State__c;
                }
    
                // Part 2: Populating the CONTACT section from the main fields (the caller's data)
                payload.ContactLastName = clientRecord.Last_Name__c;
                payload.ContactFirstName = clientRecord.First_Name__c;
                payload.ContactHomePhone = clientRecord.Primary_Phone__c;
                payload.ContactCellPhone = clientRecord.Phone__c;
                payload.ContactEmailAddress = clientRecord.Email__c;
                payload.ContactAddress1 = clientRecord.Street__c;
                payload.ContactCity = clientRecord.City__c;
                payload.ContactZip = clientRecord.Zip_Code__c;
                    
                if (clientRecord.State__c != null && stateAbbreviationMap.containsKey(clientRecord.State__c.toUpperCase())) {
                    payload.ContactState = stateAbbreviationMap.get(clientRecord.State__c.toUpperCase());
                } else {
                    payload.ContactState = clientRecord.State__c;
                }
    
                    
			} else {
                    // SELF CASE
                    // Part 1: Populating the CLIENT section from the normal fields
                    // The main fields hold the client's data, and there is no separate contact.
                    payload.RelationshipToClient = 'Self';
                    
                    payload.ClientLastName = clientRecord.Last_Name__c;
                    payload.ClientMiddleName = clientRecord.Middle_Name__c;    
                    payload.ClientFirstName = clientRecord.First_Name__c;
                    payload.ClientDateOfBirth = clientRecord.Birth_Date__c;
                    payload.ClientDateOfDeath = clientRecord.Date_Deceased__c;
                    payload.ClientGender = String.isBlank(clientRecord.Gender__c) ? 'Unknown' : clientRecord.Gender__c;
                    payload.ClientPhone = clientRecord.Phone__c;
                    payload.ClientHomePhone = clientRecord.Primary_Phone__c;
                    payload.ClientCellPhone = clientRecord.Phone__c;
                    payload.ClientEmailAddress = clientRecord.Email__c;
                    payload.ClientAddress1 = clientRecord.Street__c;
                    payload.ClientCity = clientRecord.City__c;
                    payload.ClientZip = clientRecord.Zip_Code__c;
                	payload.ClientSSN = clientRecord.Social_Security__c;
                    if (clientRecord.State__c != null && stateAbbreviationMap.containsKey(clientRecord.State__c.toUpperCase())) {
                        payload.ClientState = stateAbbreviationMap.get(clientRecord.State__c.toUpperCase());
                    } else {
                        payload.ClientState = clientRecord.State__c;
                    }
                    
                    // Part 2: Populating the CONTACT section with null values
                    // Self - don't duplicate client info as contact
                    payload.RelationshipToClient = 'Self';
                    payload.ContactFirstName = null;
                    payload.ContactLastName = null;
                    payload.ContactAddress1 = null;
                    payload.ContactCity = null;
                    payload.ContactState = null;
                    payload.ContactZip = null;
                    payload.ContactPhoneNumber = null;
                    payload.ContactHomePhone = null;
                    payload.ContactCellPhone = null;
                    payload.ContactEmailAddress = null;
            }
                //Campaign Type
                payload.Litigation = String.isBlank(clientRecord.Campaign_Type__c) ? 'Dupixent' : clientRecord.Campaign_Type__c;
                
                //External IDs:
                payload.ExternalClientId1 = clientRecord.External_Client_GUID__c;
				payload.ExternalClientId2 = clientRecord.Id;


                payload.QuestionnaireData = questionnaireItems;
                payload.Comments = null;
                payload.CampaignCode = 'C-10574';
                payload.RetainerSentDate = Datetime.now().format('MM/dd/yyyy');
                payload.RetainerSignedDate = Datetime.now().format('MM/dd/yyyy');
                payload.RetainerReceivedDate = Datetime.now().format('MM/dd/yyyy');
                payload.IntakeStatus = 'Retained';
                payload.TurnDownDetails = null;
                payload.TurnDownReason = null;
                payload.SalesforceIntakeId = isUpdate ? clientRecord.SalesforceIntakeId__c : null;

                String payloadJsonString = JSON.serialize(payload, true);
                System.debug('Unencrypted Payload for Client ID ' + clientRecord.Id + ': ' + payloadJsonString);

                // Encryption
                Blob key = Blob.valueOf(Label.W_L_Aes_Key);
                Blob iv = Blob.valueOf(Label.W_L_AesIV);
                
                Blob data = Blob.valueOf(payloadJsonString);
                Blob encryptedPayloadBlob = Crypto.encrypt('AES256', key, iv, data);
                String encryptedBase64String = EncodingUtil.base64Encode(encryptedPayloadBlob);

                Map<String,String> requestBodyMap = new Map<String,String>{
                    'apikey' => Label.W_L_API_Key,
                    'clientjson' => encryptedBase64String
                };
                String finalRequestBody = JSON.serialize(requestBodyMap);
                
                System.debug('Final Request Body (Encrypted) for Client ID ' + clientRecord.Id + ' sent to ' + apiEndpoint);
                currentLog.Body__c = finalRequestBody;

                HttpRequest req = new HttpRequest();
                req.setEndpoint(apiEndpoint);
                req.setMethod('POST');
                req.setHeader('Content-Type','application/json;charset=UTF-8');
                req.setBody(finalRequestBody);
                req.setTimeout(120000);

                HttpResponse res = new Http().send(req);

                currentLog.Response_Body__c = res.getBody();
                currentLog.Response_Code__c = String.valueOf(res.getStatusCode());
                System.debug('API Response for Client ' + clientRecord.Id + '. Status: ' + res.getStatusCode() + '. Body: ' + res.getBody());

                if (res.getStatusCode() == 200) {
                    Map<String,Object> responseMap = (Map<String,Object>) JSON.deserializeUntyped(res.getBody());
                    String success = (String) responseMap.get('Success');
                    String message = (String) responseMap.get('Message');
                    String intakeId = (String) responseMap.get('IntakeId');
                    
                    if (success == 'No' && message != null && message.containsIgnoreCase('DUPLICATES_DETECTED')) {
                        System.debug('DUPLICATE DETECTED at Weitz & Luxenberg for Client ' + clientRecord.Id + ': ' + message);
                        clientsToUpdate.add(new Client__c(
                            Id = clientRecord.Id,
                            External_Client_GUID__c = clientRecord.External_Client_GUID__c
                        ));
                    } else if (String.isNotBlank(intakeId)) {
                        System.debug('Successfully received IntakeID: ' + intakeId + ' for Client ID: ' + clientRecord.Id);
                        clientsToUpdate.add(new Client__c(
                            Id = clientRecord.Id,
                            External_Client_GUID__c = clientRecord.External_Client_GUID__c, 
                            SalesforceIntakeId__c = intakeId
                        ));
                    } else {
                        System.debug('API returned Success=No for Client ' + clientRecord.Id + ': ' + message);
                        clientsToUpdate.add(new Client__c(
                            Id = clientRecord.Id,
                            External_Client_GUID__c = clientRecord.External_Client_GUID__c
                        ));
                    }
                } else {
                    // Non-200 status code - still save GUID
                    System.debug('ERROR: API call failed for Client ID ' + clientRecord.Id + ' with status code ' + res.getStatusCode());
                    clientsToUpdate.add(new Client__c(
                        Id = clientRecord.Id,
                        External_Client_GUID__c = clientRecord.External_Client_GUID__c
                    ));
                }

            } catch(Exception e) {
                System.debug('An exception occurred for Client ID ' + clientRecord.Id + '. Type: ' + e.getTypeName() + '. Message: ' + e.getMessage() + '. StackTrace: ' + e.getStackTraceString());
                currentLog.Response_Code__c = 'ERROR';
                currentLog.Response_Body__c = 'Type: ' + e.getTypeName() + ' | Message: ' + e.getMessage() + ' | Stack: ' + e.getStackTraceString();
                if (String.isNotBlank(clientRecord.External_Client_GUID__c)) {
                    clientsToUpdate.add(new Client__c(
                        Id = clientRecord.Id,
                        External_Client_GUID__c = clientRecord.External_Client_GUID__c
                    ));
                }
            } finally {
                apiLogs.add(currentLog);
            }
        }
        
        if (!clientsToUpdate.isEmpty()) {
            System.debug('Updating ' + clientsToUpdate.size() + ' client records.');
            try {
                update clientsToUpdate;
            } catch (Exception e) {
                System.debug('Failed to update Client records: ' + e.getMessage());
            }
        }
        
        if (!apiLogs.isEmpty()) {
            System.debug('Inserting ' + apiLogs.size() + ' API Log records.');
            try {
                insert apiLogs;
            } catch(Exception e) {
                System.debug('Failed to insert API logs: ' + e.getMessage());
            }
        }
        System.debug('sendToWeitzLux future method finished.');
    }

    private class ApiPayload {
        public String Litigation;
        public String ClientLastName;
        public String ClientFirstName;
        public String ClientMiddleName;
        public String ClientDateOfBirth;
        public String ClientDateOfDeath;
        public String ClientGender;
        public String ClientMaritalStatus;
        public String ClientPhone;
        public String ClientHomePhone;
        public String ClientWorkPhone;
        public String ClientCellPhone;
        public String ClientEmailAddress;
        public String ExternalClientId1;
        public String ExternalClientId2;
        public String ClientAddress1;
        public String ClientAddress2;
        public String ClientCity;
        public String ClientState;
        public String ClientZip;
        public String ClientSSN;

        public String ContactFirstName;
        public String ContactLastName;
        public String ContactAddress1;
        public String ContactAddress2;
        public String ContactCity;
        public String ContactState;
        public String ContactZip;
        public String RelationshipToClient;
        public String ContactPhoneNumber;
        public String ContactHomePhone;
        public String ContactWorkPhone;
        public String ContactCellPhone;
        public String ContactEmailAddress;

        public List<QuestionnaireItem> QuestionnaireData;

        public String Comments;
        public String CampaignCode;
        public String RetainerSentDate;
        public String RetainerSignedDate;
        public String RetainerReceivedDate;
        public String IntakeStatus;
        public String TurnDownDetails;
        public String TurnDownReason;
        public String SalesforceIntakeId;
    }

    private class QuestionnaireItem {
        public String QuestionnaireID;
        public String QuestionID;
        public String Question;
        public String Answer;
    }

    private static void addQuestionnaireItem(List<QuestionnaireItem> items,String questionnaireId,String questionId,String questionText,Object answerValue){
        QuestionnaireItem item = new QuestionnaireItem();
        item.QuestionnaireID = questionnaireId;
        item.QuestionID = questionId;
        item.Question = questionText;
        item.Answer = (answerValue != null) ? String.valueOf(answerValue) : '';
        items.add(item);
    }

}