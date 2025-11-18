public class AttachPandadocDocuments {
    
    @invocableMethod(label='Attach_Pandadoc_documents')
    public static void attachDocuments(List<Id> clientId)
    {
        if(System.IsBatch() == false && System.isFuture() == false)
        { 
            attachDocumentsFuture(clientId);
        }
    }
    
    @future(callout = true)
    public static void attachDocumentsFuture(List<Id> clientId) {
        Lead currentLead = [Select Name, document__c, Disclaimer_ID__c from Lead where id=:clientId]; 
        
        String retainerID = currentLead.document__c;
        String disclaimerID = currentLead.Disclaimer_ID__c;
        String leadName = currentLead.Name.replace(' ','_');
        
        // retainer
        ContentVersion reainerC = new ContentVersion();
        if (retainerID != null && retainerID != '0') {
            reainerC = savePdfAsContentVersion(retainerID, 'Retainer_'+leadName+'.pdf', clientId[0]);
        }
        
        // Disclaimer
        ContentVersion disclaimerC = new ContentVersion();
        if (disclaimerID != null) {
            disclaimerC = savePdfAsContentVersion(disclaimerID, 'Disclaimer_'+leadName+'.pdf', clientId[0]);
        }
        if (retainerID != null && retainerID != '0') {
        insert reainerC;
        }
        insert disclaimerC;
    }

    private static ContentVersion savePdfAsContentVersion(String documentId, String fileName, Id parentId) {
        Http http = new Http();
        HttpRequest request = new HttpRequest();
        request.setEndpoint('https://api.pandadoc.com/public/v1/documents/'+documentId+'/download');
        request.setMethod('GET');
        request.setHeader('Authorization', 'API-Key 0e884b62f6436213bbd6972c39666baa5d108769');
        HttpResponse response = http.send(request);

        if (response.getStatusCode() == 200) {
            // Create ContentVersion record
            ContentVersion content = new ContentVersion();
            content.Title = fileName;
            content.PathOnClient = fileName;
            content.VersionData = response.getBodyAsBlob();
            content.FirstPublishLocationId = parentId;
            
            
            System.debug('PDF '+fileName+ ' successfully added as ContentVersion: ' + content.Id);
            return content;
        } else {
            ContentVersion content = new ContentVersion();
            System.debug('HTTP request failed, status code: ' + response.getStatusCode());
            System.debug('Response Body: ' + response.getBody());
            return content;
        }
    } 
}