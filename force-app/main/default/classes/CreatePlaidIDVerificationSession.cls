/**
 * @File Name: CreatePlaidIDVerificationSession.cls
 * @Description: This class is used to make a callout to the plaid API to create a new ID verification session
 * @author: Alejandro Bernal
 * @modified By: Alejandro Bernal
 * @modification: 2
 * @Last Modified On: July 22, 2025
 * @Modification Log: Remove Name and use First and Last Name fields
 *==============================================================================
 * Ver |   Date   |      Author      |  Version
 *==============================================================================
 * 1.1 | 03/13/25 | Alejandro Bernal |  1.1 Version
 **/
public with sharing class CreatePlaidIDVerificationSession {
  // to keep track of link sessions created
  private static List<String> plaidLinks = new List<String>();

  @AuraEnabled
  public static Lead getUpdatedLeadData(Id leadId) {
    return [
      SELECT
        Id,
        Plaid_ID_URL__c,
        Plaid_ID__c,
        Plaid_Link_History__c,
        Plaid_Session_Dashboard_Link__c
      FROM Lead
      WHERE Id = :leadId
      LIMIT 1
    ];
  }

  @AuraEnabled
  public static void CreatePlaidIDVerificationSession(List<Id> leadIds) {
    if (System.IsBatch() == false && System.isFuture() == false) {
      // make your future call here
      createPlaidIDVerificationSessionFuture(leadIds);
    }
  }

  @future(callout=true)
  public static void createPlaidIDVerificationSessionFuture(List<Id> leadIds) {
    // to save API LOGS
    List<Api_Log__c> apilogs = new List<Api_Log__c>();
    String endpoint = 'https://idcheck.expressmarketinginc.com/internal/';
    String authToken = '0cvZvlv7eli7HtSRfr92Zb7dfGBx4LMa'; // PROD
    // String authToken = 'UWzE2JHKe4Gxo2adGHQ9HnzPt5ZSORqk'; // DEV
    // get lead ID
    Id leadId = leadIds[0];

    try {
      // get lead data
      Lead leadData = getLeadData(leadId);
      // create body
      String body = createBody(leadData);

      Http http = new Http();
      HttpRequest request = new HttpRequest();
      request.setEndpoint(endpoint);
      request.setMethod('POST');
      request.setHeader('Content-Type', 'application/x-www-form-urlencoded');
      request.setHeader('Authorization', authToken);
      request.setBody(body);

      HttpResponse response = http.send(request);
      if (response.getStatusCode() == 200) {
        System.debug('response: >>>>>' + response);
        // Parse the response and update the lead record
        Map<String, Object> responseBody = (Map<String, Object>) JSON.deserializeUntyped(
          response.getBody()
        );
        // Add API logs
        Api_Log__c apiSuccess = new Api_Log__c();
        apiSuccess.Response_Body__c = response.getBody();
        apiSuccess.Response_Code__c = String.valueOf(response.getStatusCode());
        apiSuccess.Method_Type__c = 'POST';
        apiSuccess.Endpoint__c = endpoint;
        apilogs.add(apiSuccess);
        insert apilogs;

        // Updates the lead record with Plaid ID and Plaid ID URL
        if (responseBody.containsKey('result')) {
          leadData.Plaid_ID_URL__c = (String) responseBody.get('result');
          // set Plaid Link history
          leadData.Plaid_Link_History__c = plaidLinksHistoryFormatter(
            (String) responseBody.get('result'),
            leadData.Plaid_Link_History__c
          );
        }

        if (responseBody.containsKey('info')) {
          leadData.Plaid_ID__c = (String) responseBody.get('info');
          // create plaid link for session in plaid dashboard
          leadData.Plaid_Session_Dashboard_Link__c = buildPlaidURL(
            (String) responseBody.get('info')
          );
        }

        update leadData;
      } else {
        // Add API logs
        Api_Log__c apiFailure = new Api_Log__c();
        apiFailure.Response_Body__c = response.getBody();
        apiFailure.Response_Code__c = String.valueOf(response.getStatusCode());
        apiFailure.Method_Type__c = 'POST';
        apiFailure.Endpoint__c = endpoint;
        apilogs.add(apiFailure);
        insert apilogs;
      }
    } catch (Exception e) {
      System.debug('Error occurred while creating ID verification session: ' + e.getMessage());
    }
  }

  /**
   * Returns lead data needed for the post request
   */
  private static Lead getLeadData(Id leadId) {
    return [
      SELECT
        Id,
        First_Name__c, // Added First_Name__c
        Last_name__c, // Added Last_name__c
        Email,
        SMS_Text_Phone__c,
        Phone,
        Street__c,
        City__c,
        State__c,
        Zip_Code__c,
        Birth_Date__c,
        Plaid_ID_URL__c,
        Plaid_ID__c,
        Plaid_Link_History__c,
        Plaid_Session_Dashboard_Link__c
      FROM Lead
      WHERE Id = :leadId
      LIMIT 1
    ];
  }

  /**
   * Create x-www-urlencoded-form-encoded body
   * Payload example:
   * {first_name, last_name, email, phone, street, city, state, zip, DOB, email}
   */
  private static String createBody(Lead leadData) {
    // Check if any required leadData properties are null or empty
    if (
      leadData.First_Name__c == null ||
      leadData.Last_name__c == null ||
      leadData.Email == null ||
      leadData.Phone == null ||
      leadData.Street__c == null ||
      leadData.City__c == null ||
      leadData.State__c == null ||
      leadData.Zip_Code__c == null ||
      leadData.Birth_Date__c == null
    ) {
      // Ideally lets throw a small exception that will show up on screen
      System.debug('One or more required lead data fields are missing.');
    }

    // Use First_Name__c and Last_name__c directly instead of parsing Name
    String firstName = leadData.First_Name__c;
    String lastName = leadData.Last_name__c;

    System.debug('first_name is : ' + firstName);
    System.debug('last_name is : ' + lastName);

    // Ensure phone number follows the format +13234567890
    String phoneNumberPattern = '\\+\\d{11}';
    if (!Pattern.matches(phoneNumberPattern, leadData.Phone)) {
      // Convert phone number to the correct format
      leadData.Phone = '+1' + leadData.Phone.replaceAll('[^\\d]', '');
      if (!Pattern.matches(phoneNumberPattern, leadData.Phone)) {
        System.debug('Phone number must follow the format +13234567890.');
      }
    }

    // Ensure birthdate follows the format 1996-03-23
    String birthdatePattern = '\\d{4}-\\d{2}-\\d{2}';
    String birthdate = leadData.Birth_Date__c;
    String finalBirthdate = '';
    if (Pattern.matches(birthdatePattern, birthdate)) {
      finalBirthdate = leadData.Birth_Date__c;
    } else if (!Pattern.matches(birthdatePattern, birthdate)) {
      finalBirthdate = convertBirthDate(birthdate);
    }

    Map<String, String> params = new Map<String, String>();
    params.put('first_name', EncodingUtil.urlEncode(String.escapeSingleQuotes(firstName), 'UTF-8'));
    params.put('last_name', EncodingUtil.urlEncode(String.escapeSingleQuotes(lastName), 'UTF-8'));
    params.put('phone', EncodingUtil.urlEncode(String.escapeSingleQuotes(leadData.Phone), 'UTF-8'));
    params.put(
      'street',
      EncodingUtil.urlEncode(String.escapeSingleQuotes(leadData.Street__c), 'UTF-8')
    );
    params.put(
      'city',
      EncodingUtil.urlEncode(String.escapeSingleQuotes(leadData.City__c), 'UTF-8')
    );
    params.put(
      'state',
      EncodingUtil.urlEncode(String.escapeSingleQuotes(leadData.State__c), 'UTF-8')
    );
    params.put(
      'zip',
      EncodingUtil.urlEncode(String.escapeSingleQuotes(leadData.Zip_Code__c), 'UTF-8')
    );
    params.put('DOB', EncodingUtil.urlEncode(String.escapeSingleQuotes(finalBirthdate), 'UTF-8'));
    System.debug('Final birthdate after encoding: ' + params.get('DOB'));
    params.put('email', EncodingUtil.urlEncode(String.escapeSingleQuotes(leadData.Email), 'UTF-8'));

    List<String> paramList = new List<String>();
    System.debug('params: ' + params);
    for (String key : params.keySet()) {
      paramList.add(key + '=' + params.get(key));
    }

    return String.join(paramList, '&');
  }

  @AuraEnabled
  public static List<OptionWrapper> getPhoneNumbers(Id leadId) {
    System.debug('Lead ID: ' + leadId);
    List<OptionWrapper> options = new List<OptionWrapper>();
    Lead lead = [SELECT Phone, MobilePhone FROM Lead WHERE Id = :leadId LIMIT 1];

    if (lead.Phone != null) {
      options.add(new OptionWrapper('primaryPhone ' + lead.Phone, lead.Phone));
    }

    if (lead.MobilePhone != null) {
      options.add(new OptionWrapper('secondaryPhone ' + lead.MobilePhone, lead.MobilePhone));
    }
    System.debug('Phone Numbers: ' + options);
    return options;
  }

  public class OptionWrapper {
    @AuraEnabled
    public String label { get; set; }
    @AuraEnabled
    public String value { get; set; }

    // No-argument constructor
    public OptionWrapper() {
    }

    public OptionWrapper(String label, String value) {
      this.label = label;
      this.value = value;
    }
  }

  @AuraEnabled
  public static String sendPlaidLinkPhoneMessage(
    String plaidURL,
    String phoneNumber,
    String leadName
  ) {
    return PlaidSendSMSController.sendPlaidLink(plaidURL, phoneNumber, leadName);
  }

  @AuraEnabled
  public static String getLeadName(Id leadId) {
    Lead leadData = [SELECT First_Name__c, Last_name__c FROM Lead WHERE Id = :leadId LIMIT 1];
    return leadData.First_Name__c + ' ' + leadData.Last_name__c;
  }

  // Return formatted birthdate
  private static String convertBirthDate(String birthDate) {
    if (String.isBlank(birthDate)) {
      return null; // Handle null or empty input
    }

    try {
      Date parsedDate = Date.valueOf(
        birthDate.substring(6, 10) +
          '-' +
          birthDate.substring(0, 2) +
          '-' +
          birthDate.substring(3, 5)
      );
      return String.valueOf(parsedDate); // Returns formatted as 'yyyy-MM-dd'
    } catch (Exception e) {
      System.debug('Error parsing date: ' + e.getMessage());
      return null; // Handle invalid formats
    }
  }

  /**
   * Build user session Plaid URL
   * Format: https://dashboard.plaid.com/identity_verification/sessions/:idv
   */
  private static String buildPlaidURL(String plaidId) {
    return 'https://dashboard.plaid.com/identity_verification/sessions/' + plaidId;
  }

  /**
   * Keep history of plaid ID Verification sessions
   *
   */
  private static String plaidLinksHistoryFormatter(String plaidLink, String existingHistory) {
    // Parse the existing history into a list if it exists
    List<String> formattedLinks = new List<String>();
    if (!String.isBlank(existingHistory)) {
      formattedLinks.addAll(existingHistory.split('\n'));
    }

    // Add the new link to the list
    formattedLinks.add((formattedLinks.size() + 1) + '- ' + plaidLink);

    // Join the list into a single string separated by newlines
    return String.join(formattedLinks, '\n');
  }
}