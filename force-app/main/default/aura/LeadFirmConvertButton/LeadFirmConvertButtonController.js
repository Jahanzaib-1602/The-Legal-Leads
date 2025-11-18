({
    doInit : function(component, event, helper)
    {
        var spinner = component.find("mySpinner");
        var dismissActionPanel = $A.get("e.force:closeQuickAction");
        $A.util.toggleClass(spinner, "slds-hide");
        var recordId = component.get("v.recordId");
        var action = component.get("c.createAccount");
        action.setParams
        ({
            "firmId":recordId
        });
        
        action.setCallback(this,function(response)
                           {
                               var state = response.getState();
                               var state1 = response.getReturnValue();
                               if(state1 == null)
                               {
                                   dismissActionPanel.fire();
                                   var toastEvent = $A.get("e.force:showToast");
                                   toastEvent.setParams({
                                       "title": "Error",
                                       "message": "This Firm-Lead is already converted.",
                                       type:"Error",
                                       duration: 1000
                                   });
                                   toastEvent.fire();
                                   
                               }
                               else if(state==="SUCCESS")
                               {
                                   component.set("v.Loader", false);
                                   component.set("v.Show", true);
                                   var accDetails = response.getReturnValue();
                                   component.set("v.Accurl", accDetails.accountUrl);
                                   component.set("v.Accname", accDetails.accountName);
                                   component.set("v.Name", accDetails.leadName);
                               }
                               
                           });
        $A.enqueueAction(action);
    }
})