global class CopyOrderAmountToText implements Database.Batchable<sObject> {
    
    global Database.QueryLocator start(Database.BatchableContext bc) {
        return Database.getQueryLocator([SELECT Id, Order_Amount__c, Order_Amount_Zoho__c FROM Order]);
    }
    global void execute(Database.BatchableContext bc, List<Order> scope) {
        List<Order> orderToUpdate = new List<Order>();
        for (Order o : scope) {
            
            o.Order_Amount_Text__c = String.valueOf(o.Order_Amount__c);
            o.Order_Amount_Zoho_Text__c = String.valueOf(o.Order_Amount_Zoho__c);
            o.success__c = true;
            orderToUpdate.add(o);
        }
        update orderToUpdate;
    }
    
    global void finish(Database.BatchableContext bc) {
        
        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
        String[] toAddresses = new String[]{'andy.m@thelegalleads.com'};
        mail.setToAddresses(toAddresses);
        mail.setSubject('Batch Job Results: Copy Order Amount to Text');
        
        List<Order> allOrders = [SELECT Id, success__c FROM Order WHERE success__c = false];
        if (allOrders.isEmpty()) {
            System.debug('All records updated successfully');
            mail.setPlainTextBody('All records updated successfully');
        } else {
            System.debug('Some records were not updated successfully');
            mail.setPlainTextBody('Some records were not updated successfully');
        }
        Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });
    }
}