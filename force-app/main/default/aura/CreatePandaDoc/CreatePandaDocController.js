({
    doInit : function(component, event, helper)
    {
        var spinner = component.find("mySpinner");
        $A.util.toggleClass(spinner, "slds-hide");
        var recordId = component.get("v.recordId");
        var action = component.get("c.createDocument");
        action.setParams
        ({
            //"leadId":recordId
            "orderId":recordId
        });
        
        action.setCallback(this,function(response)
                           {
                               var state = response.getState();
                               if(state==="SUCCESS")
                               {
                                   component.set("v.Loader", false);
                                   var returnedResponse=response.getReturnValue()
                                   console.log(returnedResponse.statusCode)
                                   console.log(returnedResponse.responseBody)
                                   if(returnedResponse.statusCode==200 || returnedResponse.statusCode==201){
                                       $A.get('e.force:refreshView').fire();
                                       var documentUrl="https://app.pandadoc.com/a/#/documents/"+returnedResponse.responseBody
                                       console.log(documentUrl)
                                       window.open(documentUrl,'_blank')
                                   }else{
                                       console.log(returnedResponse.responseBody)
                                       var toastEvent = $A.get("e.force:showToast");
                                       toastEvent.setParams({
                                           "title": "Error",
                                           "message": returnedResponse.responseBody,
                                           type:"Error",
                                           duration: 1000
                                       });
                                       toastEvent.fire();
                                   }
                               }
                               else
                               {
                                   var toastEvent = $A.get("e.force:showToast");
                                   toastEvent.setParams({
                                       "title": "Error",
                                       "message": "Something went wrong!",
                                       type:"Error",
                                       duration: 1000
                                   });
                                   toastEvent.fire();
                               }
                               var dismissActionPanel = $A.get("e.force:closeQuickAction");
                               dismissActionPanel.fire();
                           });
        $A.enqueueAction(action);
    }
})