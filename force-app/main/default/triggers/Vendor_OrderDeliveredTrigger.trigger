trigger Vendor_OrderDeliveredTrigger on Order (after update, after insert) {
    if(Trigger.isUpdate){
        Vendor_OrderDeliveredNotificationHandler.OrderDelivered(Trigger.new,Trigger.old);
        Vendor_OrderDeliveredNotificationHandler.UpdateClientPricePerLead(Trigger.new, Trigger.old);
    }
    if(Trigger.isInsert){
        Vendor_OrderDeliveredNotificationHandler.OrderDelivered(Trigger.new);
    }
}