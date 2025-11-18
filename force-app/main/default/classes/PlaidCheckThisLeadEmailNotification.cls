public without sharing class PlaidCheckThisLeadEmailNotification implements Queueable, Database.AllowsCallouts {
  private Id leadId;

  /**
   * Wrapper class for Flow input
   */
  public class FlowInput {
    @InvocableVariable(
      label='Lead ID'
      description='The ID of the Lead record to process'
      required=true
    )
    public Id leadId;
  }

  // constructor for class
  public PlaidCheckThisLeadEmailNotification(Id leadId) {
    this.leadId = leadId;
  }

  /**
   * This function will make a call to the Status endpoint and check for Address type
   * Focus only returning email if address.type == Commercial only
   *
   */
  public void execute(QueueableContext context) {
    // to save API LOGS
    List<Api_Log__c> apilogs = new List<Api_Log__c>();

    try {
      // Query Plaid ID from lead
      Lead lead = [
        SELECT
          Id,
          Name,
          Primary_Number__c,
          Plaid_ID__c,
          Vendor__c,
          Vendor__r.Name,
          Plaid_Address_Type_Email_Sent__c
        FROM Lead
        WHERE Id = :leadId
        LIMIT 1
      ];

      String plaidId = lead.Plaid_ID__c == null ? 'N/A' : lead.Plaid_ID__c;
      String leadName = lead.Name == null ? 'N/A' : lead.Name;
      String phone = lead.Primary_Number__c == null ? 'N/A' : lead.Primary_Number__c;
      String vendorName = lead.Vendor__r != null ? 'N/A' : lead.Vendor__r.Name;

      String endpoint = createEndpoint(lead.Plaid_ID__c);
      String authToken = 'GUuWroE7XYuk3legdsgganQ7XqJQrDowT40sU0cagLHiCT6R';

      Http http = new Http();

      // Build http request and set appropriate headers
      HttpRequest request = new HttpRequest();
      request.setEndpoint(endpoint);
      request.setMethod('GET');
      request.setHeader('Authorization', authToken);
      request.setHeader('Content-Type', 'application/json');

      // build the response handler
      HttpResponse response = http.send(request);
      // check condition of the response

      if (response.getStatusCode() == 200) {
        // Parse the response and update the lead record
        Map<String, Object> responseBody = (Map<String, Object>) JSON.deserializeUntyped(
          response.getBody()
        );

        // Get the address type
        List<String> addressTypeKeys = new List<String>{ 'kyc_check', 'address', 'type' };
        List<String> poBoxKeys = new List<String>{ 'kyc_check', 'address', 'po_box' };

        // Add API logs
        Api_Log__c apiSuccess = new Api_Log__c();
        apiSuccess.Response_Body__c = response.getBody();
        apiSuccess.Response_Code__c = String.valueOf(response.getStatusCode());
        apiSuccess.Method_Type__c = 'GET';
        apiSuccess.Endpoint__c = endpoint;
        apilogs.add(apiSuccess);
        insert apilogs;

        // check the address type if plaid status not null
        // get address type
        if (responseBody.containsKey('result')) {
          // Parse just result
          Map<String, Object> result = (Map<String, Object>) responseBody.get('result');

          String addressType = getNestedValue(result, addressTypeKeys);
          String poBox = getNestedValue(result, poBoxKeys);

          System.debug('Address Type: ' + addressType); // Output: "commercial"
          System.debug('PO Box: ' + poBox); // Output: "yes"

          // check if address type is Commercial or PC Box
          if (addressType == 'commercial' || poBox == 'yes') {
            System.debug('Entered: Address Type is Commercial or PO Box');
            if (lead.Plaid_Address_Type_Email_Sent__c == false) {
              System.debug('Entered: Email Sending');
              sendEmailNotification(leadId, plaidId, addressType, poBox);
              System.debug('Email sent!');
            }
          }
        }
      } else {
        System.debug('ERRORS HAPPENED>>>>>> CHECK api LOGS');
        Api_Log__c apiFailure = new Api_Log__c();
        apiFailure.Response_Body__c = response.getBody();
        apiFailure.Response_Code__c = String.valueOf(response.getStatusCode());
        apiFailure.Method_Type__c = 'GET';
        apiFailure.Endpoint__c = endpoint;
        apilogs.add(apiFailure);
        insert apilogs;
      }
    } catch (Exception e) {
      System.debug('Exception in response' + e.getMessage());
    }
  }

  /**
   * Invocable Method to allow this class to be called from a Flow
   */
  @InvocableMethod(
    label='Check Plaid Address Type'
    description='Checks the Plaid Address Type and sends an email if conditions are met.'
  )
  public static void invokeFromFlow(List<FlowInput> inputs) {
    // Loop through each input and enqueue the Queueable job
    for (FlowInput input : inputs) {
      System.enqueueJob(new PlaidCheckThisLeadEmailNotification(input.leadId));
    }
  }

  /**
   * Generates Plaid Verification URL for a given lead
   *
   * @param plaidId The plaid ID of the lead
   * @return String: The URL for the plaid verification session
   */
  private static String createPlaidUrl(String plaidId) {
    return 'https://dashboard.plaid.com/identity_verification/sessions/' + plaidId;
  }

  private static String createEndpoint(String plaidId) {
    return 'https://idcheck.expressmarketinginc.com/status/?ID=' +
      EncodingUtil.urlEncode(plaidId, 'UTF-8');
  }

  private static String getNestedValue(Map<String, Object> parsedResponse, List<String> keys) {
    for (String key : keys) {
      // Loop through each key in the list of keys
      if (parsedResponse.containsKey(key)) {
        // Check if the current key exists in the map
        Object value = parsedResponse.get(key); // Get the value associated with the key

        // Check if the value is a Map<String, Object> for further traversal
        if (value instanceof Map<String, Object>) {
          parsedResponse = (Map<String, Object>) value; // Cast to Map<String, Object> and continue
        } else {
          return (String) value; // If it's not a map, cast it to String and return
        }
      } else {
        return null; // If the key is not found, return null
      }
    }
    return null; // Return null if the keys do not lead to a String value
  }

  // Email team is lead is pending Id Verification
  private static void sendEmailNotification(
    String leadId,
    String plaidId,
    String addressType,
    String poBox
  ) {
    // Query Plaid ID from lead
    Lead lead = [
      SELECT
        Name,
        Primary_Number__c,
        Plaid_ID__c,
        Vendor__c,
        Vendor__r.Name,
        ID_Verification_Status__c,
        Plaid_Address_Type_Email_Sent__c
      FROM Lead
      WHERE Id = :leadId
      LIMIT 1
    ];
    // Send Email Alert
    EmailTemplate emailTemplate = [
      SELECT Id, DeveloperName, Subject, HtmlValue, Body
      FROM EmailTemplate
      WHERE DeveloperName = 'Plaid_Check_Address_Type_Lead'
    ];

    emailTemplate = [
      SELECT Id, Subject, HtmlValue, Body
      FROM EmailTemplate
      WHERE DeveloperName = 'Plaid_Check_Address_Type_Lead'
    ];
    String emailBody = emailTemplate.HtmlValue;

    String plaidUrlDash = createPlaidUrl(plaidId);
    System.debug('Plaid URL: ' + plaidUrlDash);

    emailBody = emailBody.replace('{!Lead.Name}', lead.Name != null ? lead.Name : 'N/A');
    emailBody = emailBody.replace('{!Lead.plaidId}', plaidId);
    emailBody = emailBody.replace('{!Lead.AddressType}', addressType);
    emailBody = emailBody.replace('{!Lead.PoBox}', poBox);
    emailBody = emailBody.replace('{!Lead.PlaidDashUrl}', plaidUrlDash);
    emailBody = emailBody.replace(
      '{!Lead.VendorName}',
      lead.Vendor__r.Name != null ? lead.Vendor__r.Name : 'N/A'
    );

    // // Create a URL for the Salesforce record
    // String clientUrl = clientRecord.Id != null ? 'https://thelegalleads.lightning.force.com/lightning/r/Client__c/' + clientRecord.Id + '/view' : '#';
    // emailBody = emailBody.replace('https://thelegalleads.lightning.force.com/lightning/r/Client__c/{!Client__c.Id}/view', clientUrl);
    // Get the base URL of the current Salesforce org using Site class
    String baseUrl = URL.getOrgDomainURL().toExternalForm();

    // Create a URL for the Salesforce Client__c record
    String leadUrl = leadId != null ? baseUrl + '/lightning/r/Lead/' + leadId + '/view' : '#';

    // Replace the merge field with the dynamically generated URL in the email body
    emailBody = emailBody.replace(
      'https://thelegalleads.lightning.force.com/lightning/r/Lead/{!Lead.Id}/view',
      leadUrl
    );

    Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
    mail.setTemplateId(emailTemplate.Id);
    mail.setTargetObjectId('0058a00000KivE9AAJ');
    // Set the HTML body with the merged data
    mail.setHtmlBody(emailBody);
    // mail.setWhatId('a01VD000009hrySYAQ');
    // mail.setWhatId(leadId);
    mail.setSubject('Plaid Commercial/PO Box Address Type');
    mail.setToAddresses(
      new List<String>{
        'bernal.a@thelegalleads.com',
        'michael.bui@thelegalleads.com',
        'gus.j@thelegalleads.com',
        'briana.m@thelegalleads.com',
        'accounting@thelegalleads.com',
        'Joseph.H@thelegalleads.com',
        'mareina.h@thelegalleads.com',
        'tiffany.g@thelegalleads.com'
      }
    );
    mail.setSaveAsActivity(false);
    Messaging.sendEmail(new List<Messaging.SingleEmailMessage>{ mail });

    lead.Plaid_Address_Type_Email_Sent__c = true;
    update lead;

    System.debug('[Plaid Address Type Check]: Email sent');
  }
}