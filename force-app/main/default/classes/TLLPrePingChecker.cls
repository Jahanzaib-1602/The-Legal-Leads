@RestResource(urlMapping='/api/v1/preping/*')
global class TLLPrePingChecker {
  @HttpPost
  global static String PrePingChecker() {
    RestRequest req = RestContext.request;
    String jsonString = req.requestBody.toString();
    List<Api_Log__c> apilogs = new List<Api_Log__c>();
    Api_Log__c apiLog = new Api_Log__c();

    // Parse the headers
    String authorizationHeader = req.headers.get('token');
    if (authorizationHeader == null || authorizationHeader != Label.TLL_Pre_Ping_Token) {
      RestContext.response.statusCode = 401;
      return 'Unauthorized Request';
    }

    // Safely deserialize the JSON payload
    Object deserialized = JSON.deserializeUntyped(jsonString);
    if (!(deserialized instanceof Map<String, Object>)) {
      return 'Invalid JSON structure';
    }

    Map<String, Object> payloadMap = (Map<String, Object>) deserialized;

    // Safely retrieve and validate the phone_number
    if (
      !payloadMap.containsKey('phone_number') || !(payloadMap.get('phone_number') instanceof String)
    ) {
      return 'Invalid phone number format';
    }

    String plainPhone = (String) payloadMap.get('phone_number');

    // Format the number to remove special characters and spaces +1
    plainPhone = plainPhone.replaceAll('[^0-9]', '');
    if (plainPhone.length() > 10) {
      plainPhone = plainPhone.substring(plainPhone.length() - 10, plainPhone.length());
    }

    // check for the plaid ID field. Used for Phone Number Check.
    String plaidId = payloadMap.containsKey('plaid_ID') &&
      payloadMap.get('plaid_ID') instanceof String &&
      String.isNotBlank((String) payloadMap.get('plaid_ID'))
      ? (String) payloadMap.get('plaid_ID')
      : null;

    // Perform DNC check via Blacklist Alliance API
    HttpRequest blacklistReq = new HttpRequest();
    blacklistReq.setEndpoint(
      'https://api.blacklistalliance.net/lookup?key=Kxswyf6cD67gGCue9NJf&ver=1&resp=json&phone=' +
      plainPhone
    );
    blacklistReq.setMethod('GET');
    Http http = new Http();
    HttpResponse blacklistRes;

    try {
      blacklistRes = http.send(blacklistReq);
    } catch (Exception e) {
      return 'Error during Blacklist Alliance request: ' + e.getMessage();
    }

    if (blacklistRes.getStatusCode() == 200) {
      // Safely parse the Blacklist Alliance response
      Object blacklistDeserialized = JSON.deserializeUntyped(blacklistRes.getBody());
      if (!(blacklistDeserialized instanceof Map<String, Object>)) {
        return 'Invalid Blacklist Alliance response structure';
      }

      Map<String, Object> blacklistResponse = (Map<String, Object>) blacklistDeserialized;

      if (
        blacklistResponse.containsKey('message') &&
        (String) blacklistResponse.get('message') == 'Blacklisted'
      ) {
        String blacklistReason = blacklistResponse.containsKey('code')
          ? (String) blacklistResponse.get('code')
          : 'Unknown reason';
        return 'Phone number is blacklisted. Reason: ' + blacklistReason;
      }
    } else {
      return 'Error during Blacklist Alliance request: HTTP Status ' + blacklistRes.getStatusCode();
    }

    // Perform external DNC check via HTTP callout (Existing)
    HttpRequest reqDNC = new HttpRequest();
    reqDNC.setEndpoint(
      'http://www.dncscrub.com/app/main/rpc/scrub?loginId=010EADFEE663039991E7F77BE89FCDD130D76E26E5B3&phoneList=' +
      plainPhone
    );
    reqDNC.setMethod('GET');
    reqDNC.setTimeout(60000);

    HttpResponse resDNC;
    try {
      resDNC = http.send(reqDNC);
    } catch (Exception e) {
      return 'Error during DNC Scrub request: ' + e.getMessage();
    }

    if (resDNC.getStatusCode() == 200) {
      String responseBody = resDNC.getBody();
      String[] responseParts = responseBody.split(',');
      String responseCode = responseParts[1];
      String responseReason = responseParts.size() > 3 ? responseParts[3] : 'Unknown';

      if (responseCode == 'D' && responseReason == 'Litigator') {
        return 'did not pass DNC check with code ' + responseCode + ' ' + responseReason;
      }
    } else {
      return 'Error during DNC Scrub request: HTTP Status ' + resDNC.getStatusCode();
    }

    // Perform internal DNC check (Existing)
    HttpRequest internalDNCReq = new HttpRequest();
    internalDNCReq.setEndpoint(
      'https://ping.expressmarketinginc.com/beta/PING2/checkDNC/?phone=' + plainPhone
    );
    internalDNCReq.setMethod('GET');
    internalDNCReq.setTimeout(60000);
    internalDNCReq.setHeader('Authorization', 'rats2rk%YIELD45F');

    HttpResponse internalDNCRes;
    try {
      internalDNCRes = http.send(internalDNCReq);
    } catch (Exception e) {
      return 'Error during internal DNC request: ' + e.getMessage();
    }

    if (internalDNCRes.getStatusCode() == 200) {
      Object internalDNCDeserialized = JSON.deserializeUntyped(internalDNCRes.getBody());
      if (!(internalDNCDeserialized instanceof Map<String, Object>)) {
        return 'Invalid internal DNC response structure';
      }

      Map<String, Object> internalDNCResponse = (Map<String, Object>) internalDNCDeserialized;
      if (
        internalDNCResponse.containsKey('DNC') && (Boolean) internalDNCResponse.get('DNC') == true
      ) {
        return 'did not pass internal DNC check';
      }
    } else {
      return 'Error during internal DNC request: HTTP Status ' + internalDNCRes.getStatusCode();
    }

    // Perform Plaid Phone Number check and Plain Phone Number check
    // perform this check only plaid_ID is not Null
    if (plaidId != null) {
      //----CHECK PLAID PHONE NUMBER----
      HttpRequest intakePhoneAndPlaidPhoneCheckReq = new HttpRequest();
      intakePhoneAndPlaidPhoneCheckReq.setEndpoint(
        'https://idcheck.expressmarketinginc.com/phone_verify/'
      );
      intakePhoneAndPlaidPhoneCheckReq.setMethod('POST');
      intakePhoneAndPlaidPhoneCheckReq.setTimeout(60000);
      intakePhoneAndPlaidPhoneCheckReq.setHeader(
        'Authorization',
        'CNhERVgc4zYTpTR1hhoxQKrrZVdWFWiUiGwwcgpvySRLKs2S'
      );
      intakePhoneAndPlaidPhoneCheckReq.setHeader(
        'Content-Type',
        'application/x-www-form-urlencoded'
      );

      // Create the request body
      String requestBody =
        'ID=' +
        EncodingUtil.urlEncode(plaidId, 'UTF-8') +
        '&phone=' +
        EncodingUtil.urlEncode(plainPhone, 'UTF-8');
      intakePhoneAndPlaidPhoneCheckReq.setBody(requestBody);

      HttpResponse intakePhoneAndPlaidPhoneCheckRes;
      try {
        intakePhoneAndPlaidPhoneCheckRes = http.send(intakePhoneAndPlaidPhoneCheckReq);
        apiLog.Response_Body__c = intakePhoneAndPlaidPhoneCheckRes.getBody();
        apilogs.add(apiLog);
      } catch (Exception e) {
        return 'Error: ' + e.getMessage();
      }

      // handle
      if (intakePhoneAndPlaidPhoneCheckRes.getStatusCode() == 200) {
        Object finalCheckDeserialized = JSON.deserializeUntyped(
          intakePhoneAndPlaidPhoneCheckRes.getBody()
        );
        if (!(finalCheckDeserialized instanceof Map<String, Object>)) {
          return 'Invalid final check response structure';
        }

        // check if match
        Map<String, Object> finalCheckResponse = (Map<String, Object>) finalCheckDeserialized;
        if (
          finalCheckResponse.containsKey('error') &&
          (Boolean) finalCheckResponse.get('error') == true
        ) {
          return 'Plaid Profile Phone and Vendor Submitted Phone do not match';
        }
      }
      //------END CHECK PLAID PHONE NUMBER------

      //----CHECK PLAID STATUS----
      HttpRequest plaidStatusReq = new HttpRequest();
      plaidStatusReq.setEndpoint(
        'https://idcheck.expressmarketinginc.com/status/?ID=' +
        EncodingUtil.urlEncode(plaidId, 'UTF-8')
      );
      plaidStatusReq.setMethod('GET');
      plaidStatusReq.setTimeout(60000);
      plaidStatusReq.setHeader('Authorization', 'GUuWroE7XYuk3legdsgganQ7XqJQrDowT40sU0cagLHiCT6R');

      HttpResponse plaidStatusRes;
      // LOG
      // Create a NEW Api_Log__c instance instead of reusing the existing one
      Api_Log__c plaidStatusLog = new Api_Log__c();
      try {
        plaidStatusRes = http.send(plaidStatusReq);
        plaidStatusLog.Response_Body__c = plaidStatusRes.getBody();
        apilogs.add(plaidStatusLog);
      } catch (Exception e) {
        return 'Error: ' + e.getMessage();
      }

      // handle
      if (plaidStatusRes.getStatusCode() == 200) {
        Object finalCheckDeserializedStatus = JSON.deserializeUntyped(plaidStatusRes.getBody());
        System.debug('Plaid Status Response: ' + finalCheckDeserializedStatus);

        if (!(finalCheckDeserializedStatus instanceof Map<String, Object>)) {
          return 'Invalid final check response structure';
        }

        // check if failed attempt to block push
        Map<String, Object> finalCheckStatusResponse = (Map<String, Object>) finalCheckDeserializedStatus;
        // Only accept posts if status exists and equals "success" everything else is rejected
        if (
          !finalCheckStatusResponse.containsKey('status') ||
          (String) finalCheckStatusResponse.get('status') != 'success'
        ) {
          return 'Plaid Verification Status is not a Success or still Active, Lead will not Post.';
        }
      }
      //-----END CHECK PLAID STATUS-----
    }

    // Insert logs after the callouts
    insert apilogs;

    // Check if the phone number exists in Lead or Client
    List<Lead> lead = [
      SELECT Id, Plain_Number__c
      FROM Lead
      WHERE Plain_Number__c = :plainPhone
      LIMIT 1
    ];
    List<Client__c> client = [
      SELECT Id, Plain_Phone__c
      FROM Client__c
      WHERE Plain_Phone__c = :plainPhone
      LIMIT 1
    ];
    if (lead.size() > 0 || client.size() > 0) {
      return 'requested phone number exists';
    }

    return 'does not exist';
  }
}