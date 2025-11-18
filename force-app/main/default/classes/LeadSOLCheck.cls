/**
* @File Name : LeadSOLCheck.cls
* @Description : checks the SOL for the lead based on the firm, campagins, death or alive.
* @Author : Shrey Patel
* @Last Modified By : Shrey Patel
* @Last Modified On : September 25, 2024
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | September 25, 2024 |   | Initial Version
**/

public class LeadSOLCheck {
    @InvocableMethod(label='Check SOL for Lead' description='Check SOL for Lead based on Firm, Campaigns, Death or Alive')
    public static void LeadSOLCheck(List<Id> recordIds) {
        if(System.isBatch() == false && System.isFuture() == false) {
            LeadSOLCheck.checkSOL(recordIds[0]);
        }
    }

    public static void checkSOL(Id recordId) {
        Lead lead = [SELECT Id, Firm__r.Name, Campaign_Type__c, Deceased__c, Date_Deceased__c, Deceased_State__c, State_of_revision_removal__c, SOL_Status__c 
                     FROM Lead WHERE Id = :recordId];
        if(lead == null || lead.Firm__r.Name == null) {
            return;
        }

        String staticResourceName = '';
        if(lead.Firm__r.Name == 'Broughton Partners'){
            if(lead.Campaign_Type__c == 'Hernia Mesh' || lead.Campaign_Type__c == 'PFAS' || lead.Campaign_Type__c == 'NEC') {
                staticResourceName = 'BP_HM_SOL_JSON';
            }
        }

        if(staticResourceName == '') {
            return;
        }

        // Fetch JSON content from Static Resource
        String jsonContent = LeadSOLCheck.getStaticResourceContent(staticResourceName);
        if(jsonContent == '') {
            return;
        }

        // Deserialize JSON into a map
        Map<String, Object> jsonMap = (Map<String, Object>)JSON.deserializeUntyped(jsonContent);
        if(jsonMap == null) {
            return;
        }

        // Determine the state to use for SOL lookup
        String stateCode = lead.Deceased__c=='Yes' ? lead.Deceased_State__c : lead.State_of_revision_removal__c;
        if(stateCode == null || stateCode == '') {
            return;
        }

        // Extract the SOL details for the state from the JSON
        Map<String, Object> stateSOLMap = (Map<String, Object>)jsonMap.get(stateCode);
        if(stateSOLMap == null) {
            return;
        }

        // Determine SOL based on death status (Death Date or MAL)
        String solValue = '';
        if(lead.Deceased__c=='Yes') {
            solValue = (String)stateSOLMap.get('Death');
        } else if ((lead.Deceased__c == null || lead.Deceased__c == 'No') && stateSOLMap.containsKey('PI')) {
            solValue = (String)stateSOLMap.get('PI');
        }

        if(solValue != null && solValue != '') {
            lead.SOL_Status__c = solValue;
            update lead;
        }
    }

    public static String getStaticResourceContent(String staticResourceName) {
        String jsonContent = '';
        StaticResource sr = [SELECT Id, Body FROM StaticResource WHERE Name = :staticResourceName];
        if(sr != null) {
            jsonContent = sr.Body.toString();
        }
        return jsonContent;
    }
}