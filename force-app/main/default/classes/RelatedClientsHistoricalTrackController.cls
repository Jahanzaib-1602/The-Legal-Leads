public with sharing class RelatedClientsHistoricalTrackController {
    @AuraEnabled(cacheable=false)
    public static List<ClientHistoricalTrackingWrapper> getClientsHistoricalTracking(Id recordId) {

        List<ClientHistoricalTrackingWrapper> results = new List<ClientHistoricalTrackingWrapper>();
        if(recordId == null) return results;
        String email;
        String phone;

        List<Lead> leadRecList = [
            SELECT Id, Phone, Email
            FROM Lead
            WHERE Id = :recordId
            LIMIT 1
        ];
        if(leadRecList.size() != 0)
        {
            email = leadRecList.get(0).Email;
            phone = leadRecList.get(0).Phone;
        }else {
            List<Client__c> clientRecList = [
                SELECT Id, Phone__c, Email__c
                FROM Client__c
                WHERE Id = :recordId
                LIMIT 1
            ];
            if(clientRecList.size() !=0)
            {
                email = clientRecList.get(0).Email__c;
                phone = clientRecList.get(0).Phone__c;
            }
            
        }

        // Query the Client objects for records that match the email and phone numbers of the current record.
        List<Client__c> clients = [
            SELECT Id, Name, Phone__c, Email__c
            FROM Client__c
            WHERE Email__c = :email AND Phone__c = :phone
        ];

        Map<Id, String> clientMap = new Map<Id, String>();

        for (Client__c client : clients) {
            clientMap.put(client.Id, client.Name);
        }

        List<Client_Historical_Tracking__c> chtList = new List<Client_Historical_Tracking__c>([
            SELECT Id, Name, Client__c, Field__c, New_Value__c, Old_VAlue__c, Date_of_Change__c
            FROM Client_Historical_Tracking__c
            WHERE Client__c IN :clientMap.keySet()
            ORDER BY Name DESC NULLS LAST
            LIMIT 50000
        ]);


        for(Client_Historical_Tracking__c cht : chtList)
        {
            results.add(new ClientHistoricalTrackingWrapper(cht.Id, 
                                                            cht.Client__c,
                                                            clientMap.get(cht.Client__c), 
                                                            cht.Field__c, 
                                                            cht.Old_Value__c, 
                                                            cht.New_Value__c, 
                                                            cht.Date_of_Change__c.format()));
        }

        return results;
    }

    public class ClientHistoricalTrackingWrapper {
        @AuraEnabled public Id id { get; set; }
        @AuraEnabled public String clientId { get; set; }
        @AuraEnabled public String clientName { get; set; }
        @AuraEnabled public String fieldName { get; set; }
        @AuraEnabled public String oldValue { get; set; }
        @AuraEnabled public String newValue { get; set; }
        @AuraEnabled public String dateOfChange { get; set; }
        @AuraEnabled public String link { get; set; }

        public ClientHistoricalTrackingWrapper(
            Id id, 
            String clientId,
            String clientName, 
            String fieldName, 
            String oldValue, 
            String newValue, 
            String dateOfChange) 
        {
            this.id = id;
            this.clientId = clientId;
            this.clientName = clientName;
            this.fieldName = fieldName;
            this.dateOfChange = dateOfChange;
            this.oldValue = oldValue;
            this.newValue = newValue;
            this.link = '/' + clientId;
        }
    }
}