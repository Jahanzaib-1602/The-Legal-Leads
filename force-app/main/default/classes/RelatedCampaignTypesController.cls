public class RelatedCampaignTypesController {
    
    public static void getRelatedCampaignTypes(List<Client__c> clientList){
        System.debug(clientList);
        if(clientList.size()==0) return;
        //if(recordId == null) return null;
        //List<PhoneAndEmail> triggerPhoneAndEmail = new List<PhoneAndEmail>();
        List<String> phones = new List<String>();
        List<String> emails = new List<String>();
        List<Client__c> toUpdate = new List<Client__c>();
        for(Client__c c: clientList){
            // consider re check regarding this one 
            if(String.isBlank(c.Phone__c) && String.isBlank(c.Email__c)){
                break;
            }
            phones.add(c.Phone__c);
            emails.add(c.Email__c);
        }
        
        List<Client__c> relatedClients = [SELECT Campaign_Type__c, Fliped_To__c, Phone__c, Email__c 
                                      FROM Client__c
									WHERE Phone__c IN :phones AND Email__c IN :emails];
        
        System.debug(relatedClients.size());
        if(relatedClients.size()==0) return;
        

        for(Client__c c: clientList){
            List<Client__c> relClients = new List<Client__c>();
            
            for(Client__c related: relatedClients){
                if(related.Phone__c == c.Phone__c && related.Email__c == c.Email__c){
                    relClients.add(related);
                }
            }
            System.debug(relClients);
            if(relClients.size()==0) break;
            String fliped = '';
            for(Client__c related: relClients){
                   //System.debug(related + related.Campaign_Type__c);
                if(String.isBlank(fliped)){
                    fliped = related.Campaign_Type__c;
                }else{
                    fliped = fliped + ', ' + related.Campaign_Type__c;
                }   
            }
            
            System.debug(fliped);
            
            for(Client__c related: relClients){
                if(related.Fliped_To__c == fliped) continue;
                related.Fliped_To__c = fliped;
                toUpdate.add(related);
            }
            
        }
        System.debug(toUpdate.size());
        System.debug(toUpdate);
        if(toUpdate.size()!=0){
        	update toUpdate;
        }
    }
    
    public static void getRelatedCampaignTypesDelete(List<Client__c> clientList){
        if(clientList.size()==0) return;
        System.debug(clientList);
        //if(recordId == null) return null;
        //List<PhoneAndEmail> triggerPhoneAndEmail = new List<PhoneAndEmail>();
        List<String> phones = new List<String>();
        List<String> emails = new List<String>();
        List<Id> clientIds = new List<Id>();
        List<Client__c> toUpdate = new List<Client__c>();
        for(Client__c c: clientList){
            if(c.Phone__c == null && c.Email__c == null){
                break;
            }
            phones.add(c.Phone__c);
            emails.add(c.Email__c);
            clientIds.add(c.Id);
        }
        
        List<Client__c> relatedClients = [SELECT Campaign_Type__c, Fliped_To__c, Phone__c, Email__c 
                                      FROM Client__c
									WHERE Phone__c IN :phones AND Email__c IN :emails AND Id NOT IN :clientIds];
        /*for(Client__c c: clientList){
            c.Fliped_To__c= '';
        }*/
        System.debug(relatedClients.size());
        if(relatedClients.size()==0) return;
        

        for(Client__c c: clientList){
            List<Client__c> relClients = new List<Client__c>();
            
            for(Client__c related: relatedClients){
                if(related.Phone__c == c.Phone__c && related.Email__c == c.Email__c){
                    relClients.add(related);
                }
            }
            System.debug(relClients);
            if(relClients.size()==0) break;
            String fliped = '';
            for(Client__c related: relClients){
                if(String.isBlank(fliped)){
                    fliped = related.Campaign_Type__c;
                }else{
                    fliped = fliped + ', ' + related.Campaign_Type__c;
                }
            }
            
            for(Client__c related: relClients){
                if(related.Fliped_To__c == fliped) continue;
                related.Fliped_To__c = fliped;
                toUpdate.add(related);
            }
            
        }
        System.debug(toUpdate);
        if(toUpdate.size()!=0){
        	update toUpdate;
        }
    }
    
    public static List<Client__c> checkFlipedField(List<Client__c> news, List<Client__c> olds){
        List<String> newFliped = new List<String>();
        List<String> oldFliped = new List<String>();
        List<Client__c> toUpdate = new List<Client__c>();
        
        for(Client__c c: news){
            if(String.isBlank(c.Fliped_to__c)){
                newFliped.add('');
            }else{
                newFliped.add(c.Fliped_to__c);
            }
            
        }
        for(Client__c c: olds){
            if(String.isBlank(c.Fliped_to__c)){
                oldFliped.add('');
            }else{
                oldFliped.add(c.Fliped_to__c);
            }
        }
        System.debug(newFliped);
        System.debug(oldFliped);
        Integer size = newFliped.size();
        System.debug(size);
        if(size == 0) return toUpdate;
        for(Integer i = 0; i < size; i++)
        {
            if(newFliped.get(i) == oldFliped.get(i)) continue;
            toUpdate.add(news.get(i));
              System.debug(news.get(i));
        }
        
        System.debug(toUpdate.size());
        return toUpdate;
    }
    
    public static List<Client__c> checkIfNotRelatedAnymore(List<Client__c> news, List<Client__c> olds){

        List<Client__c> toUpdate = new List<Client__c>();

        Integer size = news.size();
        System.debug(size);
        if(size == 0) return toUpdate;
        for(Integer i = 0; i < size; i++)
        {
            if(news.get(i).Phone__c != olds.get(i).Phone__c || news.get(i).Email__c != olds.get(i).Email__c) continue;
        		toUpdate.add(olds.get(i));
              	System.debug(olds.get(i));
        }
        
        System.debug(toUpdate.size());
        return toUpdate;
    }
}