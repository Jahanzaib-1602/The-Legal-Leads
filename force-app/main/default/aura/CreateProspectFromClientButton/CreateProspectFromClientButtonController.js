({
    doInit: function(component, event, helper) {
        component.set("v.SelectPicklist", true);
        // get the client ID from the current record page
        var clientId = component.get("v.recordId");
        component.set("v.clientId", clientId);
        
        // retrieve the picklist values for the Campaign_Type__c field
        var action = component.get("c.getCampaignTypePicklistValues");
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var picklistValues = response.getReturnValue();
                component.set("v.picklistValues", picklistValues);
                if(picklistValues.length !=0)
                {
                  component.set("v.campaignType", picklistValues[0]);
                }
            } else {
              console.log('error in init');
                // handle error
            }
        });
  
        $A.enqueueAction(action);
    },

    handleCampaignTypeChange: function(component, event, helper) {
        var campaignType = event.getSource().get("v.value");
        component.set("v.campaignType", campaignType);
    },
  
    createProspect: function(component, event, helper) {
      component.set("v.SelectPicklist", false);
      component.set("v.Loader", true);
        
      var recordId = component.get("v.recordId");
      console.log(recordId);
      var campaignTypevalue = component.get("v.campaignType");
      console.log(campaignTypevalue);
      var action = component.get("c.createLead");
      action.setParams({
        clientId: recordId,
        campaignType: campaignTypevalue
      });
  
      action.setCallback(this, function(response) {
        var state = response.getState();
  
        if (state === "SUCCESS") {
          component.set("v.Loader", false);
          var leadDetails = response.getReturnValue();
          if (leadDetails.errorMessage == null) {
            component.set("v.Show", true);
            component.set("v.lead", leadDetails.leadUrl);
            component.set("v.Name", leadDetails.leadName);
          } else {
            var dismissActionPanel = $A.get("e.force:closeQuickAction");
            dismissActionPanel.fire();
            var toastEvent = $A.get("e.force:showToast");
            toastEvent.setParams({
              title: "Error",
              message: leadDetails.errorMessage,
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