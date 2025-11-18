/**
* @File Name : Vendor_OrderDeliveredNotificationHandler.cls
* @Description : Vendor lead order delivereed notification handler
* @Author : Shrey Patel
* @Last Modified By : Shrey Patel
* @Last Modified On : September 5, 2024
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | September 5, 2024 |   | Initial Version
**/

public class Vendor_OrderDeliveredNotificationHandler {
	public static void OrderDelivered(List<Order> triggersNews){
        List<Order> half = new List<Order>();
        List<Order> full = new List<Order>();
        Integer size = triggersNews.size();
        
        for(Integer i =0; i < size; i++){
            if(triggersNews[i].Order_Delivered__c!=null && triggersNews[i].Order_Amount_Text__c!=null)
            {
                
                Double deliveredNew = triggersNews[i].Order_Delivered__c/Double.ValueOf(triggersNews[i].Order_Amount_Text__c);
                
                //System.debug(deliveredNew);
                if(triggersNews[i].Order_Delivered__c == Double.ValueOf(triggersNews[i].Order_Amount_Text__c)){
                    full.add(triggersNews[i]);
                }else if(deliveredNew >= 0.5){
                    half.add(triggersNews[i]);
                }
            }
        }
        if(half.size()!=0){
            SendNotificationToOwner(half, '50%');
        }
        if(full.size()!=0){
            SendNotificationToOwner(full, '100%');
        }
    }

    public static void OrderDelivered(List<Order> triggersNews, List<Order> triggersOlds){  
        List<Order> half = new List<Order>();
        List<Order> full = new List<Order>();
        Integer size = triggersNews.size();
        
        //System.debug('OrderDeliveredNotificationHandler');
        
        for(Integer i =0; i < size; i++){
            
            if(triggersNews[i].Order_Delivered__c != triggersOlds[i].Order_Delivered__c 
               && triggersNews[i].Order_Delivered__c!=null
              && triggersNews[i].Order_Amount_Text__c!=null
              && triggersOlds[i].Order_Delivered__c!=null
              && triggersOlds[i].Order_Amount_Text__c!=null
              //&& triggersNews[i].Contract_Type__c == 'Partial Payment' && triggersNews[i].Second_Invoice_Date__c!=null
			  )
            {
                
                Double deliveredNew = triggersNews[i].Order_Delivered__c/Double.ValueOf(triggersNews[i].Order_Amount_Text__c);
                Double deliveredOld = triggersOlds[i].Order_Delivered__c/Double.ValueOf(triggersOlds[i].Order_Amount_Text__c);
                
                //System.debug(deliveredNew +' vs '+ deliveredOld);
                if(triggersNews[i].Order_Delivered__c == Double.ValueOf(triggersNews[i].Order_Amount_Text__c)){
                    full.add(triggersNews[i]);
                }else if(deliveredNew!=deliveredOld && deliveredNew >= 0.5 && deliveredOld < 0.5){
                    half.add(triggersNews[i]);
                }
            }
        }
        if(half.size()!=0){
            SendNotificationToOwner(half, '50%');
        }
        if(full.size()!=0){
            SendNotificationToOwner(full, '100%');
        }
    }
    
    public static void SendNotificationToOwner(List<Order> triggers, String textHelp){
        
        CustomNotificationType notificationType = [SELECT Id, DeveloperName 
             FROM CustomNotificationType 
             WHERE DeveloperName='CustomerPortalcaseNotification'];
        
        for(Order orderRecord: triggers){
            String text = 'Vendor Order #' + orderRecord.OrderNumber + ' delivered reached  '+ textHelp;
            if(textHelp.contains('50')){
                text+='. Please provide 2nd half of payment to Accounting';
            }
        
            Messaging.CustomNotification notification = new Messaging.CustomNotification();
    
            // Set the contents for the notification
            notification.setTitle('Vendor Order delivered');
            notification.setBody(text);
    
            // Set the notification type and target
            notification.setNotificationTypeId(notificationType.Id);
            notification.setTargetId(orderRecord.Id);
            
            Set<String> recipients = new Set<String>();
            recipients.add(orderRecord.OwnerId);

            //notification.send(recipients);
        }        
    }

    // order details updated like price per lead update every client with the new price
    public static void UpdateClientPricePerLead(List<Order> triggersNews, List<Order> triggersOlds){
        List<Client__c> clientsToUpdate = new List<Client__c>();
        Integer size = triggersNews.size();
        
        for(Integer i =0; i < size; i++){
            if(triggersNews[i].Price_Per_Lead__c != triggersOlds[i].Price_Per_Lead__c){
                List<Client__c> clients = [SELECT Id, Price_Per_Lead__c
                                           FROM Client__c
                                           WHERE Vendor_Lead_Order__c =: triggersNews[i].Id];
                for(Client__c client: clients){
                    client.Price_Per_Lead__c = triggersNews[i].Price_Per_Lead__c;
                    clientsToUpdate.add(client);
                }
            }
        }
        update clientsToUpdate;
    }

}