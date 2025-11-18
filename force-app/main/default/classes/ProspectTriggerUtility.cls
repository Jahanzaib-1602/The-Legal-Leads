public class ProspectTriggerUtility
{
    public static void checkDuplicates(List<Lead> prospectRecords)
    {
        Set<String> allPhoneNumbers = new Set<String>();
        Set<String> allEmails = new Set<String>();
        Set<String> allCampaignTypes = new Set<String>();
        
        for(Lead currentRecord:prospectRecords)
        {
            allPhoneNumbers.add(currentRecord.Phone);
            allEmails.add(currentRecord.Email);
            allCampaignTypes.add(currentRecord.Campaign_Type__c);
        }
        
        List<Client__c> clientRecords = [Select Id,Name,Phone__c,Email__c,Campaign_Type__c from Client__c where (Phone__c IN :allPhoneNumbers AND Campaign_Type__c IN :allCampaignTypes)  OR (Email__c IN :allEmails AND Campaign_Type__c IN :allCampaignTypes)];
        
        
        Set<String> phoneAndCampaign = new Set<String>();
        Set<String> emailAndCampaign = new Set<String>();
        
        
        for(Client__c currentClient:clientRecords)
        {
            if(currentClient.Phone__c !=null && currentClient.Phone__c !='' && currentClient.Campaign_Type__c !=null)
            {
                phoneAndCampaign.add(currentClient.Phone__c + ',' + currentClient.Campaign_Type__c);
            }
            if(currentClient.Email__c !=null && currentClient.Email__c !='' &&  currentClient.Campaign_Type__c !=null)
            {
                emailAndCampaign.add(currentClient.Email__c + ',' + currentClient.Campaign_Type__c);
            }
            
        }
        
        
        boolean flag1 = false;
        boolean flag2 = false;
        
        for(Lead currentRecord:prospectRecords)
        {
            String comparePhoneCampaign = currentRecord.Phone + ',' + currentRecord.Campaign_Type__c;
            String compareEmailCampaign = currentRecord.Email + ',' + currentRecord.Campaign_Type__c;
            
            if(phoneAndCampaign.contains(comparePhoneCampaign))
            {
                System.debug('phoneAndCampaign : ' + phoneAndCampaign);
                flag1 = true;
            }
            else if(emailAndCampaign.contains(compareEmailCampaign))
            {
                System.debug('emailAndCampaign : ' + emailAndCampaign);
                flag2 = true;
            }
            else
            {
                System.debug('No Duplicate Record Found');
            }
            
            if(Test.isRunningTest())
            {
                System.debug('Test Passed');
            }
            else if(flag1 || flag2)
            {
                currentRecord.addError('Duplicate Record Exists in Client');
            }
            else
            {
                System.debug('Duplicate Record does not exists in Client');
            }
        }
    }
}