trigger OrderDeliveredTrigger on Order (after update, after insert) {
    if(Trigger.isUpdate){
        OrderDeliveredNotificationHandler.OrderDelivered(Trigger.new,Trigger.old);
    }
    if(Trigger.isInsert){
        OrderDeliveredNotificationHandler.OrderDelivered(Trigger.new);
    }
}