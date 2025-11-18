public with sharing class PlaidSendSMSController {
  @AuraEnabled
  public static String sendPlaidLink(String plaidURL, String phoneNumber, String leadName) {
    // Format phone number: add +1 prefix and remove special characters
    phoneNumber = '+1' + phoneNumber.replaceAll('[^\\d]', '');
    // Construct message body
    String messageBody = 'Hi ' + leadName + ', Please use this link to verify your Identity: ' + plaidURL;

    // Create request payload
    String payload =
      '{"messages":[{"content":"' +
      messageBody +
      '","destination_number":"' +
      phoneNumber +
      '"}]}';

    // Call MessageMedia API
    try {
      HttpRequest req = new HttpRequest();
      req.setEndpoint('https://api.messagemedia.com/v1/messages');
      req.setMethod('POST');
      req.setHeader('Content-Type', 'application/json');
      String auth = '8VAsRCJ9LvAPEsf07mAw' + ':' + 'FGKNbnxUHly6OxOXPIAKojNZOiAxZy';
      Blob authBlob = Blob.valueOf(auth);
      String authHeader = 'Basic ' + EncodingUtil.base64Encode(authBlob);
      req.setHeader('Authorization', authHeader);
      req.setBody(payload);

      Http http = new Http();
      HttpResponse res = http.send(req);

      if (res.getStatusCode() == 202) {
        System.debug('Message sent successfully');
        return 'Plaid Link sent successfully to ' + phoneNumber;
      } else {
        System.debug('Failed to send message: ' + res.getBody());
        return 'Failed to send Plaid Link: ' + res.getBody();
      }
    } catch (Exception e) {
      System.debug('Exception while sending message: ' + e.getMessage());
      return 'Error: ' + e.getMessage();
    }
  }
}