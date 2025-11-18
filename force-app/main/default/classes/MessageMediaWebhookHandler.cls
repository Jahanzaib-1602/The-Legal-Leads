@RestResource(urlMapping='/mercury/sms/reply/v1')
global class MessageMediaWebhookHandler {
  @HttpPost
  global static String webHookEvent() {
    RestRequest req = RestContext.request;
    String jsonString = req.requestBody.toString();
    List<Api_Log__c> apilogs = new List<Api_Log__c>();
    Api_Log__c apiLog = new Api_Log__c();

    // Parse the token from query parameters instead of headers
    String token = req.params.get('token');
    if (String.isBlank(token) || token != Label.Message_Media_Auth_Value) {
      RestContext.response.statusCode = 401;
      return 'Unauthorized Request';
    }

    Map<String, Object> payloadMap = (Map<String, Object>) JSON.deserializeUntyped(jsonString);

    if (payloadMap.containsKey('status')) {
      // Handle status updates if needed
    } else if (payloadMap.containsKey('reply_id')) {
      apiLog.Body__c = jsonString;
      apiLog.Method_Type__c = 'POST';
      apiLog.Endpoint__c = '/mercury/sms/reply/v1';
      apilogs.add(apiLog);
      insert apilogs;
      handleSMSReply(payloadMap);
    } else {
      apiLog.Body__c = jsonString;
      apiLog.Method_Type__c = 'POST';
      apiLog.Endpoint__c = '/mercury/sms/reply/v1';
      apilogs.add(apiLog);
      insert apilogs;
    }
    return 'Event processed successfully';
  }

  // Method to handle SMS reply notifications
  private static void handleSMSReply(Map<String, Object> payloadMap) {
    // Extract relevant fields from the payload map
    String sourceNumber = (String) payloadMap.get('source_number');
    String destinationNumber = (String) payloadMap.get('destination_number');
    String plainPhone = sourceNumber.substring(2);
    String content = (String) payloadMap.get('content');
    // Extract other fields as needed
    List<Lead> currentLead = [
      SELECT Id, SMS_Opt_In__c
      FROM Lead
      WHERE Plain_Number__c = :plainPhone
      ORDER BY Created_Date_Time__c DESC
      LIMIT 1
    ];
    if (currentLead.size() > 0) {
      if (currentLead[0].SMS_Opt_In__c == null) {
        currentLead[0].SMS_Opt_In__c = content;
        update currentLead;
      }
    }

    List<Client__c> currentClient = [
      SELECT Id, SMS_Opt_In__c
      FROM Client__c
      WHERE Plain_Phone__c = :plainPhone
      ORDER BY Created_Date_Time__c DESC
      LIMIT 1
    ];
    if (currentClient.size() == 0) {
      return;
    }
    if (currentClient[0].SMS_Opt_In__c == null) {
      currentClient[0].SMS_Opt_In__c = content;
      update currentClient;
    }

    // if(content.toLowerCase() == 'stop'){
    //     String messageMediaUrl = Label.Message_Media_API_URL; // 'https://api.messagemedia.com/v1/messages';
    //     String callbackUrl = Label.Message_Media_Callback_URL; // 'https://thelegalleads--full.sandbox.my.site.com/services/apexrest/api/v1/testclass';
    //     String messageMediaAuthToken = Label.Message_Media_Auth_Token; // 'Basic NkZLZmpla1FjTEJUVkpyYWozMDY6Y1lXdFlCbWk2b251ekNyb00wUnRNZTFTeE04Z0xS';
    //     System.debug('messageMediaUrl : ' + messageMediaUrl);
    //     System.debug('callBackUrl : ' + callBackUrl);
    //     String tempNumber = sourceNumber;
    //     if (!tempNumber.contains('+1')) {
    //         tempNumber = '+1' + tempNumber;
    //     }
    //     String format = 'SMS';
    //     Boolean deliveryReport = true;
    //     Map<String, Object> message = new Map<String, Object>();
    //     String unSubscribeMessage = 'Thanks for un-subscribing.';
    //     message.put('callback_url', callbackUrl);
    //     message.put('content', unSubscribeMessage);
    //     message.put('destination_number', tempNumber);
    //     message.put('format', format);
    //     message.put('delivery_report', deliveryReport);

    //     List<Map<String, Object>> messages = new List<Map<String, Object>>();
    //     messages.add(message);

    //     Map<String, Object> payload = new Map<String, Object>();
    //     payload.put('messages', messages);

    //     String jsonPayload = JSON.serialize(payload);

    //     System.debug('JSON Payload: ' + jsonPayload);

    //     Map<String, String> headers = new Map<String, String>();
    //     headers.put('Content-Type', 'application/json');
    //     headers.put('Authorization', messageMediaAuthToken);

    //     list<Api_Log__c> apilogs = new list<Api_Log__c>();
    //     ApiCaller.ApiResponse getApiCall = ApiCaller.apiCall(messageMediaUrl, 'POST', jsonPayload, headers);
    //     apilogs.add(getApiCall.apiLog);
    //     insert apilogs;
    // }
  }
}