({
    doInit : function(component, event, helper)
    {
        var recordId = component.get("v.recordId");
        var action = component.get("c.QBIntegration");
        action.setParams
        ({
            "leadOrderIds":recordId
        });
        action.setCallback(this,function(response)
                           {
                               var invoiceResult = response.getReturnValue();
                               component.set("v.result", invoiceResult.queryFailure);
                               var result = component.get("v.result");
                               if(result===false)
                               {
                                   component.set("v.Loader", false);
                                   var dismissActionPanel = $A.get("e.force:closeQuickAction");
                                   dismissActionPanel.fire();
                                   var message = invoiceResult.errorMessage;
                                   var toastEvent = $A.get("e.force:showToast");
                                   toastEvent.setParams({
                                       "title": "Success",
                                       "message": message,
                                       type:"Success",
                                       duration: 1000
                                   });
                                   $A.get('e.force:refreshView').fire();
                                   toastEvent.fire();
                               }
                               else
                               {
                                   component.set("v.Loader", false);
                                   var dismissActionPanel = $A.get("e.force:closeQuickAction");
                                   dismissActionPanel.fire();
                                   var message = invoiceResult.errorMessage;
                                   var toastEvent = $A.get("e.force:showToast");
                                   toastEvent.setParams({
                                       "title": "Error",
                                       "message": message,
                                       type:"Error",
                                       duration: 1000
                                   });
                                   toastEvent.fire();
                               }
                           });
        $A.enqueueAction(action);
    }
})