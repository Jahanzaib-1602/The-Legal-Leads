global class QBInvoiceScheduler implements Schedulable
{
    global void execute(SchedulableContext sc)
     {
     QBInvoiceBatch tokenSchedule = new QBInvoiceBatch(); // Your batch class
     database.executeBatch(tokenSchedule);
     }
}