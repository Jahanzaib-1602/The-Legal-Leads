({
  doInit: function(component, event, helper) {
   component.set("v.showConfirmationDialog", true);
  },

  confirmConversion: function(component, event, helper) {
    component.set("v.showConfirmationDialog", false);
    component.set("v.Loader", true);
      
    var spinner = component.find("mySpinner");
    $A.util.toggleClass(spinner, "slds-hide");
    var recordId = component.get("v.recordId");
    var action = component.get("c.createClient");
    action.setParams({
      leadId: recordId
    });

    action.setCallback(this, function(response) {
      var state = response.getState();
      console.log(response.getState());
      console.log(response.getReturnValue());

      if (state === "SUCCESS") {
        component.set("v.Loader", false);
        var clientDetails = response.getReturnValue();
        if (clientDetails.errorMessage == null) {
          component.set("v.Show", true);
          component.set("v.client", clientDetails.clientUrl);
          component.set("v.Name", clientDetails.clientName);
        } else {
          var dismissActionPanel = $A.get("e.force:closeQuickAction");
          dismissActionPanel.fire();
          var toastEvent = $A.get("e.force:showToast");
          toastEvent.setParams({
            title: "Error",
            message: clientDetails.errorMessage,
            type: "Error",
            duration: 1000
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