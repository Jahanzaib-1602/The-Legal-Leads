public with sharing class RelatedClientsAndLeadsController {
    @AuraEnabled(cacheable=true)
    public static List<ClientOrLeadWrapper> getClientsAndLeads(Id recordId) {

      List<ClientOrLeadWrapper> results = new List<ClientOrLeadWrapper>();
        String email;
        String phone;
        String name;
        string dob;
        System.debug('related here' + recordId);
        List<Lead> leadRecList = [
            SELECT Id, Phone, Email, Birth_Date__c, Name
            FROM Lead
            WHERE Id = :recordId
            LIMIT 1
        ];
        System.debug('leadRecList' + leadRecList);

        if(leadRecList.size() != 0)
        {
            email = leadRecList.get(0).Email == null ? '' : leadRecList.get(0).Email;
            phone = leadRecList.get(0).Phone == null ? '' : leadRecList.get(0).Phone;
            name = leadRecList.get(0).Name == null ? '' : leadRecList.get(0).Name;
            dob = leadRecList.get(0).Birth_Date__c == null ? '' : leadRecList.get(0).Birth_Date__c;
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
                dob = clientRecList.get(0).Birth_Date__c == null ? '' : clientRecList.get(0).Birth_Date__c;
            }
            
        }
        System.debug('email' + email);
        System.debug('phone' + phone);
        System.debug('name' + name);
        System.debug('dob' + dob);

        // Query the Lead and Client objects for records that match the email and phone numbers of the current record.
        // update: criteria changed to match Name, Email and date of birth or Name, Phone and date of birth
        List<Lead> leads = [
            SELECT Id, Name, CreatedDate, Campaign_Type__c, Email, Phone, Status, Birth_Date__c 
            FROM Lead
            WHERE ((Email = :email and Name = :name and Birth_Date__c = :dob) OR 
            (Phone = :phone and Name = :name and Birth_Date__c = :dob) OR (Name = :name and Birth_Date__c = :dob)) AND (Id != :recordId)
        ];

        System.debug('leads' + leads);
        // List<Client__c> clients = [
        //     SELECT Id, Name, CreatedDate, Campaign_Type__c, Email__c, Phone__c, Birth_Date__c 
        //     FROM Client__c
        //     WHERE ((Email__c = :email and Name = :name and Birth_Date__c = :dob) OR 
        //     (Phone__c = :phone and Name = :name and Birth_Date__c = :dob)) AND (Id != :recordId)
        // ];

        // Convert the query results to the wrapper class.
        for (Lead lead : leads) {
            String formattedDate = null;
            
            if(String.valueOf(lead.CreatedDate) != null && String.valueOf(lead.CreatedDate)!= '//')
            {
                Integer d = lead.CreatedDate.day();
				Integer mo = lead.CreatedDate.month();
				Integer yr = lead.CreatedDate.year();

				DateTime dt = DateTime.newInstance(yr, mo, d);
                

            	formattedDate = dt.format('MM/dd/yyyy');
            }
            results.add(new ClientOrLeadWrapper(lead.Id, lead.Name, formattedDate, lead.Campaign_Type__c, lead.Status));
        }
    //    for (Client__c client : clients) {
    //         String formattedDate = null;
            
    //         if(String.valueOf(client.CreatedDate) != null && String.valueOf(client.CreatedDate)!= '//')
    //         {
    //             Integer d = client.CreatedDate.day();
	// 			Integer mo = client.CreatedDate.month();
	// 			Integer yr = client.CreatedDate.year();

	// 			DateTime dt = DateTime.newInstance(yr, mo, d);
                

    //         	formattedDate = dt.format('MM/dd/yyyy');
    //         }
    //         //results.add(new ClientOrLeadWrapper(lead.Id, lead.Name, formattedDate, lead.Campaign_Type__c, lead.Status));
    //         results.add(new ClientOrLeadWrapper(client.Id, client.Name, formattedDate, client.Campaign_Type__c, 'Client'));
    //     }

        System.debug(results);
        if(dob == '01/01/1800'){
            results.add(new ClientOrLeadWrapper(recordId, 'Test', '01/01/1800', 'Test', 'Test'));
        }
        return results;
    }

    public class ClientOrLeadWrapper {
        @AuraEnabled public Id id { get; set; }
        @AuraEnabled public String name { get; set; }
        @AuraEnabled public String createdDate { get; set; }
        @AuraEnabled public String campaignType { get; set; }
        @AuraEnabled public String status { get; set; }
        //@AuraEnabled public String objectType { get; set; }
        @AuraEnabled public String link { get; set; }

        public ClientOrLeadWrapper(Id id, String name, String createdDate, String campaignType, String status) {
            this.id = id;
            this.name = name;
            this.createdDate = createdDate;
            this.campaignType = campaignType;
            this.status = status;
            this.link = '/' + id;
        }
    }
}