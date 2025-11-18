public with sharing class RelatedChangesTrackerController {
    
    @AuraEnabled(cacheable=false)
    public static List<ClientsTableChangesWrapper> getListOfTrackingChanges(Id recordId)
    {
        //System.debug(recordId);

        if(recordId == null) return null;
        String email;
        String phone;
        String name;
        String unformattedDob;

        List<Lead> leadRecList = [
            SELECT Id, Phone, Email, Name, Birth_Date__c
            FROM Lead
            WHERE Id = :recordId
            LIMIT 1
        ];
        System.debug('leadRecList: '+leadRecList);
        if(leadRecList.size() != 0)
        {
            email = leadRecList.get(0).Email == null ? '' : leadRecList.get(0).Email;
            phone = leadRecList.get(0).Phone == null ? '' : leadRecList.get(0).Phone;
            name = leadRecList.get(0).Name == null ? '' : leadRecList.get(0).Name;
            unformattedDob = leadRecList.get(0).Birth_Date__c == null ? '' : leadRecList.get(0).Birth_Date__c;

        }else {
            List<Client__c> clientRecList = [
                SELECT Id, Phone__c, Email__c, Name, Birth_Date__c
                FROM Client__c
                WHERE Id = :recordId
                LIMIT 1
            ];
            if(clientRecList.size() !=0)
            {
                email = clientRecList.get(0).Email__c == null ? '' : clientRecList.get(0).Email__c;
                phone = clientRecList.get(0).Phone__c == null ? '' : clientRecList.get(0).Phone__c;
                name = clientRecList.get(0).Name == null ? '' : clientRecList.get(0).Name;
                unformattedDob = clientRecList.get(0).Birth_Date__c == null ? '' : clientRecList.get(0).Birth_Date__c;
            }
            System.debug('clientRecList: '+clientRecList);
            
        }

        System.debug('email: '+email);
        System.debug('phone: '+phone);
        System.debug('name: '+name);
        System.debug('dob: '+unformattedDob);
        string dob = convertDateFormat(unformattedDob);
        System.debug('dob: '+dob);
        //Get all related clients

        List<Client__c> clients = [
            SELECT Id, Name, Phone__c, Email__c,Firm2__r.Name,Campaign_Type__c, Retain_Date__c,
            Birth_Date__c
            FROM Client__c
            where ((Email__c = :email and Birth_Date__c = :dob) OR 
            (Phone__c = :phone and Birth_Date__c = :dob)) AND (Id != :recordId)
            ORDER BY LastModifiedDate DESC
        ];
        // List<Client__c> clients = [
        //     SELECT Id, Name, Phone__c, Email__c,Firm2__r.Name,Campaign_Type__c, Retain_Date__c,
        //     Birth_Date__c
        //     FROM Client__c
        //     where (Phone__c = :phone and Birth_Date__c = :dob) AND (Id != :recordId)
        // ];
        System.debug('here clients: '+clients);


        Map<Id, ClientsTableChangesWrapper> clientMap = new Map<Id, ClientsTableChangesWrapper>();

        for (Client__c client : clients) {
            if(client.Id == recordId){
                continue;
            }
            
            String formattedDate = null;
            
            if(String.valueOf(client.Retain_Date__c) != null && String.valueOf(client.Retain_Date__c)!= '//')
            {
                Integer d = client.Retain_Date__c.day();
				Integer mo = client.Retain_Date__c.month();
				Integer yr = client.Retain_Date__c.year();

				DateTime dt = DateTime.newInstance(yr, mo, d);
                
                System.debug(dt);

            	formattedDate = dt.format('MM/dd/yyyy');
            }
       
            clientMap.put(client.Id, new ClientsTableChangesWrapper(client.id, client.Name, client.Campaign_Type__c, client.Firm2__r.Name, formattedDate, null));
            //clientMap.put(client.Id, new ClientsTableChangesWrapper(client.id, client.Name, client.Campaign_Type__c, client.Firm2__r.Name, client.Retain_Date__c, null));
        }
        System.debug('clientMap: '+clientMap);

        List<ClientsTableChangesWrapper> resultList = new List<ClientsTableChangesWrapper>();

        for(ClientsTableChangesWrapper ctcw : clientMap.values())
        {
            // if(String.valueOf(ctcw.retainDate) != null && String.valueOf(ctcw.retainDate)!= '//')
            // if(ctcw.retainDate!=null && ctcw.retainDate != '//')
            // {
                resultList.add(ctcw);
            // }
        }
        //System.debug(resultList);
        System.debug('resultList: '+resultList);
        return resultList;
/*
        //Get all changes

        List<Client_Historical_Tracking__c> chtList = new List<Client_Historical_Tracking__c>([
            SELECT Id, Name, Client__c, Field__c, New_Value__c, Old_Value__c, CreatedDate
            FROM Client_Historical_Tracking__c
            WHERE Client__c IN :clientMap.keySet()
            ORDER BY Name DESC NULLS LAST
            LIMIT 50000
        ]);


        //Map<DateTimeAndId, ChangesForOneUpdate> updateMap = new Map<DateTimeAndId, ChangesForOneUpdate>();
        Map<String, ChangesForOneUpdate> updateMap = new Map<String, ChangesForOneUpdate>();

        for(Client_Historical_Tracking__c cht: chtList)
        {
            DateTimeAndId dateId = new DateTimeAndId(cht.Client__c, cht.CreatedDate);
            ChangesForOneUpdate cfou = new ChangesForOneUpdate();

            //if(updateMap.containsKey(dateId))
            if(updateMap.containsKey(String.valueOf(cht.Client__c) + ';' + String.valueOf(cht.CreatedDate)))
            {
                //cfou = updateMap.get(dateId);
                cfou = updateMap.get(String.valueOf(cht.Client__c) + ';' + String.valueOf(cht.CreatedDate));
                cfou.oneChangeList.add(cht);
                //updateMap.put(dateId, cfou);
                updateMap.put(String.valueOf(cht.Client__c) + ';' + String.valueOf(cht.CreatedDate), cfou);
            }else
            {
                
                cfou.oneChangeList.add(cht);
                //updateMap.put(dateId, cfou);
                updateMap.put(String.valueOf(cht.Client__c) + ';' + String.valueOf(cht.CreatedDate), cfou);
            }
        }

        List<String> dateIdList = new List<String>(updateMap.keySet()); 

        List<ClientsTableChangesWrapper> returnList = new List<ClientsTableChangesWrapper>();

        // for (DateTimeAndId dateId: dateIdList)
        for (String dateId: dateIdList)
        {
            List<String> Mylist = dateId.split(';');
            // ClientsTableChangesWrapper currentClient  = clientMap.get(dateId.clientId);
            ClientsTableChangesWrapper currentClient  = clientMap.get(Mylist[0]);
            ChangesForOneUpdate cfou = updateMap.get(dateId);
            String clientId = currentClient.clientId;
            String clientName = currentClient.clientName;
            String campaignType = currentClient.campaignType;
            String firm = currentClient.firm;
            String retainDate = currentClient.retainDate;

            returnList.add(new ClientsTableChangesWrapper(clientId, clientName, campaignType, firm, retainDate, DateTime.valueOf(Mylist[1])));
            
            for (Client_Historical_Tracking__c cht: cfou.oneChangeList)
            {
                if(cht.Field__c == 'Firm')
                {
                    currentClient.firm = cht.Old_Value__c;
                }else if (cht.Field__c == 'Retain Date')
                {
                    currentClient.retainDate = cht.Old_Value__c;
                }else if (cht.Field__c == 'Client Name')
                {
                    currentClient.clientName = cht.Old_Value__c;
                }else if (cht.Field__c == 'Campaign')
                {
                    currentClient.campaignType = cht.Old_Value__c;
                }
            }

            clientMap.put(currentClient.clientId, currentClient);
        }

        returnList.sort();
        for(ClientsTableChangesWrapper ctcw : returnList)
        {
            System.debug(ctcw.createdDate);
        }

        return returnList;
*/
    }


/*      private class DateTimeAndId implements Comparable{
        public Id clientId {get;set;}
        public DateTime createdDate{get;set;}

        public DateTimeAndId(Id clientId, DateTime createdDate)
        {
            this.clientId = clientId;
            this.createdDate = createdDate;
        }

        public Integer compareTo(Object  compareTo) {

            DateTimeAndId compareToDateTimeAndId = (DateTimeAndId)compareTo;

            if(createdDate < compareToDateTimeAndId.createdDate){
                return 1;
            }else if (createdDate > compareToDateTimeAndId.createdDate){
                return -1;
            }else if((String)clientId < (String)compareToDateTimeAndId.clientId)
            {
                return 1;
            }else if((String)clientId > (String)compareToDateTimeAndId.clientId)
            {
                return -1;
            }else{
                return 0;
            }

        }
    }
*/

/*      private class ChangesForOneUpdate{
        public List<Client_Historical_Tracking__c> oneChangeList = new List<Client_Historical_Tracking__c>();
    }
*/

    public class ClientsTableChangesWrapper{// implements Comparable{
        @AuraEnabled public Id clientId { get; set; }
        @AuraEnabled public String link { get; set; }
        @AuraEnabled public String clientName { get; set; }
        @AuraEnabled public String campaignType { get; set; }
        @AuraEnabled public String firm { get; set; }
        @AuraEnabled public String retainDate { get; set; }
        @AuraEnabled public DateTime createdDate { get; set; }

        public ClientsTableChangesWrapper(
            String clientId,
            String clientName,
            String campaignType,
            String firm,
            String retainDate,
            DateTime createdDate )
        {
            this.clientId = clientId;
            this.link = '/' + clientId;
            this.clientName = clientName;
            this.campaignType = campaignType;
            this.firm = firm;
            this.retainDate = retainDate;
            this.createdDate = createdDate;
        }

        /*public Integer compareTo(Object  compareTo) {
            ClientsTableChangesWrapper ctcw = (ClientsTableChangesWrapper)compareTo;

            if(createdDate > ctcw.createdDate)
            {
                return -1;
            }else if(createdDate < ctcw.createdDate)
            {
                return 1;
            }else{
                return 0;
            }
        }*/
    }

    public static String convertDateFormat(String dateString) {
        // Parse the input date string;
        Pattern datePattern = Pattern.compile('^\\d{1,2}/\\d{1,2}/\\d{4}$'); // Define the pattern for the date format
        Matcher matcher = datePattern.matcher(dateString);
        if (matcher.matches()){
            String[] dateParts = dateString.split('/');
            String day = (dateParts[0].length()<2) ? (Integer.valueOf(dateParts[0]) < 10) ? '0' + dateParts[0] : dateParts[0] : dateParts[0];
            String month = (dateParts[1].length()<2) ? (Integer.valueOf(dateParts[1]) < 10) ? '0' + dateParts[1] : dateParts[1] : dateParts[1];
            String year = dateParts[2];
    
            // Reconstruct the formatted date string
            String formattedDate = day + '/' + month + '/' + year;
    
            System.debug('Formatted Date: ' + formattedDate);
            return formattedDate;   
        }
        return dateString;

    }
}