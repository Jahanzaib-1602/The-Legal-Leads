({
  pollForUpdatedData: function (component, event, helper) {
    // Get initial values
    var initialPlaidIdUrl = component.get("v.plaidIdUrl");
    var initialPlaidId = component.get("v.plaidId");

    var interval = setInterval(
      $A.getCallback(function () {
        var action = component.get("c.getUpdatedLeadData");
        action.setParams({ leadId: component.get("v.recordId") });
        action.setCallback(this, function (response) {
          var state = response.getState();
          if (state === "SUCCESS") {
            var leadData = response.getReturnValue();
            var newPlaidIdUrl = leadData.Plaid_ID_URL__c;
            var newPlaidId = leadData.Plaid_ID__c;

            // Check if the values have changed
            if (newPlaidIdUrl !== initialPlaidIdUrl || newPlaidId !== initialPlaidId) {
              component.set("v.plaidIdUrl", newPlaidIdUrl);
              component.set("v.plaidId", newPlaidId);
              clearInterval(interval); // Stop polling once new data is retrieved
              component.set("v.isLoading", false); // Hide spinner
              component.set("v.isButtonDisabled", true); // Disable button after successful update
              // Refresh the record view
              $A.get("e.force:refreshView").fire();
            }
          } else {
            console.log("Failed with state: " + state);
          }
        });
        $A.enqueueAction(action);
      }),
      10000 // Poll every 10 seconds
    );
  }
});