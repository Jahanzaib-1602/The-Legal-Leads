/**
* @File Name: GenerateRecordPDFUtil.cls
* @Description: Creates a PDF using a MINI APP template and attaches it to the record on a client scope
* @author: Alejandro Bernal
* @modified By:
* @modification:
* @Last Modified On: June 11, 2025
* @Modification Log:
*==============================================================================
* Ver |   Date   |      Author      |  Version
*==============================================================================
* 1.0 | 06/11/25 | Alejandro Bernal |  Initial Version
**/

public class GenerateRecordPDFUtil implements Queueable, Database.AllowsCallouts {
    private String recordId;
    private String visualforcePage; // Name of the VF page to render
    
    public GenerateRecordPDFUtil(String recordId, String visualforcePage) {
        this.recordId = recordId;
        this.visualforcePage = visualforcePage;
    }
    
    // Invocable method to use in Flow
    @InvocableMethod(
        label='Generate Mini App PDF'
        description='Generates a PDF of the Mini App. It gets added to documents of that record.'
    )
    public static void generatePDFFromFlow(List<PDFRequest> requests) {
        // Process all requests (Flow sends inputs as a List)
        for (PDFRequest req : requests) {
            // For asynchronous execution
            if (req.runAsync) {
                System.enqueueJob(
                    new GenerateRecordPDFUtil(req.recordId, req.visualforcePage)
                );
            }
            // For synchronous execution
            else {
                new GenerateRecordPDFUtil(req.recordId, req.visualforcePage).generatePDFSync();
            }
        }
    }
    
    // Class to handle flow inputs
    public class PDFRequest {
        @InvocableVariable(label='Client Record ID' required=true)
        public String recordId;
        
        @InvocableVariable(
            label='Visualforce Page Name'
            required=true
            description='Name of the Visualforce page without the .page extension'
        )
        public String visualforcePage;
        
        @InvocableVariable(
            label='Run Asynchronously'
            required=false
            description='If true, the PDF will be generated in the background'
        )
        public Boolean runAsync = false;
    }
    
    public void execute(QueueableContext context) {
        generateAndSavePDF();
    }
    
    // Method to run synchronously if needed
    public void generatePDFSync() {
        generateAndSavePDF();
    }
    
    private void generateAndSavePDF() {
        try {
            // Get the Page reference for the Visualforce page
            PageReference pdfPage = new PageReference('/apex/' + visualforcePage);
            pdfPage.getParameters().put('id', recordId);
            
            //  create pdf name
            String pdfName = createPdfName(recordId);
            
            // Generate the PDF blob
            Blob pdfBlob;
            if (Test.isRunningTest()) {
                pdfBlob = Blob.valueOf('Test PDF Content');
            } else {
                pdfBlob = pdfPage.getContentAsPDF();
            }
            
            // Create ContentVersion
            ContentVersion contentVersion = new ContentVersion();
            contentVersion.Title = pdfName;
            contentVersion.PathOnClient = pdfName + '.pdf';
            contentVersion.VersionData = pdfBlob;
            contentVersion.IsMajorVersion = true;
            
            // Try using FirstPublishLocationId which works for standard objects
            contentVersion.FirstPublishLocationId = recordId;
            
            insert contentVersion;
            
            // Query to get the ContentDocumentId
            ContentVersion insertedVersion = [
                SELECT Id, ContentDocumentId
                FROM ContentVersion
                WHERE Id = :contentVersion.Id
            ];
            
            // Create ContentDocumentLink if needed (for custom objects or if FirstPublishLocationId didn't work)
            List<ContentDocumentLink> existingLinks = [
                SELECT Id
                FROM ContentDocumentLink
                WHERE ContentDocumentId = :insertedVersion.ContentDocumentId AND LinkedEntityId = :recordId
                LIMIT 1
            ];
            
            if (existingLinks.isEmpty()) {
                ContentDocumentLink contentLink = new ContentDocumentLink();
                contentLink.ContentDocumentId = insertedVersion.ContentDocumentId;
                contentLink.LinkedEntityId = recordId;
                contentLink.ShareType = 'V'; // V = Viewer
                contentLink.Visibility = 'AllUsers';
                
                insert contentLink;
            }
        } catch (Exception e) {
            System.debug('Error generating PDF: ' + e.getMessage() + ' - ' + e.getStackTraceString());
            throw e;
        }
    }
    
    private String createPdfName(Id clientId) {
        String pdfName = '';
        // find the client and get the name + date
        List<Client__c> clients = [SELECT Id, Name FROM Client__c WHERE Id=:clientId LIMIT 1];
        
        if (!clients.isEmpty()) {
            String clientName = clients[0].Name;
            
            // Replace spaces with underscores (corrected)
            clientName = clientName.replaceAll(' ', '_');
            
            Long unixTime = Datetime.now().getTime() / 1000;
            
            pdfName = 'Mini_App_' + clientName + '_' + unixTime;
        } else {
            // Add this else block with debug statement
            System.debug('No clients found');
            
            // Provide a default name when client not found
            Long unixTime = Datetime.now().getTime() / 1000;
            pdfName = 'Mini_App_Unknown_' + unixTime;
        }
        
        return pdfName;
    }
}