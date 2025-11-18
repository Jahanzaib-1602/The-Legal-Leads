public class ClientCaseMappingHandler {

    public static void UpdateClients(List<Case> triggers){
               
        List<Case> replacementCases = new List<Case>();
        
        for(Case caseRecord :triggers){
            System.debug(caseRecord.Reason__c);
            if(caseRecord.Reason__c == 'REPLACEMENT REQUESTS'){
                replacementCases.add(caseRecord);
            }
        }
        
        if(replacementCases.size()!=0){
            ReplacementRequest(replacementCases);
        }
        
    }
    
    public static void ReplacementRequest(List<Case> replacementCases){
        List<Id> clientIds = new List<Id>();
        for(Case caseRecord: replacementCases){
            clientIds.add(caseRecord.Lead_Name__c);
        }
        List<Client_To_Case__mdt> CCList = new List<Client_To_Case__mdt>([SELECT Client_Field__c, Case_Field__c FROM Client_To_Case__mdt]);
        
        Map<String,String> ClientCaseMap = new Map<String, String>();
        for(Client_To_Case__mdt cc: CCList){
            if(cc.Client_Field__c.contains('Replacement')){
                ClientCaseMap.put(cc.Client_Field__c, cc.Case_Field__c);
            }
        }
        
         String queryString = 'Select ID';
         String objName = ' From Client__c where Id IN :clientIds';
         for(String key:ClientCaseMap.KeySet())
         {
             queryString += ',' + key;
         }
        queryString += objName;
        List<Client__c> clientList = Database.query(queryString);
        
        for(Case caseRecord :replacementCases){
            Client__c client = new Client__c();
            for(Client__c clientRecord: clientList){
                if(caseRecord.Lead_Name__c == clientRecord.Id){
                    client = clientRecord;
                }
            }
            for(String cc:ClientCaseMap.keySet()){
                client.put(cc, caseRecord.get(ClientCaseMap.get(cc)));
            }
        }
        
        update clientList;
    }
    
}