public with sharing class ModalFieldConfigController {
    
    public class FieldConfigWrapper {
        @AuraEnabled public String fieldApiName;
        @AuraEnabled public Integer order;

        public FieldConfigWrapper(String fieldApiName, Integer order) {
            this.fieldApiName = fieldApiName;
            this.order = order;
        }
    }

    @AuraEnabled(cacheable=true)
    public static List<FieldConfigWrapper> getModalFields(String objectApiName, Integer step, String section) {
        List<FieldConfigWrapper> results = new List<FieldConfigWrapper>();

        List<Require_PII_Verification__mdt> configs = [
            SELECT Field_API_Name__c, Order__c
            FROM Require_PII_Verification__mdt
            WHERE Object_API_Name__c = :objectApiName
            AND Step__c = :step
            AND Section__c = :section
            ORDER BY Order__c ASC
        ];

        for (Require_PII_Verification__mdt cfg : configs) {
            results.add(new FieldConfigWrapper(
                cfg.Field_API_Name__c,
                (Integer)cfg.Order__c
            ));
        }

        return results;
    }
}