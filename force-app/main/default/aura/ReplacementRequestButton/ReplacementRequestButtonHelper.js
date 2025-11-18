({
    getContentVersionByDocumentId: function(component, documentId, callback) {
        console.log(documentId);
        var action = component.get("c.getContentVersionByDocumentId");
        action.setParams({
            documentId: documentId
        });

        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var contentVersion = response.getReturnValue();
                callback(contentVersion);
            } else {
                console.error("Error fetching ContentVersion");
                callback(null);
            }
        });

        $A.enqueueAction(action);
    }
})