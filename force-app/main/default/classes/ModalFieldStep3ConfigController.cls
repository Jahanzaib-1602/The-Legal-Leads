public with sharing class ModalFieldStep3ConfigController {
  public class FieldConfigWrapper {
    @AuraEnabled
    public String fieldApiName;
    @AuraEnabled
    public Integer order;

    public FieldConfigWrapper(String fieldApiName, Integer order) {
      this.fieldApiName = fieldApiName;
      this.order = order;
    }
  }

  @AuraEnabled(cacheable=true)
  public static List<FieldConfigWrapper> getModalFieldsStep3(
    String objectApiName,
    Integer step,
    String section,
    Id leadId
  ) {
    System.debug(
      'getModalFieldsStep3 called with: objectApiName=' +
        objectApiName +
        ', step=' +
        step +
        ', section=' +
        section +
        ', leadId=' +
        leadId
    );

    // Step 1: Query the Lead record with all needed fields
    Lead leadRecord = [
      SELECT
        Date_Deceased__c,
        Calling_for_yourself_or_someone_else__c,
        OBO_Birth_Date__c,
        vis_date_of_birth__c
      FROM Lead
      WHERE Id = :leadId
    ];

    // Step 2: Apply the business logic for OBO detection with better logging
    Boolean useOboData = false;
    String oboReason = 'Not an OBO case';

    if (leadRecord.Date_Deceased__c != null) {
      useOboData = true;
      oboReason = 'Person is deceased (Date_Deceased__c present)';
    } else if (String.isNotBlank(leadRecord.Calling_for_yourself_or_someone_else__c)) {
      String callingFor = leadRecord.Calling_for_yourself_or_someone_else__c.toLowerCase();
      if (callingFor == 'someone else' || callingFor == 'loved one') {
        useOboData = true;
        oboReason = 'Calling on behalf of: ' + leadRecord.Calling_for_yourself_or_someone_else__c;
      }
    }

    System.debug('OBO Detection: ' + useOboData + ' - ' + oboReason);
    System.debug(
      'Lead Birth Date: OBO_Birth_Date__c=' +
        leadRecord.OBO_Birth_Date__c +
        ', vis_date_of_birth__c=' +
        leadRecord.vis_date_of_birth__c
    );

    // Step 3: Use the result to build the list of fields to show
    Set<Integer> allowedOrders = new Set<Integer>();
    if (useOboData) {
      // FIX: You need to ADD the order numbers for OBO cases - this was missing!
      allowedOrders.add(5); // vis_date_of_birth__c
      allowedOrders.add(7); // OBO_Birth_Date__c
      System.debug('OBO Case: Including field orders ' + allowedOrders);
    } else {
      // Standard case fields
      allowedOrders.add(1); // Birth_Date__c
      allowedOrders.add(3); // plaid_birthdate__c
      allowedOrders.add(5); // vis_date_of_birth__c
      System.debug('Regular Case: Including field orders ' + allowedOrders);
    }

    // Step 4: Query the metadata using the determined order numbers
    List<Modal_Field_Step3_Setup__mdt> configs = [
      SELECT Field_API_Name__c, Order__c
      FROM Modal_Field_Step3_Setup__mdt
      WHERE
        Object_API_Name__c = :objectApiName
        AND Step__c = :step
        AND Section__c = :section
        AND Order__c IN :allowedOrders
      ORDER BY Order__c ASC
    ];

    System.debug('Found ' + configs.size() + ' field configurations in custom metadata');
    for (Modal_Field_Step3_Setup__mdt cfg : configs) {
      System.debug('Field config: ' + cfg.Field_API_Name__c + ' (Order: ' + cfg.Order__c + ')');
    }

    // Step 5: Prepare and return the results
    List<FieldConfigWrapper> results = new List<FieldConfigWrapper>();
    for (Modal_Field_Step3_Setup__mdt cfg : configs) {
      results.add(new FieldConfigWrapper(cfg.Field_API_Name__c, (Integer) cfg.Order__c));
    }

    System.debug('Returning ' + results.size() + ' field configurations');
    return results;
  }
}