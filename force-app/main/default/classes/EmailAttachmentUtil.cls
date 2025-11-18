public class EmailAttachmentUtil {
  public class FlowInput {
    @InvocableVariable(required=true)
    public Id clientId;
  }

  public class FlowOutput {
    @InvocableVariable
    public String attachmentIds;
  }

  // return a string of attachment+content document Ids
  // Comma seperated eg: '068VD000005LASzYAO,068VD000005LQPfYAO,00PVD0000090U0v2AE'
  String pdfAttachmentIds = '';
  // for content Versions
  Set<Id> linkedDocIds = new Set<Id>();

  @InvocableMethod(label='Get Email Attachments' description='Get Email Attachments')
  public static List<FlowOutput> sendEmailAttachment(List<FlowInput> inputList) {
    // Create output for Flow
    List<FlowOutput> outputs = new List<FlowOutput>();

    // Process each input
    for (FlowInput input : inputList) {
      List<Attachment> attachments = getAttachments(input.clientId);
      //List<ContentVersion> contentVersions = getContentVersions(input.clientId);
      //NEW TEST FOR PDF IDV Checking 
      List<ContentVersion> contentVersions = getEmailReadyContentVersions(input.clientId);


      System.debug('attachments: ' + attachments);
      System.debug('contentVersions: ' + contentVersions);

      // Create a new output object
      FlowOutput output = new FlowOutput();

      // Get the comma-separated string of IDs
      output.attachmentIds = createStringOfIds(attachments, contentVersions);
      
      System.debug('Final IDs passed to Flow: ' + output.attachmentIds);


      // Add to outputs list
      outputs.add(output);
    }

    System.debug('outputs:  ' + outputs);

    return outputs;
  }

  // find attachments
  // V1
  /*
  private static List<Attachment> getAttachments(Id clientId) {
    List<Attachment> matchingAttachments = [
      SELECT Id, Name, ParentId
      FROM Attachment
      WHERE
        ParentId = :clientId
        AND (Name LIKE '%Retainer%'
        OR Name LIKE '%Disclaimer%'
        OR Name LIKE '%idv_%' OR Name LIKE '%Mini_%')
      ORDER BY CreatedDate DESC
    ];

    return matchingAttachments;
  }
    */
    //V2- Find attachments but exclude Ghost Disclaimer 
    @TestVisible
    private static List<Attachment> getAttachments(Id clientId) {
  List<Attachment> matchingAttachments = [
    SELECT Id, Name, ParentId
    FROM Attachment
    WHERE
      ParentId = :clientId
      AND (
        (Name LIKE '%Retainer%' OR Name LIKE '%Disclaimer%' OR Name LIKE 'idv_%' OR Name LIKE 'Mini_%' OR Name LIKE '%Affidavit%' OR Name LIKE '%HITECH%' OR Name LIKE '%VA%')
        AND Name != 'Disclaimer_TestJohn_C._Test.pdf'
      )
    ORDER BY CreatedDate DESC
  ];
  return matchingAttachments;
}

    

  // find content versions
	@TestVisible
    private static List<ContentVersion> getContentVersions(Id clientId) {
    // Initialize local collection instead of using class variable
    Set<Id> linkedDocIds = new Set<Id>();

    for (ContentDocumentLink link : [
        SELECT ContentDocumentId
        FROM ContentDocumentLink
        WHERE LinkedEntityId = :clientId
    ]) {
        linkedDocIds.add(link.ContentDocumentId);
    }

    List<ContentVersion> matchingContentVersions = new List<ContentVersion>();

    if (!linkedDocIds.isEmpty()) {
        // Get all Retainer, Disclaimer, Mini_ content versions
        List<ContentVersion> generalDocs = [
            SELECT Id, Title, ContentDocumentId, VersionNumber, CreatedDate
            FROM ContentVersion
            WHERE
                ContentDocumentId IN :linkedDocIds
                AND IsLatest = TRUE
                AND (
                    Title LIKE '%Retainer%' OR
                    Title LIKE '%Disclaimer%' OR
                    Title LIKE '%Affidavit%' OR
                    Title LIKE '%Mini_%' OR
                    Title LIKE '%HITECH%' OR
                    Title LIKE '%VA%' OR
                    Title LIKE '%Background Verification Report%' OR
                    Title LIKE '%Medical Report%'
                )
            ORDER BY CreatedDate DESC
        ];
        System.debug(' General Content Versions: ' + generalDocs);

        // Get latest IDV content version only
        List<ContentVersion> latestIdv = [
            SELECT Id, Title, ContentDocumentId, VersionNumber, CreatedDate
            FROM ContentVersion
            WHERE
                ContentDocumentId IN :linkedDocIds
                AND IsLatest = TRUE
                AND Title LIKE '%idv_%'
            ORDER BY CreatedDate DESC
            LIMIT 1
        ];
        System.debug(' Latest IDV Content Version: ' + latestIdv);

        matchingContentVersions.addAll(generalDocs);
        matchingContentVersions.addAll(latestIdv);
    } else {
        System.debug(' No ContentDocumentLinks found for client: ' + clientId);
    }

    System.debug(' Final matchingContentVersions: ' + matchingContentVersions);
    return matchingContentVersions;
}


  // Utility method to transform attachments and content versions to a string of comma-separated IDs
  private static String createStringOfIds(
    List<Attachment> attachments,
    List<ContentVersion> contentVersions
  ) {
    List<String> allIds = new List<String>();

    // Add all attachment IDs
    for (Attachment att : attachments) {
      allIds.add(att.Id);
    }

    // Add all content document IDs
    for (ContentVersion cv : contentVersions) {
      allIds.add(cv.Id);
    }

    // Join IDs with commas
    return String.join(allIds, ',');
  }
    
  
    // NEW METHOD: This is for EMAIL only - converts IDV to PDF
  @TestVisible
  private static List<ContentVersion> getEmailReadyContentVersions(Id clientId) {
    // Initialize local collection instead of using class variable
    Set<Id> linkedDocIds = new Set<Id>();

    for (ContentDocumentLink link : [
        SELECT ContentDocumentId
        FROM ContentDocumentLink
        WHERE LinkedEntityId = :clientId
    ]) {
        linkedDocIds.add(link.ContentDocumentId);
    }

    List<ContentVersion> matchingContentVersions = new List<ContentVersion>();

    if (!linkedDocIds.isEmpty()) {
        // Get all Retainer, Disclaimer, Mini_ content versions
        List<ContentVersion> generalDocs = [
            SELECT Id, Title, ContentDocumentId, VersionNumber, CreatedDate
            FROM ContentVersion
            WHERE
                ContentDocumentId IN :linkedDocIds
                AND IsLatest = TRUE
                AND (
                    Title LIKE '%Retainer%' OR
                    Title LIKE '%Disclaimer%' OR
                    Title LIKE '%Affidavit%' OR
                    Title LIKE '%Mini_%' OR
                    Title LIKE '%HITECH%' OR
                    Title LIKE '%VA%' OR
                    Title LIKE '%Background Verification Report%' OR
                    Title LIKE '%Medical Report%'
                )
            ORDER BY CreatedDate DESC
        ];
        System.debug(' General Content Versions: ' + generalDocs);

        // Get latest IDV content version WITH VersionData for conversion
        List<ContentVersion> latestIdv = [
            SELECT Id, Title, ContentDocumentId, VersionNumber, CreatedDate, VersionData, FileExtension // extra file extension retrieval for V3 check below : For cases when plaid pdf already is there
            FROM ContentVersion
            WHERE
                ContentDocumentId IN :linkedDocIds
                AND IsLatest = TRUE
                AND Title LIKE '%idv_%'
            ORDER BY CreatedDate DESC
            LIMIT 1
        ];
        System.debug(' Latest IDV Content Version: ' + latestIdv);

        matchingContentVersions.addAll(generalDocs);
        
        // Convert IDV image to PDF for EMAIL ONLY
/*
        if (!latestIdv.isEmpty()) {
            ContentVersion pdfVersion = convertImageToPdf(latestIdv[0]);
            matchingContentVersions.add(pdfVersion);
		}
*/
          
        //V2: WORKING
        
/*
		if (!latestIdv.isEmpty()) {
        ContentVersion pdfVersion = convertImageToPdf(latestIdv[0]);
    
        if (pdfVersion != null && pdfVersion.Id != null) {
            matchingContentVersions.add(pdfVersion);
        } else {
            // fallback only if PDF conversion fails
            matchingContentVersions.add(latestIdv[0]);
        }
    }
*/        
             
        //v3: consider case when plaid pdf exists, then check for file extension type
        if (!latestIdv.isEmpty()) {
    ContentVersion idvFile = latestIdv[0];
    String fileExt = idvFile.FileExtension != null ? idvFile.FileExtension.toLowerCase() : '';

    if (fileExt == 'pdf') {
        // Already a PDF – no conversion needed
        System.debug('IDV file is already a PDF, skipping conversion: ' + idvFile.Title);
        matchingContentVersions.add(idvFile);
    } else {
        // Convert image to PDF
        ContentVersion pdfVersion = convertImageToPdf(idvFile);

        if (pdfVersion != null && pdfVersion.Id != null) {
            matchingContentVersions.add(pdfVersion);
        } else {
            // Fallback to image, if conversion fails
            matchingContentVersions.add(idvFile);
        }
    }
}
     
    } else {
        System.debug(' No ContentDocumentLinks found for client: ' + clientId);
    }

    System.debug(' Final matchingContentVersions for EMAIL: ' + matchingContentVersions);
    return matchingContentVersions;
  }

  // PDF conversion methods
  // Updated EmailAttachmentUtil - replace your convertImageToPdf and generatePdfFromHtml methods with these:

private static ContentVersion convertImageToPdf(ContentVersion imageCV) {
    try {
        // Check size before attempting conversion - 12MB limit
        if (imageCV.VersionData.size() > 12000000) { // 12MB limit
            System.debug('Image too large for PDF conversion, returning original');
            return imageCV;
        }
        
        Blob pdfBlob = generatePdfFromContentVersion(imageCV.Id);
        
        // Create new ContentVersion for PDF
        ContentVersion pdfCV = new ContentVersion();
        pdfCV.Title = imageCV.Title.replace('idv_', 'idv_pdf_');
        pdfCV.PathOnClient = pdfCV.Title + '.pdf';
        pdfCV.VersionData = pdfBlob;
        pdfCV.FirstPublishLocationId = null;
        
        insert pdfCV;
        //Debug log for identifying what is being attached
        System.debug('PDF inserted with Id: ' + pdfCV.Id);
            
        return pdfCV;
        
    } catch (Exception e) {
        System.debug('Error converting image to PDF: ' + e.getMessage());
        // Return original image if conversion fails
        return imageCV;
    }
}

private static Blob generatePdfFromContentVersion(Id contentVersionId) {
    PageReference pdfPage = Page.ImageToPdf; // VisualForce page name
    pdfPage.getParameters().put('cvId', contentVersionId);
    
    if (Test.isRunningTest()) {
        return Blob.valueOf('Test PDF Content');
    }
    
    return pdfPage.getContentAsPDF();
}
    
@TestVisible
  private static String getImageType(String fileName) {
      if (fileName.toLowerCase().contains('.png')) return 'png';
      if (fileName.toLowerCase().contains('.jpg') || fileName.toLowerCase().contains('.jpeg')) return 'jpeg';
      return 'jpeg'; // default
  }
 
}