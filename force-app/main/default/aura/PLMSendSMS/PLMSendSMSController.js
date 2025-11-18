({
    doInit: function(component, event, helper) {
     
      var recordId = component.get("v.recordId");
      console.log('Record ID in doInit: ', recordId); // Debug statement to check recordId
      
      if (recordId) {
          var action = component.get("c.getPhoneNumbers");
          action.setParams({ leadId: recordId });

          action.setCallback(this, function(response) {
              var state = response.getState();
              if (state === "SUCCESS") {
                  console.log("Phone Numbers: ", response.getReturnValue());
                  var phoneNumbers = response.getReturnValue();
                  component.set("v.phoneNumbers", phoneNumbers);
              } else {
                  console.log("Failed with state: " + state);
              }
          });
          $A.enqueueAction(action);
      } else {
          console.log("recordId is null in doInit");
      }
      
      component.set("v.showConfirmationDialog", true);
    },
  
    confirmConversion: function(component, event, helper) {
      component.set("v.showConfirmationDialog", false);
      
      var recordId = component.get("v.recordId");
      var selectedPhoneNumber = component.get("v.selectedPhoneNumber");
      console.log('Selected Phone Number: ', selectedPhoneNumber); // Debug statement to check selected phone number

      var action = component.get("c.PLMSendSMSAura");
      action.setParams({
        leadId: recordId,
        phoneNumber: selectedPhoneNumber
      });
  
      action.setCallback(this, function(response) {
        var state = response.getState();
        console.log("test: ", response.getState());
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