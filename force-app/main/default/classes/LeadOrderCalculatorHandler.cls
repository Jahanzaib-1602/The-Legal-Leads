public with sharing class LeadOrderCalculatorHandler {

  /**
   * @description: Handles calculations for Order records after an update.
   * It iterates through updated orders and calls LeadOrderCalculator.calculateValues
   * if any of the predefined critical fields have changed.
   * @param oldOrders Map of old Order records (Id to Order).
   * @param newOrders Map of new Order records (Id to Order).
   */
  public static void handleOrderCalculations(Map<Id, Order> oldOrders, Map<Id, Order> newOrders) {
    System.debug('DEBUG: LeadOrderCalculatorHandler: handleOrderCalculations START');
    for (Order newOrder : newOrders.values()) {
      Order oldOrder = oldOrders.get(newOrder.Id);
      System.debug('DEBUG: LeadOrderCalculatorHandler: Processing Order Id: ' + newOrder.Id);
      System.debug('DEBUG: LeadOrderCalculatorHandler: oldOrder: ' + oldOrder);
      System.debug('DEBUG: LeadOrderCalculatorHandler: newOrder: ' + newOrder);


      // --- Debugging individual change checks ---
      Boolean deliveredChanged = hasDeliveredQuantityChanged(newOrder, oldOrder);
      Boolean statusChanged = hasStatusChanged(newOrder, oldOrder);
      Boolean overageAmountChanged = hasOverageInvoiceAmountChanged(newOrder, oldOrder);
      Boolean secondOverageAmountChanged = hasSecondOverageInvoiceAmountChanged(newOrder, oldOrder);
      Boolean otherOverageAmountChanged = hasOtherOverageInvoiceAmountChanged(newOrder, oldOrder);
      Boolean creditChanged = hasCreditAppliedElsewhereChanged(newOrder, oldOrder);
      Boolean remainingChanged = hasRemainingAmountChanged(newOrder, oldOrder);
      Boolean overageStatusChanged = hasOverageInvoiceStatusChanged(newOrder, oldOrder);
      Boolean secondOverageStatusChanged = hasSecondOverageInvoiceStatusChanged(newOrder, oldOrder);
      Boolean otherOverageStatusChanged = hasOtherOverageInvoiceStatusChanged(newOrder, oldOrder);
      Boolean totalInvoiceAmountChanged = hasTotalInvoiceAmountChanged(newOrder, oldOrder);
      Boolean orderAmountTextChanged = hasOrderAmountTextChanged(newOrder, oldOrder);
      Boolean pricePerLeadChanged = hasPricePerLeadChanged(newOrder, oldOrder); // Ensure this method exists below
      Boolean totalRefundAmountsChanged = hasTotalRefundAmountsChanged(newOrder, oldOrder); // NEW DEBUG FLAG
      Boolean creditAmountAppliedChanged = hasCreditAmountAppliedChanged(newOrder, oldOrder);

      System.debug('DEBUG: Change Flags: deliveredChanged=' + deliveredChanged +
                   ', statusChanged=' + statusChanged +
                   ', overageAmountChanged=' + overageAmountChanged +
                   ', secondOverageAmountChanged=' + secondOverageAmountChanged +
                   ', otherOverageAmountChanged=' + otherOverageAmountChanged +
                   ', creditChanged=' + creditChanged +
                   ', remainingChanged=' + remainingChanged +
                   ', overageStatusChanged=' + overageStatusChanged +
                   ', secondOverageStatusChanged=' + secondOverageStatusChanged +
                   ', otherOverageStatusChanged=' + otherOverageStatusChanged +
                   ', totalInvoiceAmountChanged=' + totalInvoiceAmountChanged +
                   ', orderAmountTextChanged=' + orderAmountTextChanged +
                   ', pricePerLeadChanged=' + pricePerLeadChanged +
                   ', totalRefundAmountsChanged=' + totalRefundAmountsChanged +                
                   ', creditAmountAppliedChanged=' + creditAmountAppliedChanged);


      // Check if any critical fields have changed that necessitate recalculations.
      // Now explicitly including Order_Amount_Text__c, Price_Per_lead__c, and Total_Refund_Amounts__c changes.
      if (deliveredChanged ||
          statusChanged ||
          overageAmountChanged ||
          secondOverageAmountChanged ||
          otherOverageAmountChanged ||
          creditChanged ||
          remainingChanged ||
          overageStatusChanged ||
          secondOverageStatusChanged ||
          otherOverageStatusChanged ||
          totalInvoiceAmountChanged ||
          orderAmountTextChanged ||
          pricePerLeadChanged || // Trigger calculation on Price_Per_lead__c change
          totalRefundAmountsChanged || // Trigger calculation on Total_Refund_Amounts__c change
          creditAmountAppliedChanged
          ) {
        System.debug('DEBUG: LeadOrderCalculatorHandler: Changes detected. Calling calculateValues for Order Id: ' + newOrder.Id);
        LeadOrderCalculator.calculateValues(newOrder.Id);
      } else {
        System.debug('DEBUG: LeadOrderCalculatorHandler: No relevant changes detected for Order Id: ' + newOrder.Id);
      }
    }
    System.debug('DEBUG: LeadOrderCalculatorHandler: handleOrderCalculations END');
  }

  /**
   * @description: Checks if the Order_Delivered__c quantity has changed.
   * @param newOrder The new version of the Order record.
   * @param oldOrder The old version of the Order record.
   * @return True if Order_Delivered__c has changed, false otherwise.
   */
  private static Boolean hasDeliveredQuantityChanged(Order newOrder, Order oldOrder) {
    Boolean changed = newOrder.Order_Delivered__c != oldOrder.Order_Delivered__c;
    System.debug('DEBUG: hasDeliveredQuantityChanged: ' + changed + ' (new: ' + newOrder.Order_Delivered__c + ', old: ' + oldOrder.Order_Delivered__c + ')');
    return changed;
  }

  /**
   * @description: Checks if the Status has changed and the new status is not 'Live'.
   * @param newOrder The new version of the Order record.
   * @param oldOrder The old version of the Order record.
   * @return True if Status has changed and is not 'Live', false otherwise.
   */
  private static Boolean hasStatusChanged(Order newOrder, Order oldOrder) {
    Boolean changed = newOrder.Status != oldOrder.Status && newOrder.Status != 'Live';
    System.debug('DEBUG: hasStatusChanged: ' + changed + ' (new: ' + newOrder.Status + ', old: ' + oldOrder.Status + ')');
    return changed;
  }

  /**
   * @description: Checks if the Overage_Invoice_Amount__c has changed.
   * @param newOrder The new version of the Order record.
   * @param oldOrder The old version of the Order record.
   * @return True if Overage_Invoice_Amount__c has changed, false otherwise.
   */
  private static Boolean hasOverageInvoiceAmountChanged(Order newOrder, Order oldOrder) {
    Boolean changed = newOrder.Overage_Invoice_Amount__c != oldOrder.Overage_Invoice_Amount__c;
    System.debug('DEBUG: hasOverageInvoiceAmountChanged: ' + changed + ' (new: ' + newOrder.Overage_Invoice_Amount__c + ', old: ' + oldOrder.Overage_Invoice_Amount__c + ')');
    return changed;
  }

  /**
   * @description: Checks if the Second_Overage_Invoice_Amount__c has changed.
   * @param newOrder The new version of the Order record.
   * @param oldOrder The old version of the Order record.
   * @return True if Second_Overage_Invoice_Amount__c has changed, false otherwise.
   */
  private static Boolean hasSecondOverageInvoiceAmountChanged(Order newOrder, Order oldOrder) {
    Boolean changed = newOrder.Second_Overage_Invoice_Amount__c != oldOrder.Second_Overage_Invoice_Amount__c;
    System.debug('DEBUG: hasSecondOverageInvoiceAmountChanged: ' + changed + ' (new: ' + newOrder.Second_Overage_Invoice_Amount__c + ', old: ' + oldOrder.Second_Overage_Invoice_Amount__c + ')');
    return changed;
  }

  /**
   * @description: Checks if the Other_Overage_Invoice_Amount__c has changed.
   * @param newOrder The new version of the Order record.
   * @param oldOrder The old version of the Order record.
   * @return True if Other_Overage_Invoice_Amount__c has changed, false otherwise.
   */
  private static Boolean hasOtherOverageInvoiceAmountChanged(Order newOrder, Order oldOrder) {
    Boolean changed = newOrder.Other_Overage_Invoice_Amount__c != oldOrder.Other_Overage_Invoice_Amount__c; // Corrected to oldOrder
    System.debug('DEBUG: hasOtherOverageInvoiceAmountChanged: ' + changed + ' (new: ' + newOrder.Other_Overage_Invoice_Amount__c + ', old: ' + oldOrder.Other_Overage_Invoice_Amount__c + ')'); // Corrected to oldOrder
    return changed;
  }

  /**
   * @description: Checks if the Credit_Applied_Elsewhere__c has changed.
   * @param newOrder The new version of the Order record.
   * @param oldOrder The old version of the Order record.
   * @return True if Credit_Applied_Elsewhere__c has changed, false otherwise.
   */
  private static Boolean hasCreditAppliedElsewhereChanged(Order newOrder, Order oldOrder) {
    Boolean changed = newOrder.Credit_Applied_Elsewhere__c != oldOrder.Credit_Applied_Elsewhere__c;
    System.debug('DEBUG: hasCreditAppliedElsewhereChanged: ' + changed + ' (new: ' + newOrder.Credit_Applied_Elsewhere__c + ', old: ' + oldOrder.Credit_Applied_Elsewhere__c + ')');
    return changed;
  }

  /**
   * @description: Checks if the Remainding_Amount__c has changed.
   * @param newOrder The new version of the Order record.
   * @param oldOrder The old version of the Order record.
   * @return True if Remainding_Amount__c has changed, false otherwise.
   */
  private static Boolean hasRemainingAmountChanged(Order newOrder, Order oldOrder) {
    Boolean changed = newOrder.Remainding_Amount__c != oldOrder.Remainding_Amount__c;
    System.debug('DEBUG: hasRemainingAmountChanged: ' + changed + ' (new: ' + newOrder.Remainding_Amount__c + ', old: ' + oldOrder.Remainding_Amount__c + ')');
    return changed;
  }

  /**
   * @description: Checks if the Overage_Invoice_Status__c has changed.
   * @param newOrder The new version of the Order record.
   * @param oldOrder The old version of the Order record.
   * @return True if Overage_Invoice_Status__c has changed, false otherwise.
   */
  private static Boolean hasOverageInvoiceStatusChanged(Order newOrder, Order oldOrder) {
      Boolean changed = newOrder.Overage_Invoice_Status__c != oldOrder.Overage_Invoice_Status__c;
      System.debug('DEBUG: hasOverageInvoiceStatusChanged: ' + changed + ' (new: ' + newOrder.Overage_Invoice_Status__c + ', old: ' + oldOrder.Overage_Invoice_Status__c + ')');
      return changed;
  }

  /**
   * @description: Checks if the Second_Overage_Invoice_Status__c has changed.
   * @param newOrder The new version of the Order record.
   * @param oldOrder The old version of the Order record.
   * @return True if Second_Overage_Invoice_Status__c has changed, false otherwise.
   */
  private static Boolean hasSecondOverageInvoiceStatusChanged(Order newOrder, Order oldOrder) {
      Boolean changed = newOrder.Second_Overage_Invoice_Status__c != oldOrder.Second_Overage_Invoice_Status__c;
      System.debug('DEBUG: hasSecondOverageInvoiceStatusChanged: ' + changed + ' (new: ' + newOrder.Second_Overage_Invoice_Status__c + ', old: ' + oldOrder.Second_Overage_Invoice_Status__c + ')');
      return changed;
  }

  /**
   * @description: Checks if the Other_Overage_Invoice_Status__c has changed.
   * @param newOrder The new version of the Order record.
   * @param oldOrder The old version of the Order record.
   * @return True if Other_Overage_Invoice_Status__c has changed, false otherwise.
   */
  private static Boolean hasOtherOverageInvoiceStatusChanged(Order newOrder, Order oldOrder) {
      Boolean changed = newOrder.Other_Overage_Invoice_Status__c != oldOrder.Other_Overage_Invoice_Status__c; // Corrected to oldOrder
      System.debug('DEBUG: hasOtherOverageInvoiceStatusChanged: ' + changed + ' (new: ' + newOrder.Other_Overage_Invoice_Status__c + ', old: ' + oldOrder.Other_Overage_Invoice_Status__c + ')'); // Corrected to oldOrder
      return changed;
  }

  /**
   * @description: Checks if the Total_Invoice_Amount__c has changed.
   * @param newOrder The new version of the Order record.
   * @param oldOrder The old version of the Order record.
   * @return True if Total_Invoice_Amount__c has changed, false otherwise.
   */
  private static Boolean hasTotalInvoiceAmountChanged(Order newOrder, Order oldOrder) {
      Boolean changed = newOrder.Total_Invoice_Amount__c != oldOrder.Total_Invoice_Amount__c;
      System.debug('DEBUG: hasTotalInvoiceAmountChanged: ' + changed + ' (new: ' + newOrder.Total_Invoice_Amount__c + ', old: ' + oldOrder.Total_Invoice_Amount__c + ')');
      return changed;
  }

  /**
   * @description: Checks if the Order_Amount_Text__c has changed.
   * @param newOrder The new version of the Order record.
   * @param oldOrder The old version of the Order record.
   * @return True if Order_Amount_Text__c has changed, false otherwise.
   */
  private static Boolean hasOrderAmountTextChanged(Order newOrder, Order oldOrder) {
      Boolean changed = newOrder.Order_Amount_Text__c != oldOrder.Order_Amount_Text__c;
      System.debug('DEBUG: hasOrderAmountTextChanged: ' + changed + ' (new: ' + newOrder.Order_Amount_Text__c + ', old: ' + oldOrder.Order_Amount_Text__c + ')');
      return changed;
  }

  // Check for changes in Price_Per_lead__c
  /**
   * @description: Checks if the Price_Per_lead__c has changed.
   * @param newOrder The new version of the Order record.
   * @param oldOrder The old version of the Order record.
   * @return True if Price_Per_lead__c has changed, false otherwise.
   */
  private static Boolean hasPricePerLeadChanged(Order newOrder, Order oldOrder) {
      Boolean changed = newOrder.Price_Per_lead__c != oldOrder.Price_Per_lead__c;
      System.debug('DEBUG: hasPricePerLeadChanged: ' + changed + ' (new: ' + newOrder.Price_Per_lead__c + ', old: ' + oldOrder.Price_Per_lead__c + ')');
      return changed;
  }

  // Check for changes in Total_Refund_Amounts__c
  /**
   * @description: Checks if the Total_Refund_Amounts__c has changed.
   * @param newOrder The new version of the Order record.
   * @param oldOrder The old version of the Order record.
   * @return True if Total_Refund_Amounts__c has changed, false otherwise.
   */
  private static Boolean hasTotalRefundAmountsChanged(Order newOrder, Order oldOrder) {
      Boolean changed = newOrder.Total_Refund_Amounts__c != oldOrder.Total_Refund_Amounts__c;
      System.debug('DEBUG: hasTotalRefundAmountsChanged: ' + changed + ' (new: ' + newOrder.Total_Refund_Amounts__c + ', old: ' + oldOrder.Total_Refund_Amounts__c + ')');
      return changed;
  }
    
    /**
     * @description: Checks if the Credit_Amount_Applied__c has changed.
     * @param newOrder The new version of the Order record.
     * @param oldOrder The old version of the Order record.
     * @return True if Credit_Amount_Applied__c has changed, false otherwise.
     */

    private static Boolean hasCreditAmountAppliedChanged(Order newOrder, Order oldOrder) {
        Boolean changed = newOrder.Credit_Amount_Applied__c != oldOrder.Credit_Amount_Applied__c;
        System.debug('DEBUG: hasCreditAmountAppliedChanged: ' + changed + ' (new: ' + newOrder.Credit_Amount_Applied__c + ', old: ' + oldOrder.Credit_Amount_Applied__c + ')');
      return changed;
        
    }
}