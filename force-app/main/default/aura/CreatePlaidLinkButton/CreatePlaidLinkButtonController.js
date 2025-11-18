({
  doInit: function (component, event, helper) {
    var recordId = component.get("v.recordId");
    console.log("Record ID in doInit: ", recordId); // Debug statement to check recordId
    if (recordId) {
      var action = component.get("c.getPhoneNumbers");
      action.setParams({ leadId: recordId });

      action.setCallback(this, function (response) {
        var state = response.getState();
        if (state === "SUCCESS") {
          var phoneNumbers = response.getReturnValue();
          component.set("v.phoneNumbers", phoneNumbers);
          console.log("Phone Numbers: ", phoneNumbers); // Debug statement to check phone numbers
        } else {
          console.log("Failed with state: " + state);
        }
      });
      $A.enqueueAction(action);

      // Get the first name
      var actionFirstName = component.get("c.getLeadName");
      actionFirstName.setParams({ leadId: recordId });

      actionFirstName.setCallback(this, function (response) {
        var state = response.getState();
        if (state === "SUCCESS") {
          var leadName = response.getReturnValue();
          component.set("v.leadName", leadName);
          console.log("Lead Name: ", leadName); // Debug statement to check lead name
        } else {
          console.log("Failed with state: " + state);
        }
      });
      $A.enqueueAction(actionFirstName);

    } else {
      console.log("recordId is null in doInit");
    }
  },

  closeQuestionDialog: function (component, event, helper) {
    // Logic to handle the cancel action, if any
    component.set("v.resultMessage", "Action cancelled.");
  },

  createPlaidIDVerificationSession: function (component, event, helper) {
    component.set("v.isLoading", true); // Show spinner when create button is clicked
    component.set("v.isButtonDisabled", true); // Disable button when create button is clicked
    var action = component.get("c.CreatePlaidIDVerificationSession");
    action.setParams({ leadIds: [component.get("v.recordId")] });

    action.setCallback(this, function (response) {
      var state = response.getState();
      if (state === "SUCCESS") {
        console.log("ID Verification Session created successfully.");
        component.set("v.resultMessagePlaid", "ID Verification Session created successfully.");
        // Start polling for the updated data
        helper.pollForUpdatedData(component, event, helper);
      } else {
        console.log("Failed with state: " + state);
        component.set("v.resultMessagePlaid", "Failed to create ID Verification Session.");
        component.set("v.isLoading", false); // Hide spinner if creation fails
        component.set("v.isButtonDisabled", false); // Enable button if creation fails
      }
    });
    $A.enqueueAction(action);
  },

  sendPlaidLink: function (component, event, helper) {
    // Show the confirmation dialog
    component.set("v.showConfirmationDialog", true);
  },

  confirmConversion: function (component, event, helper) {
    // Logic to send the Plaid link
    var plaidIdUrl = component.get("v.plaidIdUrl");
    var leadName = component.get("v.leadName");
    // var phoneNumbers = component.get("v.phoneNumbers"); // Ensure you have a phoneNumber attribute

    var selectedPhoneNumber = component.get("v.selectedPhoneNumber");
    console.log("Selected Phone Number: ", selectedPhoneNumber); // Debug statement to check selected phone number

    console.log("Sending Plaid Link: " + plaidIdUrl + " to phone number: " + selectedPhoneNumber);

    var action = component.get("c.sendPlaidLinkPhoneMessage");
    action.setParams({ plaidURL: plaidIdUrl, phoneNumber: selectedPhoneNumber, leadName: leadName });

    action.setCallback(this, function (response) {
      var state = response.getState();
      if (state === "SUCCESS") {
        var result = response.getReturnValue();
        console.log(result);
        component.set("v.resultMessagePhone", result);
      } else {
        console.log("Failed with state: " + state);
        component.set("v.resultMessagePhone", "Failed to send Plaid Link.");
      }
      component.set("v.showConfirmationDialog", false);
    });
    $A.enqueueAction(action);
  },

  declineConversion: function (component, event, helper) {
    // Close the confirmation dialog
    component.set("v.showConfirmationDialog", false);
  }
});