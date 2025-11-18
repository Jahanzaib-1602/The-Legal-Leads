/**
 * @File Name: LeadOrderCalculator.cls
 * @Description:
 * @author: Alejandro Bernal
 * @modified By: Mahijeet Reddy Gaddam
 * @modification: Ensured Overage Quantity and Overage Invoice Amount are entirely manual.
 * @Last Modified On: June 12, 2025
 * @Modification Log:
 *==============================================================================
 * Ver |   Date   |    Author                  |  Version Desc.
 *==============================================================================
 * 1.0 | 02/12/25 | Alejandro Bernal           |  Initial Version
 * 2.0 | 06/12/25 | Mahijeet Reddy Gaddam      |  Major changes to type conversion and Calucation as per formulas
 * 2.1 | 06/12/25 | Mahijeet Reddy Gaddam      |  Ensured Overage Quantity & Overage Invoice Amount are not auto-calculated.
 * 2.2 | 06/12/25 | Mahijeet Reddy Gaddam      |  Included more calculations under overage, added Remaining Amount Owed or Credit
 **/

public with sharing class LeadOrderCalculator {
    // For handling recursion protection
    private static Set<Id> processedOrderIds = new Set<Id>();
  /**
   * @description: Main method to calculate various values for a Lead Order.
   * This method orchestrates calls to other helper methods to compute
   * total price, overage paid, grand total paid, remaining amount, and undelivered leads.
   * @param leadOrderId The ID of the Order record to process.
   */
  public static void calculateValues(String leadOrderId) {
      if (processedOrderIds.contains(leadOrderId)) {
            System.debug('Skipping recalculation for already-processed Order Id: ' + leadOrderId);
            return;
        }
        processedOrderIds.add(leadOrderId);
      
    // Query the Order record to retrieve necessary fields.
    // Ensure all fields used in calculations and updates are included in this query.
    Order leadOrder = [
      SELECT
        Id,
        Order_Amount_Text__c, // Text
        Second_Order_Amount__c, // Currency
        Other_Order_Amount__c, // Currency
        Order_Delivered__c, // Number
        Status, // Text/Picklist (String compatible)
        Price_Per_lead__c, // Text
        Order_Total__c, // Currency
        Undelivered_Lead_Amount_Number__c, // Number
        Overage_Quanitity__c, // Text  -- This field will be manually updated
        Total_Invoice_Amount__c, // Text
        Invoice_Amount__c, // Invoice_Amount__c field
        Overage_Invoice_Amount__c, // Text -- This field will be manually updated
        Second_Overage_Invoice_Amount__c, // Text
        Other_Overage_Invoice_Amount__c, // Currency
        Overage_Invoice_Status__c,
        Second_Overage_Invoice_Status__c,
        Other_Overage_Invoice_Status__c,
        Grand_Total_Paid__c,
        Grand_Total_Overage_Paid__c,
        Remainding_Amount__c, // Number
        Credit_Applied_Elsewhere__c, // Currency/Number (Decimal compatible)
        Total_Refund_Amounts__c, // Total_Refund_Amounts__c field
        Credit_Amount_Applied__c
      FROM Order
      WHERE Id = :leadOrderId
      //WITH SECURITY_ENFORCED
    ];

    // Calculate Total Price and Invoice Amounts for Lead Order
    calculateOrderTotalPrice(leadOrder);

    // IMPORTANT: totalOveragePaid calculation relies on the *manual* Overage_Invoice_Amount__c fields
    
    Decimal totalOveragePaid = calculateTotalOveragePaid(
      (leadOrder.Overage_Invoice_Amount__c != null ? String.valueOf(leadOrder.Overage_Invoice_Amount__c.replace(',', '').replace('$', '')) : '0'),
      (leadOrder.Second_Overage_Invoice_Amount__c != null ? String.valueOf(leadOrder.Second_Overage_Invoice_Amount__c.replace(',', '').replace('$', '')) : '0'),
      (leadOrder.Other_Overage_Invoice_Amount__c != null ? String.valueOf(leadOrder.Other_Overage_Invoice_Amount__c) : '0'),
      leadOrder.Overage_Invoice_Status__c,
      leadOrder.Second_Overage_Invoice_Status__c,
      leadOrder.Other_Overage_Invoice_Status__c
    );
    leadOrder.Grand_Total_Overage_Paid__c = totalOveragePaid;

    // Calculate Grand Total Paid
    
    Decimal grandTotalPaid = calculateGrandTotalPaid(
      (leadOrder.Total_Invoice_Amount__c != null ? String.valueOf(leadOrder.Total_Invoice_Amount__c) : '0'),
      totalOveragePaid
    );
    leadOrder.Grand_Total_Paid__c = grandTotalPaid;

    // Calculate Amount Owed or Credit Remaining
    // The result of this calculation will update leadOrder.Remainding_Amount__c
    Decimal amountOwedOrCredit = calculateAmountOwedOrCredit(
      leadOrder.Order_Total__c,
      leadOrder.Credit_Applied_Elsewhere__c,
      grandTotalPaid
    );
    leadOrder.Remainding_Amount__c = amountOwedOrCredit;

    // Always calculate undelivered lead amount
    Integer undeliveredLeads = calculateUndeliveredLeadAmount(
      leadOrder.Order_Delivered__c,
      (leadOrder.Order_Amount_Text__c != null ? leadOrder.Order_Amount_Text__c : '0'),
      (leadOrder.Second_Order_Amount__c != null ? String.valueOf(leadOrder.Second_Order_Amount__c) : '0'),
      (leadOrder.Other_Order_Amount__c != null ? String.valueOf(leadOrder.Other_Order_Amount__c) : '0'),
      leadOrder.Status,
      leadOrder.Remainding_Amount__c,
      (leadOrder.Price_Per_lead__c != null ? leadOrder.Price_Per_lead__c.replace(',', '').replace('$', '') : '0')
    );
    leadOrder.Undelivered_Lead_Amount_Number__c = undeliveredLeads;

    // Update the Lead Order record in the database.
    try {
            update leadOrder;
            System.debug('Order updated successfully: ' + leadOrder.Id);
        } catch (DmlException e) {
            System.debug('ERROR updating Order ' + leadOrder.Id + ': ' + e.getDmlMessage(0));
            System.debug('Order fields at failure: ' + leadOrder);
            // Optionally rethrow or handle gracefully here
        }

    // Debugging output for verification.
    System.debug('Total Price for Lead Order: ' + leadOrder.Order_Total__c);
    System.debug('Overage Quantity for Lead Order: ' + leadOrder.Overage_Quanitity__c);
    System.debug('Undelivered Lead Amount (Number) for Lead Order: ' + leadOrder.Undelivered_Lead_Amount_Number__c);
    System.debug('Total Overage Paid: ' + totalOveragePaid);
    System.debug('Grand Total Paid: ' + grandTotalPaid);
    System.debug('Amount Owed or Credit Remaining: ' + amountOwedOrCredit);
    System.debug('Total Refund Amounts: ' + leadOrder.Total_Refund_Amounts__c);
    System.debug('Invoice Amount: ' + leadOrder.Invoice_Amount__c);
  }



  /**
   * @description: This method calculates the lead order's Total Price and Invoice Amounts.
   * @param leadOrder The Order sObject containing relevant fields for calculation.
   */
  public static void calculateOrderTotalPrice(Order leadOrder) {
    System.debug('DEBUG: calculateOrderTotalPrice: START');
    System.debug('DEBUG: calculateOrderTotalPrice: Order_Delivered__c = ' + leadOrder.Order_Delivered__c);
    System.debug('DEBUG: calculateOrderTotalPrice: Price_Per_lead__c = ' + leadOrder.Order_Total__c); // Using Order_Total__c for consistency if price already calculated
    System.debug('DEBUG: calculateOrderTotalPrice: Order_Amount_Text__c = ' + leadOrder.Order_Amount_Text__c);
    System.debug('DEBUG: calculateOrderTotalPrice: Second_Order_Amount__c = ' + leadOrder.Second_Order_Amount__c);
    System.debug('DEBUG: calculateOrderTotalPrice: Other_Order_Amount__c = ' + leadOrder.Other_Order_Amount__c);
    System.debug('DEBUG: calculateOrderTotalPrice: Overage_Invoice_Amount__c (before update check) = ' + leadOrder.Overage_Invoice_Amount__c);
    System.debug('DEBUG: calculateOrderTotalPrice: Invoice_Amount__c (before calc) = ' + leadOrder.Invoice_Amount__c);
    System.debug('DEBUG: calculateOrderTotalPrice: Credit_Applied_Elsewhere__c (before calc) = ' + leadOrder.Credit_Applied_Elsewhere__c);
    System.debug('DEBUG: calculateOrderTotalPrice: Credit_Amount_Applied__c (before calc) = ' + leadOrder.Credit_Amount_Applied__c);


    // Check for null values in critical fields for calculation.
    if (leadOrder.Order_Delivered__c == null 
        || leadOrder.Price_Per_lead__c == null 
        // || leadOrder.Order_Amount_Text__c == null
       ) {
      System.debug('DEBUG: calculateOrderTotalPrice: Returning early due to null Order Delivered, Price Per Lead.');
    // Removed the null check for Order Amount Text field. Order total Will now update as Order Delivered * Price Per Lead even with Order Amount being null or 0   
      leadOrder.Order_Total__c = 0.00;
      leadOrder.Total_Invoice_Amount__c = '0';
      leadOrder.Invoice_Amount__c = '0';
      // Importantly, DO NOT touch Overage_Quanitity__c and Overage_Invoice_Amount__c here.
      // They are manual fields.
      return;
    }

    Decimal totalPrice = 0.00;
         
    //Decimal pricePerLeadDec = (String.isNotBlank(leadOrder.Price_Per_lead__c) ? Decimal.valueOf(leadOrder.Price_Per_lead__c) : 0.00);
      Decimal pricePerLeadDec = 0.00;
if (String.isNotBlank(leadOrder.Price_Per_lead__c)) {
    try {
        pricePerLeadDec = Decimal.valueOf(leadOrder.Price_Per_lead__c.replace(',', '').replace('$', ''));
    } catch (Exception ex) {
        System.debug('Error parsing Price_Per_lead__c: ' + ex.getMessage());
    }
}           
      
    //Decimal orderAmountDec = (String.isNotBlank(leadOrder.Order_Amount_Text__c) ? Decimal.valueOf(leadOrder.Order_Amount_Text__c) : 0.00);
      Decimal orderAmountDec = 0.00;
if (String.isNotBlank(leadOrder.Order_Amount_Text__c)) {
    try {
        orderAmountDec = Decimal.valueOf(leadOrder.Order_Amount_Text__c.replace(',', '').replace('$', ''));
    } catch (Exception ex) {
        System.debug('Error parsing Order_Amount_Text__c: ' + ex.getMessage());
    }
}
    Decimal secondOrderAmountDec = (leadOrder.Second_Order_Amount__c != null ? leadOrder.Second_Order_Amount__c : 0.00);
    Decimal otherOrderAmountDec = (leadOrder.Other_Order_Amount__c != null ? leadOrder.Other_Order_Amount__c : 0.00);
    Decimal creditAppliedElsewhereDec = (leadOrder.Credit_Applied_Elsewhere__c != null ? leadOrder.Credit_Applied_Elsewhere__c : 0.00);
    //Decimal creditAmountAppliedDec = (String.isNotBlank(leadOrder.Credit_Amount_Applied__c) ? Decimal.valueOf(leadOrder.Credit_Amount_Applied__c) : 0.00);
      Decimal creditAmountAppliedDec = 0.00;
if (String.isNotBlank(leadOrder.Credit_Amount_Applied__c)) {
    try {
        creditAmountAppliedDec = Decimal.valueOf(leadOrder.Credit_Amount_Applied__c.replace(',', '').replace('$', ''));
    } catch (Exception ex) {
        System.debug('Error parsing Credit_Amount_Applied__c: ' + ex.getMessage());
    }
}
    System.debug('DEBUG: calculateOrderTotalPrice: creditAmountAppliedDec = ' + creditAmountAppliedDec);


    // CALCULATION 1: Invoice_Amount__c = price per lead * order amount
    // This calculation does not involve any credit fields.
    Decimal calculatedInvoiceAmount = pricePerLeadDec * orderAmountDec;
    leadOrder.Invoice_Amount__c = String.valueOf(calculatedInvoiceAmount);
    System.debug('DEBUG: calculateOrderTotalPrice: Calculated Invoice_Amount__c = ' + leadOrder.Invoice_Amount__c);


    // CALCULATION 2: Total_Invoice_Amount__c = Invoice_Amount__c - Credit_Amount_Applied__c
    Decimal invoiceAmountForTotalCalc = (String.isNotBlank(leadOrder.Invoice_Amount__c) ? Decimal.valueOf(leadOrder.Invoice_Amount__c) : 0.00);
    Decimal calculatedTotalInvoiceAmount = invoiceAmountForTotalCalc - creditAmountAppliedDec; // ONLY subtracting creditAmountAppliedDec
    leadOrder.Total_Invoice_Amount__c = String.valueOf(calculatedTotalInvoiceAmount);
    System.debug('DEBUG: calculateOrderTotalPrice: Calculated Total_Invoice_Amount__c = ' + leadOrder.Total_Invoice_Amount__c);


    // Total Order Amount is used for undelivered leads and internal logic, but not for overage calculation
    Decimal totalOrderAmount = orderAmountDec + secondOrderAmountDec + otherOrderAmountDec;
    System.debug('DEBUG: calculateOrderTotalPrice: pricePerLeadDec = ' + pricePerLeadDec);
    System.debug('DEBUG: calculateOrderTotalPrice: orderAmountDec = ' + orderAmountDec);
    System.debug('DEBUG: calculateOrderTotalPrice: totalOrderAmount (sum of all amounts) = ' + totalOrderAmount);

    // Calculate Order_Total__c based on delivered leads.
    // Overage Quantity and Overage Invoice Amount are NOT automatically calculated or touched here.
    totalPrice = leadOrder.Order_Delivered__c * pricePerLeadDec;
    System.debug('DEBUG: calculateOrderTotalPrice: Final totalPrice based on Order_Delivered__c and Price_Per_lead__c = ' + totalPrice);

    // Explicitly set Overage_Quanitity__c and Overage_Invoice_Amount__c to their CURRENT values
    

    leadOrder.Order_Total__c = totalPrice;
    System.debug('DEBUG: calculateOrderTotalPrice: Order_Total__c set to: ' + leadOrder.Order_Total__c);
    System.debug('DEBUG: calculateOrderTotalPrice: END');
  }



  /**
   * @description: This method calculates the undelivered lead amount.
   * Formula: Based on Order Amount vs. Order Delivered, or Remaining Amount / Price Per Lead.
   * @param orderDelivered The amount of leads delivered (Decimal, from Number field).
   * @param orderAmount The total amount of leads ordered (String, from Text field).
   * @param secondOrderAmount Additional order amount (String, converted from Currency field).
   * @param otherOrderAmount Other order amount (String, converted from Currency field).
   * @param status The current status of the order (String).
   * @param remaindingAmount The remaining amount (Decimal, from Number field).
   * @param pricePerLead The price per lead (String, from Text field).
   * @return The calculated undelivered lead amount as an Integer.
   */
  public static Integer calculateUndeliveredLeadAmount(
    Decimal orderDelivered,
    String orderAmount,
    String secondOrderAmount,
    String otherOrderAmount,
    String status,
    Decimal remaindingAmount,
    String pricePerLead
  ) {
    System.debug('DEBUG: calculateUndeliveredLeadAmount: START');
    System.debug('DEBUG: calculateUndeliveredLeadAmount: orderDelivered=' + orderDelivered);
    System.debug('DEBUG: calculateUndeliveredLeadAmount: orderAmount=' + orderAmount);
    System.debug('DEBUG: calculateUndeliveredLeadAmount: secondOrderAmount=' + secondOrderAmount);
    System.debug('DEBUG: calculateUndeliveredLeadAmount: otherOrderAmount=' + otherOrderAmount);
    System.debug('DEBUG: calculateUndeliveredLeadAmount: status=' + status);
    System.debug('DEBUG: calculateUndeliveredLeadAmount: remaindingAmount=' + remaindingAmount);
    System.debug('DEBUG: calculateUndeliveredLeadAmount: pricePerLead=' + pricePerLead);

    if (
      orderDelivered == null ||
      orderAmount == null ||
      secondOrderAmount == null ||
      otherOrderAmount == null
    ) {
      System.debug(
        'DEBUG: calculateUndeliveredLeadAmount: Returning 0 due to null critical parameters.'
      );
      return 0;
    }

    Set<String> relevantStatuses = new Set<String>{
      'Paused',
      'Delivered',
      'Credit Pending',
      'Closed',
      'Cancelled'
    };
    if (!relevantStatuses.contains(status)) {
      System.debug('DEBUG: calculateUndeliveredLeadAmount: Returning 0 due to irrelevant status: ' + status);
      return 0;
    }

    Integer orderAmountInt = Integer.valueOf(orderAmount);
    Integer secondOrderAmountInt = Integer.valueOf(secondOrderAmount);
    Integer otherOrderAmountInt = Integer.valueOf(otherOrderAmount);
    Integer orderDeliveredInt = Integer.valueOf(orderDelivered);
    Decimal pricePerLeadDec = Decimal.valueOf(pricePerLead);

    System.debug('DEBUG: calculateUndeliveredLeadAmount: Converted values - orderAmountInt=' + orderAmountInt + ', secondOrderAmountInt=' + secondOrderAmountInt + ', otherOrderAmountInt=' + otherOrderAmountInt + ', orderDeliveredInt=' + orderDeliveredInt + ', pricePerLeadDec=' + pricePerLeadDec);


    Integer totalOrderAmount = orderAmountInt + secondOrderAmountInt + otherOrderAmountInt;
    Integer undeliveredAmount = 0;
    System.debug('DEBUG: calculateUndeliveredLeadAmount: totalOrderAmount=' + totalOrderAmount);


    if(orderDeliveredInt < orderAmountInt) {
      undeliveredAmount = Math.abs(orderAmountInt - orderDeliveredInt);
      System.debug('DEBUG: calculateUndeliveredLeadAmount: orderDeliveredInt < orderAmountInt. undeliveredAmount=' + undeliveredAmount);
    } else {
      System.debug('DEBUG: calculateUndeliveredLeadAmount: orderDeliveredInt >= orderAmountInt path taken.');
      if (pricePerLeadDec != 0) {
        undeliveredAmount = Integer.valueOf(Math.abs(remaindingAmount / pricePerLeadDec));
        System.debug('DEBUG: calculateUndeliveredLeadAmount: pricePerLeadDec is not zero. undeliveredAmount=' + undeliveredAmount);
      } else {
        System.debug('DEBUG: calculateUndeliveredLeadAmount: Returning 0 because Price Per Lead is zero.');
        undeliveredAmount = 0;
      }
    }

    System.debug('DEBUG: calculateUndeliveredLeadAmount: END. Returning ' + undeliveredAmount);
    return undeliveredAmount;
  }



  /**
   * TODO: Implement logic to calculate Credit Applied Elsewhere.
   */

  /**
   * @description: This method calculates the overage quantity.
   * Trigger: Calculates when Order Delivered > Total Order Amount.
   * Formula: Order Delivered - Order Amount (for simplicity, but should be Total Order Amount if it considers all three).
   * @param orderDelivered The amount of leads delivered (Decimal, from Number field).
   * @param orderAmount The first order amount (String, from Text field).
   * @param secondOrderAmount The second order amount (String, converted from Currency field).
   * @param otherOrderAmount The other order amount (String, converted from Currency field).
   * @return The calculated overage as an Integer.
   */
  // This method is no longer directly used for setting Overage_Quanitity__c in calculateOrderTotalPrice
  // but is kept here for completeness if it's called elsewhere or for future use.
  public static Integer calculateOverage(
    Decimal orderDelivered,
    String orderAmount,
    String secondOrderAmount,
    String otherOrderAmount
  ) {
    if (
      orderDelivered == null ||
      orderAmount == null ||
      secondOrderAmount == null ||
      otherOrderAmount == null
    ) {
      System.debug('Error: Order Amount or Order Delivered is null in calculateOverage');
      return 0;
    }

    Integer orderAmountInt = Integer.valueOf(orderAmount);
    Integer secondOrderAmountInt = Integer.valueOf(secondOrderAmount);
    Integer otherOrderAmountInt = Integer.valueOf(otherOrderAmount);
    Integer orderDeliveredInt = Integer.valueOf(orderDelivered);
    Integer totalOrderAmount = orderAmountInt + secondOrderAmountInt + otherOrderAmountInt;
    Integer overage = 0;

    if (orderDeliveredInt > totalOrderAmount) {
      overage = orderDeliveredInt - orderAmountInt;
    }

    return overage;
  }



  /**
   * @description: This method calculates the total amount paid from overage invoices.
   * It sums amounts from invoices that have a 'Paid In Full' status.
   * @param overageInvoiceAmount The first overage invoice amount (String, from Text field).
   * @param secondOverageInvoiceAmount The second overage invoice amount (String, from Text field).
   * @param otherOverageInvoiceAmount The other overage invoice amount (String, converted from Currency field).
   * @param overageInvoiceStatus Status of the first overage invoice.
   * @param secondOverageInvoiceStatus Status of the second overage invoice.
   * @param otherOverageInvoiceStatus Status of the other overage invoice.
   * @return The total overage paid as a Decimal.
   */
  public static Decimal calculateTotalOveragePaid(
    String overageInvoiceAmount,
    String secondOverageInvoiceAmount,
    String otherOverageInvoiceAmount,
    String overageInvoiceStatus,
    String secondOverageInvoiceStatus,
    String otherOverageInvoiceStatus
  ) {
    System.debug('DEBUG: calculateTotalOveragePaid: START');
    System.debug('DEBUG: calculateTotalOveragePaid: overageInvoiceAmount=' + overageInvoiceAmount);
    System.debug('DEBUG: calculateTotalOveragePaid: overageInvoiceStatus=' + overageInvoiceStatus);
    System.debug('DEBUG: calculateTotalOveragePaid: secondOverageInvoiceAmount=' + secondOverageInvoiceAmount);
    System.debug('DEBUG: calculateTotalOveragePaid: secondOverageInvoiceStatus=' + secondOverageInvoiceStatus);
    System.debug('DEBUG: calculateTotalOveragePaid: otherOverageInvoiceAmount=' + otherOverageInvoiceAmount);
    System.debug('DEBUG: calculateTotalOveragePaid: otherOverageInvoiceStatus=' + otherOverageInvoiceStatus);


    if (
      overageInvoiceAmount == null ||
        overageInvoiceStatus == null //||
      //secondOverageInvoiceAmount == null ||
      //otherOverageInvoiceAmount == null ||
      
      //secondOverageInvoiceStatus == null ||
      //otherOverageInvoiceStatus == null
    ) {
      System.debug('DEBUG: calculateTotalOveragePaid: Returning 0.00 due to null critical parameters.');
      return 0.00;
    }

    Decimal totalOveragePaid = 0.00;

    System.debug('DEBUG: calculateTotalOveragePaid: Checking Overage_Invoice_Status...');
    if (overageInvoiceStatus == 'Paid In Full') {
      totalOveragePaid += (String.isNotBlank(overageInvoiceAmount) ? Decimal.valueOf(overageInvoiceAmount) : 0.00);
      System.debug('DEBUG: calculateTotalOveragePaid: Overage_Invoice_Status is "Paid In Full". Added: ' + (String.isNotBlank(overageInvoiceAmount) ? Decimal.valueOf(overageInvoiceAmount) : 0.00));
    } else {
      System.debug('DEBUG: calculateTotalOveragePaid: Overage_Invoice_Status is NOT "Paid In Full". Current status: "' + overageInvoiceStatus + '"');
    }

    System.debug('DEBUG: calculateTotalOveragePaid: Checking Second_Overage_Invoice_Status...');
    if (secondOverageInvoiceStatus == 'Paid In Full') {
      totalOveragePaid += (String.isNotBlank(secondOverageInvoiceAmount) ? Decimal.valueOf(secondOverageInvoiceAmount) : 0.00);
      System.debug('DEBUG: calculateTotalOveragePaid: Second_Overage_Invoice_Status is "Paid In Full". Added: ' + (String.isNotBlank(secondOverageInvoiceAmount) ? Decimal.valueOf(secondOverageInvoiceAmount) : 0.00));
    } else {
      System.debug('DEBUG: calculateTotalOveragePaid: Second_Overage_Invoice_Status is NOT "Paid In Full". Current status: "' + secondOverageInvoiceStatus + '"');
    }

    System.debug('DEBUG: calculateTotalOveragePaid: Checking Other_Overage_Invoice_Status...');
    if (otherOverageInvoiceStatus == 'Paid In Full') {
      totalOveragePaid += (String.isNotBlank(otherOverageInvoiceAmount) ? Decimal.valueOf(otherOverageInvoiceAmount) : 0.00);
      System.debug('DEBUG: calculateTotalOveragePaid: Other_Overage_Invoice_Status is "Paid In Full". Added: ' + (String.isNotBlank(otherOverageInvoiceAmount) ? Decimal.valueOf(otherOverageInvoiceAmount) : 0.00));
    } else {
      System.debug('DEBUG: calculateTotalOveragePaid: Other_Overage_Invoice_Status is NOT "Paid In Full". Current status: "' + otherOverageInvoiceStatus + '"');
    }
    System.debug('DEBUG: calculateTotalOveragePaid: Final totalOveragePaid = ' + totalOveragePaid);
    System.debug('DEBUG: calculateTotalOveragePaid: END');

    return totalOveragePaid;
  }


  /**
   * @description: This method calculates the Grand Total Paid for the Lead Order.
   * Formula: Total Invoice Amount + Total Overage Paid.
   * Triggered by all invoices being paid in full.
   * @param totalInvoiceAmount The total invoice amount (String, from Text field).
   * @param totalOveragePaid The total overage paid (Decimal).
   * @return The grand total paid as a Decimal.
   */
  public static Decimal calculateGrandTotalPaid(
    String totalInvoiceAmount,
    Decimal totalOveragePaid
  ) {
    if (totalInvoiceAmount == null || totalOveragePaid == null) {
      System.debug('Error: Total Invoice Amount or Total Overage Paid is null in calculateGrandTotalPaid');
      return 0.00;
    }

    Decimal totalInvoiceAmountDecimal = (String.isNotBlank(totalInvoiceAmount) ? Decimal.valueOf(totalInvoiceAmount) : 0.00);

    Decimal grandTotalPaid = totalInvoiceAmountDecimal + totalOveragePaid;

    return grandTotalPaid;
  }



  /**
   * @description: This method calculates the remaining amount for the lead order,
   * indicating either credit or amount owed.
   * Triggered by a Completed or Closed status.
   * Tiffany's Formula: (Order Delivered * price per lead) + (overages - Grand Total Paid)
   * Note: A positive result means amount owed, a negative result means credit for the firm.
   * @param orderTotal The total order amount (Decimal, from Currency field).
   * @param creditElsewhere The credit applied elsewhere (Decimal, assumed).
   * @param grandTotalPaid The grand total amount paid (Decimal).
   * @param totalRefundAmounts The total amount of refunds for this order (NEW: from Total_Refund_Amounts__c).
   * @return The calculated remaining amount as a Decimal.
   */
  public static Decimal calculateAmountOwedOrCredit(
    Decimal orderTotal,
    Decimal creditElsewhere,
    Decimal grandTotalPaid
  ) {
    System.debug('DEBUG: calculateAmountOwedOrCredit: START');
    System.debug('DEBUG: calculateAmountOwedOrCredit: orderTotal=' + orderTotal);
    System.debug('DEBUG: calculateAmountOwedOrCredit: creditElsewhere=' + creditElsewhere);
    System.debug('DEBUG: calculateAmountOwedOrCredit: grandTotalPaid=' + grandTotalPaid);

    if (orderTotal == null || creditElsewhere == null || grandTotalPaid == null) {
      System.debug('DEBUG: calculateAmountOwedOrCredit: Returning 0.00 due to null inputs.');
      return 0.00;
    }

    Decimal calculatedAmountOwedOrCredit = orderTotal + (creditElsewhere - grandTotalPaid);
    System.debug('DEBUG: calculateAmountOwedOrCredit: intermediate: (creditElsewhere - grandTotalPaid) = ' + (creditElsewhere - grandTotalPaid));
    System.debug('DEBUG: calculateAmountOwedOrCredit: Final calculatedAmountOwedOrCredit = ' + calculatedAmountOwedOrCredit);

    return calculatedAmountOwedOrCredit;
  }
}