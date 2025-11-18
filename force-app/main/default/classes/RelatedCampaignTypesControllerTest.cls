@IsTest 
public class RelatedCampaignTypesControllerTest {

    @TestSetup
    static void makeData(){
        List<Client__c> clientList = new List<Client__c>();
        // Create client records and add them to the clientList
        Client__c client1 = new Client__c(Phone__c = '1234567890', Email__c = 'test1@example.com' , campaign_type__c = 'CPAP');
        Client__c client2 = new Client__c(Phone__c = '1234567890', Email__c = 'test1@example.com', campaign_type__c = 'AFFF');
        Client__c client3 = new Client__c(Phone__c = '4565456654', Email__c = 'test2@example.com' , campaign_type__c = 'Belviq - Tier 2');
        Client__c client4 = new Client__c(Phone__c = '7898798987', Email__c = 'test3@example.com', campaign_type__c = 'Hair Products');
        Client__c client5 = new Client__c(Phone__c = '4565456654', Email__c = 'test2@example.com' , campaign_type__c = 'CPAP');
        // Client__c client5 = new Client__c(Phone__c = '1234567890', Email__c = 'test1@example.com' , campaign_type__c = 'CPAP');
        // Client__c client6 = new Client__c(Phone__c = '1234567890', Email__c = 'test1@example.com', campaign_type__c = 'AFFF');
        // Client__c client7 = new Client__c(Phone__c = '4565456654', Email__c = 'test2@example.com' , campaign_type__c = 'Belviq - Tier 2');
        // Client__c client8 = new Client__c(Phone__c = '7898798987', Email__c = 'test3@example.com', campaign_type__c = 'Hair Products');
        clientList.add(client1);
        clientList.add(client2);
        clientList.add(client3);
        clientList.add(client4);
        // Insert test records
        insert clientList;
    }

    @IsTest 
    public static void testInsert() {
    //   List<Client__c> clientList = new List<Client__c>();
    //     // Create client records and add them to the clientList
    //     Client__c client1 = new Client__c(Phone__c = '1234567890', Email__c = 'test1@example.com' , campaign_type__c = 'CPAP');
    //     Client__c client2 = new Client__c(Phone__c = '1234567890', Email__c = 'test1@example.com', campaign_type__c = 'AFFF');
    //     Client__c client3 = new Client__c(Phone__c = '4565456654', Email__c = 'test2@example.com' , campaign_type__c = 'Belviq - Tier 2');
    //     Client__c client4 = new Client__c(Phone__c = '7898798987', Email__c = 'test3@example.com', campaign_type__c = 'Hair Products');
    //     clientList.add(client1);
    //     clientList.add(client2);
    //     clientList.add(client3);
    //     clientList.add(client4);
    //     // Insert test records
    //     insert clientList;
        Client__c client1 = new Client__c(Phone__c = '1234567890', Email__c = 'test1@example.com' , campaign_type__c = 'Belviq - Tier 1');
        Client__c client2 = new Client__c(Phone__c = '4565456654', Email__c = 'test2@example.com' , campaign_type__c = 'Belviq - Tier 1');


        List<Client__c> triggerList = new List<Client__c>();
        triggerList.add(client1);
        triggerList.add(client2);

        insert triggerList;
        
        // Call the method to be tested
        // RelatedCampaignTypesController.getRelatedCampaignTypes(clientList);
        // RelatedCampaignTypesController.getRelatedCampaignTypes(triggerList);

        
        // Verify the results
        List<Client__c> updatedClients = [SELECT Fliped_To__c, Campaign_Type__c, Phone__c FROM Client__c];

        List<String> relatedCampType1 = new List<String>();
        List<String> relatedCampType2 = new List<String>();

        for(Client__c client: updatedClients)
        {
            if(client.Phone__c == '1234567890'){
                relatedCampType1.add(client.Campaign_Type__c);
            }

            if(client.Phone__c == '4565456654'){
                relatedCampType2.add(client.Campaign_Type__c);
            }
        }

        relatedCampType1.sort();
        relatedCampType2.sort();

        for(Client__c client: updatedClients){
            if(client.Phone__c == '1234567890'){
                List<String> fliped = client.Fliped_To__c.split(', ');
                fliped.sort();
                System.assertEquals(relatedCampType1, fliped);
            }
            if(client.Phone__c == '4565456654'){
                List<String> fliped = client.Fliped_To__c.split(', ');
                fliped.sort();
                System.assertEquals(relatedCampType2, fliped);
            }
        }
        
    //     // Assert that the Fliped_To__c field is updated correctly for related client 
    //     System.assertEquals('CPAP,AFFF', updatedClients[0].Fliped_To__c);
    //     System.assertEquals('CPAP,AFFF', updatedClients[1].Fliped_To__c);
    //    // Assert that the Fliped_To__c field is did not got updated for non related client 
    //     System.assertEquals('Belviq - Tier 2', updatedClients[2].Fliped_To__c);
    //     System.assertEquals('Hair Products', updatedClients[3].Fliped_To__c);

    }

    @IsTest 
    public static void testDelete(){

        Client__c client1 = new Client__c(Phone__c = '1234567890', Email__c = 'test1@example.com' , campaign_type__c = 'Belviq - Tier 1');
        Client__c client2 = new Client__c(Phone__c = '4565456654', Email__c = 'test2@example.com' , campaign_type__c = 'Belviq - Tier 1');


        List<Client__c> triggerList = new List<Client__c>();
        triggerList.add(client1);
        triggerList.add(client2);

        insert triggerList;

        delete triggerList;

        List<Client__c> updatedClients = [SELECT Fliped_To__c, Campaign_Type__c, Phone__c FROM Client__c];

        List<String> relatedCampType1 = new List<String>();
        List<String> relatedCampType2 = new List<String>();

        for(Client__c client: updatedClients)
        {
            if(client.Phone__c == '1234567890'){
                relatedCampType1.add(client.Campaign_Type__c);
            }

            if(client.Phone__c == '4565456654'){
                relatedCampType2.add(client.Campaign_Type__c);
            }
        }

        relatedCampType1.sort();
        relatedCampType2.sort();

        for(Client__c client: updatedClients){
            if(client.Phone__c == '1234567890'){
                List<String> fliped = client.Fliped_To__c.split(', ');
                fliped.sort();
                System.assertEquals(relatedCampType1, fliped);
            }
            if(client.Phone__c == '4565456654'){
                List<String> fliped = client.Fliped_To__c.split(', ');
                fliped.sort();
                System.assertEquals(relatedCampType2, fliped);
            }
        }

    }

    @IsTest 
    public static void testUpdate(){
        Client__c client1 = new Client__c(Phone__c = '1234567890', Email__c = 'test1@example.com' , campaign_type__c = 'Belviq - Tier 1');
        Client__c client2 = new Client__c(Phone__c = '4565456654', Email__c = 'test2@example.com' , campaign_type__c = 'Belviq - Tier 1');


        List<Client__c> triggerList = new List<Client__c>();
        triggerList.add(client1);
        triggerList.add(client2);

        insert triggerList;

        triggerList[0].Phone__c = '7898798987';
        triggerList[0].Email__c = 'test3@example.com';
        triggerList[1].Campaign_Type__c = 'Hair Products';

        update triggerList;

        List<Client__c> updatedClients = [SELECT Fliped_To__c, Campaign_Type__c, Phone__c FROM Client__c];

        List<String> relatedCampType1 = new List<String>();
        List<String> relatedCampType2 = new List<String>();
        List<String> relatedCampType3 = new List<String>();

        for(Client__c client: updatedClients)
        {
            if(client.Phone__c == '1234567890'){
                relatedCampType1.add(client.Campaign_Type__c);
            }

            if(client.Phone__c == '4565456654'){
                relatedCampType2.add(client.Campaign_Type__c);
            }
            if(client.Phone__c == '7898798987'){
                relatedCampType3.add(client.Campaign_Type__c);
            }
        }

        relatedCampType1.sort();
        relatedCampType2.sort();
        relatedCampType3.sort();

        for(Client__c client: updatedClients){
            if(client.Phone__c == '1234567890'){
                List<String> fliped = client.Fliped_To__c.split(', ');
                fliped.sort();
                System.assertEquals(relatedCampType1, fliped);
            }
            if(client.Phone__c == '4565456654'){
                List<String> fliped = client.Fliped_To__c.split(', ');
                fliped.sort();
                System.assertEquals(relatedCampType2, fliped);
            }
            if(client.Phone__c == '7898798987'){
                List<String> fliped = client.Fliped_To__c.split(', ');
                fliped.sort();
                System.assertEquals(relatedCampType3, fliped);
            }
        }
    }
}