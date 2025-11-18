// ({
//     myAction : function(component, event, helper) {

//     }
// })

({
    confirmSupportRequest: function(component, event, helper) {
        component.set("v.showConfirm", false);
        var supportReason = component.get("v.supportReason");
        var fileNames = component.get("v.fileNames");
        var documentIds = component.get("v.documentIds");
        
        var notempty = true;
        if (typeof supportReason == "undefined") {
            notempty = false;
        } else if (supportReason.trim() === "") {
            notempty = false;
        }

        if (notempty) {
            var action = component.get("c.createSupportCase");
            action.setParams({
                clientId: component.get("v.recordId"),
                reason: 'SUPPORT REQUEST',
                supportReason: supportReason,
                fileNames: fileNames,
                documentIds: documentIds
            });

            action.setCallback(this, function(response) {
                var state = response.getState();
                if (state === "SUCCESS") {
                    var dismissActionPanel = $A.get("e.force:closeQuickAction");
                    dismissActionPanel.fire();
                    var toastEvent = $A.get("e.force:showToast");
                    toastEvent.setParams({
                        title: "Success",
                        message: "Support request submitted successfully.",
                        type: "success",
                        duration: 1000
                    });
                    toastEvent.fire();
                } else if (state === "ERROR") {
                    var errors = response.getError();
                    if (errors && errors[0] && errors[0].message) {
                        var errorMessage = errors[0].message;
                        var toastEvent = $A.get("e.force:showToast");
                        toastEvent.setParams({
                            title: "Error",
                            message: errorMessage,
                            type: "error",
                            duration: 1000
                        });
                        toastEvent.fire();
                    } else {
                        console.log("Unknown error");
                    }
                }
            });

            $A.enqueueAction(action);
        } else {
            var toastEvent = $A.get("e.force:showToast");
            toastEvent.setParams({
                title: "Error",
                message: "Please provide details for the support request before submitting.",
                type: "error",
                duration: 1000
            });
            toastEvent.fire();
            component.set("v.showConfirm", true);
        }
    },

    declineSupport: function(component, event, helper) {
        var dismissActionPanel = $A.get("e.force:closeQuickAction");
        dismissActionPanel.fire();
    },

    handleFileUpload: function(component, event, helper) {
        var uploadedFiles = event.getParam("files");
        var filePreviews = component.get("v.filePreviews") || [];
        var fileNames = component.get("v.fileNames") || [];
        var documentIds = component.get("v.documentIds") || [];

        for (var i = 0; i < uploadedFiles.length; i++) {
            fileNames.push(uploadedFiles[i].name);
            documentIds.push(uploadedFiles[i].documentId);
            filePreviews.push({
                ContentDocumentId: uploadedFiles[i].documentId,
                FileName: uploadedFiles[i].name,
            });
        }

        component.set("v.fileNames", fileNames);
        component.set("v.documentIds", documentIds);
        component.set("v.filePreviews", filePreviews);
        console.log('filePreviews:', filePreviews);
    }
})