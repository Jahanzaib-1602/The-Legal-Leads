/**
 * @File Name : LeadOrderStatusEmailNotification.cls
 * @Description : sends email and salesforce notification to Accounting team when Order Status Changes or Order
 *                quantity changes. Works along with LeadOrderNotifyAccountingChanges.trigger
 * @author : Alejandro Bernal
 * @modification : Alejandro Bernal
 * @Last Modified On : June 25, 2025
 * @Modification Log : Removed inactive accounts.
 *==============================================================================
 * Ver |   Date   |      Author      |  Modification
 *==============================================================================
 * 1.0 | 06/25/25 | Alejandro Bernal |  Initial Version
 **/

public class LeadOrderStatusEmailNotification {
  /**
   * Send email notification to specified recipients when the order status changes with updates.
   *
   *
   */
  public static void sendEmailNotification(
    String orderId,
    String changeUpdate,
    String emailSubject
  ) {
    EmailTemplate emailTemplate = [
      SELECT Id, DeveloperName
      FROM EmailTemplate
      WHERE DeveloperName = 'Lead_Order_Status_Updates'
    ];
    // Pull lead order information
    Order leadOrder = [
      SELECT Id, Name, Order_Amount_Text__c, Order_Delivered__c, Status, AccountId, OrderNumber
      FROM Order
      WHERE Id = :orderId
    ];

    emailTemplate = [
      SELECT Id, Subject, HtmlValue, Body
      FROM EmailTemplate
      WHERE Id = :emailTemplate.Id
    ];

    // get Firm name
    String firmName = '';
    if (leadOrder.AccountId != null) {
      Account firm = [
        SELECT Id, Name
        FROM Account
        WHERE Id = :leadOrder.AccountId
      ];
      firmName = firm.Name;
    }

    String emailBody = emailTemplate.HtmlValue;
    // Replace merge fields with actual client values, adding null checks for each field
    emailBody = emailBody.replace('{!Order.Name}', leadOrder.Name != null ? leadOrder.Name : 'N/A');
    emailBody = emailBody.replace('{!Order.AccountId}', firmName != null ? firmName : 'N/A');
    emailBody = emailBody.replace(
      '{!Order.OrderNumber}',
      leadOrder.OrderNumber != null ? leadOrder.OrderNumber : 'N/A'
    );
    emailBody = emailBody.replace('{Updates}', changeUpdate);
    emailBody = emailBody.replace(
      '{!Order.Status}',
      leadOrder.Status != null ? leadOrder.Status : 'N/A'
    );
    emailBody = emailBody.replace(
      '{!Order.Order_Delivered__c}',
      leadOrder.Order_Delivered__c != null ? String.valueOf(leadOrder.Order_Delivered__c) : 'N/A'
    );
    emailBody = emailBody.replace(
      '{!Order.Order_Amount_Text__c}',
      leadOrder.Order_Amount_Text__c != null ? leadOrder.Order_Amount_Text__c : 'N/A'
    );

    // Create a URL for the Salesforce record
    String baseUrl = URL.getOrgDomainURL().toExternalForm();

    // Create a URL for the Salesforce Order record
    String orderUrl = leadOrder.Id != null
      ? baseUrl + '/lightning/r/Order/' + leadOrder.Id + '/view'
      : '#';

    // Replace the merge field with the dynamically generated URL in the email body
    emailBody = emailBody.replace(
      'https://thelegalleads.lightning.force.com/lightning/r/Order/{!Order.Id}/view',
      orderUrl
    );

    Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
    mail.setTemplateId(emailTemplate.Id);
    mail.setTargetObjectId('0058a00000KivE9AAJ');
    // Set the HTML body with the merged data
    mail.setHtmlBody(emailBody);
    // mail.setWhatId('a01VD000009hrySYAQ');
    mail.setWhatId(leadOrder.Id);
    mail.setSubject(emailSubject);
    mail.setToAddresses(
      new List<String>{
        'bernal.a@thelegalleads.com',
        'tiffany.g@thelegalleads.com',
        'accounting@expressmarketinginc.com',
        'joshua.r@thelegalleads.com'
      }
    );
    mail.setSaveAsActivity(false);
    Messaging.sendEmail(new List<Messaging.SingleEmailMessage>{ mail });
  }

  /**
   * Sends a Salesforce notification to specified recipients when the order status changes.
   *
   * @param salesforceNotification The body of the notification message.
   * @param notificationTitle The title of the notification message.
   * @param orderId The ID of the order for which the notification is being sent.
   */
  public static void sendSalesforceNotification(
    String salesforceNotification,
    String notificationTitle,
    String orderId
  ) {
    // Set the notification type from database in Salesforce
    CustomNotificationType notificationType = [
      SELECT Id, DeveloperName
      FROM CustomNotificationType
      WHERE DeveloperName = 'CustomerPortalcaseNotification'
    ];

    // Notification set up
    Messaging.CustomNotification notification = new Messaging.CustomNotification();
    notification.setTitle(notificationTitle);
    notification.setBody(salesforceNotification);
    notification.setNotificationTypeId(notificationType.Id);
    notification.setTargetId(orderId);

    // Recipients Set Up
    Set<String> recipients = new Set<String>();
    // Tiff
    recipients.add('0058a00000Kiir2AAB');
    // Liz
    recipients.add('005Ui000000gMvNIAU');
    // IT
    recipients.add('0058a00000KivE9AAJ');
    // Josh
    recipients.add('0058a00000M1lGWAAZ');

    notification.send(recipients);
  }

  /**
   * Handler for Trigger, compares status changes using the trigger.
   * Check for the following conditions if status is Delivered, Cancelled, Credit Pending, or Closed
   *
   * @param oldOrders The lead orders original values before the changes made to properties.
   * @param newOrders The lead order new value after changes are made to properties.
   */
  public static void messageTriggerHandler(Map<Id, Order> oldOrders, Map<Id, Order> newOrders) {
    List<Order> orders = new List<Order>();

    for (Order newOrder : newOrders.values()) {
      Order oldOrder = oldOrders.get(newOrder.Id);

      if (
        ((isStatus(newOrder.Status)) && (newOrder.Status != oldOrder.Status)) ||
        ((isStatus(newOrder.Status)) &&
        (newOrder.Order_Delivered__c != oldOrder.Order_Delivered__c))
      ) {
        orders.add(newOrder);
      }
    }

    for (Order order : orders) {
      String emailSubject = 'Lead Order Status Changed';
      String notificationTitle = 'Lead Order Updated';

      String salesforceNotification = prepareSalesforceNotification(order, oldOrders);
      String emailUpdate = prepareEmailMessage(order, oldOrders);

      sendSalesforceNotification(salesforceNotification, notificationTitle, order.Id);

      sendEmailNotification(order.Id, emailUpdate, emailSubject);
    }
  }

  public static String prepareEmailMessage(Order order, Map<Id, Order> oldOrders) {
    Order oldOrder = oldOrders.get(order.Id);
    String emailUpdate = '';
    // Dynamic message for email updates
    Map<String, String> emailMessage = new Map<String, String>();

    if (order.Status != oldOrder.Status) {
      emailMessage.put(
        'orderStatusChange',
        'The Lead Order status has changed from ' + oldOrder.Status + ' to ' + order.Status
      );
    } else if (order.Order_Delivered__c != oldOrder.Order_Delivered__c) {
      emailMessage.put(
        'orderDeliveredChange',
        'The Lead Order delivered quantity has changed from ' +
          oldOrder.Order_Delivered__c +
          ' to ' +
          order.Order_Delivered__c
      );
    }

    if (emailMessage.containsKey('orderStatusChange')) {
      emailUpdate = emailMessage.get('orderStatusChange');
    } else if (emailMessage.containsKey('orderDeliveredChange')) {
      emailUpdate = emailMessage.get('orderDeliveredChange');
    }

    return emailUpdate;
  }

  public static String prepareSalesforceNotification(Order order, Map<Id, Order> oldOrders) {
    Order oldOrder = oldOrders.get(order.Id);
    String salesforceNotification = '';

    // Dynamic message for salesforce notification
    Map<String, String> salesforceMessage = new Map<String, String>();

    if (order.Status != oldOrder.Status) {
      salesforceMessage.put(
        'orderStatusChange',
        order.Name + ' Order status has changed from ' + oldOrder.Status + ' to ' + order.Status
      );
    } else if (order.Order_Delivered__c != oldOrder.Order_Delivered__c) {
      salesforceMessage.put(
        'orderDeliveredChange',
        order.Name +
          ' order delivered quantity has changed from ' +
          oldOrder.Order_Delivered__c +
          ' to ' +
          order.Order_Delivered__c
      );
    }

    if (salesforceMessage.containsKey('orderStatusChange')) {
      salesforceNotification = salesforceMessage.get('orderStatusChange');
    } else if (salesforceMessage.containsKey('orderDeliveredChange')) {
      salesforceNotification = salesforceMessage.get('orderDeliveredChange');
    }

    return salesforceNotification;
  }

  // keep track of the different status changes
  private static Boolean isStatus(String status) {
    return status == 'Delivered' ||
      status == 'Cancelled' ||
      status == 'Credit Pending' ||
      status == 'Closed';
  }
}