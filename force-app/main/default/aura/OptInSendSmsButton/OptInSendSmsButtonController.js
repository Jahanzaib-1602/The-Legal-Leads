({
    doInit: function(component, event, helper) {
     component.set("v.showConfirmationDialog", true);
    },
  
    confirmConversion: function(component, event, helper) {
      component.set("v.showConfirmationDialog", false);
      
      var recordId = component.get("v.recordId");
      var ObjectName = component.get("v.sObjectName");
      var action = component.get("c.OptInSendSmsAura");
      action.setParams({
        leadId: recordId,
        ObjectName: ObjectName
      });
  
      action.setCallback(this, function(response) {
        var state = response.getState();
        console.log(response.getState());
        console.log(response.getReturnValue());
  
        if (state === "SUCCESS") {
            var details = response.getReturnValue();
            if (details.ErrorMessage == null) {
                console.log(details.SuccessMessage);
            var dismissActionPanel = $A.get("e.force:closeQuickAction");
              dismissActionPanel.fire();
              var toastEvent = $A.get("e.force:showToast");
              toastEvent.setParams({
                title: "Success",
                message: details.SuccessMessage,
                type: "Success",
                duration: 1000
              });
              toastEvent.fire();

            } else {
                console.log(details.ErrorMessage);
              var dismissActionPanel = $A.get("e.force:closeQuickAction");
              dismissActionPanel.fire();
              var toastEvent = $A.get("e.force:showToast");
              toastEvent.setParams({
                title: "Error",
                message: details.ErrorMessage,
                type: "Error",
              });
              toastEvent.fire();
            }
          }
      });
      $A.enqueueAction(action);
    },
  
    declineConversion: function(component, event, helper) {
      var dismissActionPanel = $A.get("e.force:closeQuickAction");
      dismissActionPanel.fire();
    }
  });