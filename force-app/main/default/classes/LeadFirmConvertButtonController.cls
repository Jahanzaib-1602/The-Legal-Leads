public class LeadFirmConvertButtonController {
    public class AccountDetails
    {
        @AuraEnabled
        public String accountUrl{get;set;}
        @AuraEnabled
        public String accountName{get;set;}
        @AuraEnabled
        public String leadName{get;set;}
    }
    
    @AuraEnabled
    public static AccountDetails createAccount(Id firmId)
    {
        try
        {
            Firms_Leads__c firm = [Select Name From Firms_Leads__c where id=:firmId];
            String firmName = firm.Name;
           /* if(firm.isConverted__c==True)
            {
                return null;
            }
            else */
            {
                Account newAccount = new Account();
                
                AccountDetails accountNameAndUrl = new AccountDetails();
                
                List<Firm_Lead_to_Account_Mapping__mdt> metadata = [Select Firm_Lead_Fields__c,Account_Fields__c  from Firm_Lead_to_Account_Mapping__mdt];
                
                Map<String, String> firmToAccountMap = new Map<String, String>(); 
                
                for(Firm_Lead_to_Account_Mapping__mdt ld:metaData)
                {
                    firmToAccountMap.put(ld.Firm_Lead_Fields__c,ld.Account_Fields__c);
                }
                
                String queryString = 'Select ID';
                String idOfFirm = firmId;
                String objName = ' From Firms_Leads__c where Id=:idOfFirm';
                
                for(String key:firmToAccountMap.KeySet())
                {
                    queryString += ',' + key;
                }
                queryString += objName;
                
                Firms_Leads__c firmRecord = Database.query(queryString);
                
                for(String key:firmToAccountMap.KeySet())
                {
                    newAccount.put(firmToAccountMap.get(key),firmRecord.get(key));
                }
                System.debug(newAccount); 
               //firmRecord.IsConverted__c = True;
                insert newAccount;
               // update firmRecord;
                // delete firm will delete from B2B after converting to firm 
               delete firm;
                
                String fullRecordURL = URL.getSalesforceBaseUrl().toExternalForm();
                fullRecordURL = fullRecordURL + '/' + newAccount.Id;
                
                accountNameAndUrl.accountName = newAccount.Name;
                accountNameAndUrl.accountUrl = fullRecordURL;
                accountNameAndUrl.leadName = firmName;
                return accountNameAndUrl;
               
            }
            
        }
        catch(Exception e)
        {
            List<String> errorEmails=new List<String>();
            errorEmails.add('exception@logicmount.com');
            errorEmails.add('hasan.ahmed@logicmount.com');
            Email_Logger.LogError('Error in LeadFirmConvertButtonController - createAccount','Message: '+e.getMessage()+'<br/>StackTrace: '+e.getStackTraceString(),errorEmails);
            return null;
        }
        
    }
     
}