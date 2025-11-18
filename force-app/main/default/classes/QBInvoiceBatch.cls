public class QBInvoiceBatch implements Database.Batchable<sObject>,Database.AllowsCallouts // ,Schedulable
{
    public Database.QueryLocator start(Database.BatchableContext BC){
        System.debug('Starting Start Function');
        return Database.getQueryLocator('SELECT ID,Name, refresh_token__c,client_id__c,client_secret__c,auth_url__c,Last_Updated__c FROM QBData__c');
    }
    
    public void execute(Database.BatchableContext BC, List<QBData__c> QBData)
    {
        System.debug('Starting Execute Function');
        QBInvoiceBatchHandler.getRefreshToken(QBData);
    }
    
    public void finish(Database.BatchableContext BC)
    {
        
    }
}