({
    confirmReplacementRequest: function(component, event, helper) {
        component.set("v.showConfirm", false);
        var replacementReason = component.get("v.replacementReason");
        var fileNames = component.get("v.fileNames");
        var documentIds = component.get("v.documentIds");
        
        var notempty = true;
        if(typeof replacementReason == "undefined") {
            notempty = false;
        }else if(replacementReason.trim() === "") notempty = false;
        
        if (notempty) {
            var action = component.get("c.createReplacementRequestCase");
            action.setParams({
                clientId: component.get("v.recordId"),
                reason: 'REPLACEMENT REQUESTS',
                replacementReason: replacementReason,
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
                    message: "Replacement Request submitted successfully.",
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
        }else {
            var toastEvent = $A.get("e.force:showToast");
            toastEvent.setParams({
                title: "Error",
                message: "Please provide replacement reason before confirming your request.",
                type: "Error",
                duration: 1000
            });
            toastEvent.fire();
            component.set("v.showConfirm", true);
        }
    },

    declineConversion: function(component, event, helper) {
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
        console.log('filePreviews:'+filePreviews);
    },
    
    isEmptyOrWhitespace: function(str) {
        return /^\s*$/.test(str);
    }
})