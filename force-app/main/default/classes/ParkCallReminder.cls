public with sharing class ParkCallReminder {
    @AuraEnabled
    public static Boolean isVendorSet(Id leadId) {
        try {
            // Fetch the Lead record and check if Vendor__c is populated
            Lead lead = [SELECT Vendor__c FROM Lead WHERE Id = :leadId LIMIT 1];
            return lead.Vendor__c != null;
        } catch (Exception e) {
            throw new AuraHandledException('Error retrieving lead information: ' + e.getMessage());
        }
    }
}