({
    doInit : function(component, event, helper)
    {
        var spinner = component.find("mySpinner");
        $A.util.toggleClass(spinner, "slds-hide");
        var recordId = component.get("v.recordId");
        var action = component.get("c.createDocument");
        action.setParams
        ({
            "leadId":recordId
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
                                   var toastEvent = $A.get("e.force:showToast");
                                   if(returnedResponse.statusCode===200 || returnedResponse.statusCode===201)
                                   {
                                       $A.get('e.force:refreshView').fire();
                                        toastEvent.setParams({
                                           "title": "Success!",
                                           "message": 'Document created on PandaDoc',
                                           type:"success",
                                           duration: 100
                                       });
                                       var url='https://app.pandadoc.com/a/#/documents/'+returnedResponse.responseBody;
                                       window.open(url)
                                   }
                                   else{
                                       console.log('error')
                                       toastEvent.setParams({
                                           "title": "Error!",
                                           "message": returnedResponse.responseBody,
                                           type:"error",
                                           duration: 1000
                                       });
                                   }
                                   
                                   toastEvent.fire();
                                   $A.get("e.force:closeQuickAction").fire()                               
                               }
                               else{
                                   console.log('error')
                                   var errors = response.getError();   
                                   component.set('v.isSending',false)
                                   var toastEvent = $A.get("e.force:showToast");
                                   toastEvent.setParams({
                                       "title": "Error!",
                                       "message": errors[0].message,
                                       "type":"error"
                                   });
                                   toastEvent.fire();
                                   $A.get("e.force:closeQuickAction").fire()
                               }
                           })
        $A.enqueueAction(action);
        
    }})