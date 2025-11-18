/**
* @File Name : RelatedIPLeadsAndClientsHandler.cls
* @Description : Related IP Leads and Clients Handler class
* @Author : Shrey Patel
* @Last Modified By : Shrey Patel
* @Last Modified On : September 4, 2024
* @Modification Log : 
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | September 4, 2024 |   | Initial Version
**/

public with sharing class RelatedIPLeadsAndClientsHandler {
    @AuraEnabled(cacheable=true)
    public static List<ClientOrLeadWrapper> getClientsAndLeads(Id recordId, String objectType) {

        List<ClientOrLeadWrapper> results = new List<ClientOrLeadWrapper>();
        String mIp;

        if(objectType == 'Lead'){
            Lead lead = [select id, IP_ADDRESS__c from lead where id =: recordId LIMIT 1];
            mIp = lead.IP_ADDRESS__c == null ? null : lead.IP_ADDRESS__c;
        }
        else if (objectType == 'Client__c'){
            Client__c client = [select id, IP_ADDRESS__c from client__c where id =: recordId LIMIT 1];
            mIp = client.IP_ADDRESS__c == null ? null : client.IP_ADDRESS__c;
        }

        if(mIp == null || mIp== '') {
            return results;
        }
        
        if(true){
            List<Lead> relatedIPLead = [SELECT id, Email, Name, Vendor__r.Name, Campaign_Type__c from Lead where (Id != :recordId) and (IP_ADDRESS__c =: mIp)];
            System.debug('relatedIPLead: '+ relatedIPLead);
            if (relatedIPLead.size()>0){
                for(Lead lead: relatedIPLead){
                    results.add( new ClientOrLeadWrapper(lead.id, lead.Name+' (Lead)', lead.Campaign_Type__c, lead.Vendor__r.Name));
                }
            }
        }
        
        if(true){
            List<Client__c> relatedIPClient = [SELECT id, Name, Vendor__r.Name, Campaign_Type__c from Client__c where (Id != :recordId) and (IP_ADDRESS__c =: mIp)];
            System.debug('relatedIPClient: '+ relatedIPClient);
            if (relatedIPClient.size()>0){
                for(Client__c client: relatedIPClient){
                    results.add( new ClientOrLeadWrapper(client.id, client.Name + ' (Client)', client.Campaign_Type__c, client.Vendor__r.Name));
                }
            }
        }
        
        return results;
    }

    public class ClientOrLeadWrapper {
        @AuraEnabled public Id id { get; set; }
        @AuraEnabled public String name { get; set; }
        @AuraEnabled public String campaignType { get; set; }
        @AuraEnabled public String link { get; set; }
        @AuraEnabled public String vendor { get; set; }

        public ClientOrLeadWrapper(Id id, String name, String campaignType, String vendor) {
            this.id = id;
            this.name = name;
            this.campaignType = campaignType;
            this.link = '/' + id;
            this.vendor = vendor;
        }
    }

    @InvocableMethod(label='Check Related IP Vendor')
    public static List<Boolean> checkRelatedIP(List<Id> recordIds) {
        List<Boolean> result = new List<Boolean>();

        if(System.IsBatch() == false && System.isFuture() == false) {
            try {
                List<Lead> lead = [SELECT Id, IP_ADDRESS__c FROM Lead WHERE Id = :recordIds[0] LIMIT 1];
                if(lead.size() > 0){
                    String ip = lead[0].IP_ADDRESS__c;
                    List<Lead> mLeads = [SELECT Id, IP_ADDRESS__c FROM Lead WHERE IP_ADDRESS__c = :ip];
                    if(mLeads.size() > 1) {
                        result.add(true);
                    } else {
                        result.add(false);
                    }
                } else {
                    result.add(false);
                }
            }
            catch (Exception e){
                result.add(false);
            }
        } else {
            result.add(false);
        }

        return result;
    }

}