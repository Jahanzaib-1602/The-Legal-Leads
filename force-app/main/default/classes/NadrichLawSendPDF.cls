public class NadrichLawSendPDF implements Queueable, Database.AllowsCallouts {
  // Add this inner class for Flow parameters
  public class FlowInputParams {
    @InvocableVariable(required=true label='Client Record ID')
    public Id clientId;

    @InvocableVariable(required=true label='Client Opportunity ID')
    public String clientOpportunityId;
  }

  private final Id recordId;
  private final String clientOpportunityId;

  public NadrichLawSendPDF(Id recordId, String clientOpportunityId) {
    this.recordId = recordId;
    this.clientOpportunityId = clientOpportunityId;
  }

  public void execute(QueueableContext context) {
    sendPDF(recordId, clientOpportunityId);
  }

  /**
   * Invocable method that can be called from Flow
   * @param paramsList List of input parameters from Flow
   */
  @InvocableMethod(label='SEND PDF TO NLC' description='Sends client PDF to Nadrich Law API')
  public static void sendPDFFromFlow(List<FlowInputParams> paramsList) {
    // Process all input parameters from Flow
    for (FlowInputParams params : paramsList) {
      // Only enqueue if we're not already in a batch or future context
      if (!System.isBatch() && !System.isFuture()) {
        // Enqueue the job to run asynchronously
        System.enqueueJob(new NadrichLawSendPDF(params.clientId, params.clientOpportunityId));
      } else {
        // If we're already in an async context, call directly (not recommended but handles the edge case)
        sendPDF(params.clientId, params.clientOpportunityId);
      }
    }
  }

  /**
   * This method will push the PDF to the Nadrich Law API
   * It requires the record ID and the clientOpportunityId to associate the PDF with the correct record
   *
   * @param recordId - the record ID from salesforce record
   * @param clientOpportunityId - the client reference ID for Nadrich Law
   */
  public static void sendPDF(Id recordId, String clientOpportunityId) {
    // Configure API endpoint and authentication
    String endpoint = 'https://personalinjurylawcal.leaddocket.com/opportunities/uploadfiles';
    // String endpoint = 'https://616f-47-181-157-137.ngrok-free.app/test-upload'; // FOR TESTING
    String token = '7afc93ac'; // Replace with actual token
    String opportunityId = clientOpportunityId;
    String createdBy = 'The Legal Leads';

    String fileName;
    Blob pdfBlob;

    if (recordId == null || String.isEmpty(clientOpportunityId)) {
      System.debug(
        'Missing Client Record ID: ' +
          recordId +
          ' or Missing Client Reference ID: ' +
          clientOpportunityId
      );
      return;
    }

    // Pull records from salesforce
    List<Client__c> clientRecords = [
      SELECT Id, PDF_Delivered__c
      FROM Client__c
      WHERE Id = :recordId
    ];

    if (clientRecords.isEmpty()) {
      System.debug('No client record found with ID: ' + recordId);
      return;
    }

    // Get files - Get list of content documents and attachments
    List<ContentDocument> contentDocuments = checkForDocumentLink(clientRecords[0].Id);
    List<Attachment> attachments = checkForAttachment(clientRecords[0].Id);

    // check if attachment or content document exists
    Boolean hasAttachment = !attachments.isEmpty();
    Boolean hasContentDocument = !contentDocuments.isEmpty();

    if (!hasAttachment && !hasContentDocument) {
      System.debug('No PDF Files found for this client record.');
      return;
    }

    // populate this map wit the files we have in our client record
    Map<String, Blob> filesToSend = new Map<String, Blob>();

    // Process appropriate file type
    for (ContentDocument doc : contentDocuments) {
      System.debug('Preparing to check ContentDocument');
      fileName = doc.Title + '_' + String.valueOf(System.currentTimeMillis()) + '.pdf';
      pdfBlob = [SELECT VersionData FROM ContentVersion WHERE Id = :doc.LatestPublishedVersionId]
      .VersionData;
      System.debug('Name of File(ContentDocument): ' + fileName);
      System.debug('ContentDocument: ' + doc.Title);
      filesToSend.put(fileName, pdfBlob);
    }
    for (Attachment att : attachments) {
      System.debug('Preparing to check Attachments');
      fileName = att.Name;
      pdfBlob = att.Body;
      System.debug('Name of File(Attachment): ' + fileName);
      System.debug('Attachment: ' + att.Name);
      filesToSend.put(fileName, pdfBlob);
    }

    // Send all files in a single request
    if (!filesToSend.isEmpty()) {
      System.debug('Sending files to API: ' + filesToSend);
      makeApiRequest(endpoint, clientOpportunityId, token, filesToSend);
      clientRecords[0].PDF_Delivered__c = true;
      update clientRecords;
    }
  }

  /**
   * Sends one PDF file to LeadDocket (multipart/form-data, field name = Files)
   */
  public static void makeApiRequest(
    String endpoint,
    String clientOpportunityId,
    String token,
    Map<String, Blob> filesToSend
  ) {
    /* ----- 0.  Safety check: file must be ≤ 6 MB (Salesforce callout limit) ---- */
    if (filesToSend == null || filesToSend.isEmpty()) {
      System.debug('Empty PDF blob – aborting callout');
      return;
    }

    /* ----- 1.  Build endpoint with encoded values only ----- */
    String fullEndpoint =
      endpoint +
      '?opportunityId=' +
      EncodingUtil.urlEncode(clientOpportunityId, 'UTF-8') +
      '&apikey=' +
      token +
      '&CreatedBy=' +
      EncodingUtil.urlEncode('The Legal Leads', 'UTF-8');
    // String fullEndpoint = endpoint; // FOR TESTING

    /* ----- 2.  Prepare boundary & headers ----- */
    String boundary = '----SalesforceFormBoundary' + System.currentTimeMillis();
    String CRLF = '\r\n';

    String footerStr =
      CRLF + // closes the PDF bytes line
      '--' +
      boundary +
      '--' +
      CRLF; // final boundary  + CRLF

    // List of files to send
    List<Blob> blobParts = new List<Blob>();

    for (String fileName : filesToSend.keySet()) {
      Blob fileBlob = filesToSend.get(fileName);

      if (fileBlob == null || fileBlob.size() == 0) {
        System.debug('Skipping empty file: ' + fileName);
        continue;
      }

      // Create part header for this file
      String partHeader =
        '--' +
        boundary +
        CRLF +
        'Content-Disposition: form-data; name="Files"; filename="' +
        fileName +
        '"' +
        CRLF +
        'Content-Type: application/pdf' +
        CRLF +
        CRLF;

      // Add to parts list
      blobParts.add(Blob.valueOf(partHeader));
      blobParts.add(fileBlob);
      blobParts.add(Blob.valueOf(CRLF));
    }

    // Add closing boundary
    blobParts.add(Blob.valueOf(footerStr));

    /* ----- 3.  Combine all parts into a single blob ----- */
    String combinedDataAsHex = '';
    for (Blob part : blobParts) {
      combinedDataAsHex += EncodingUtil.convertToHex(part);
    }

    Blob combinedDataAsBlob = EncodingUtil.convertFromHex(combinedDataAsHex);

    // Send HTTP request
    HttpRequest req = new HttpRequest();
    req.setEndpoint(fullEndpoint);
    req.setMethod('POST');
    req.setHeader('Content-Type', 'multipart/form-data; boundary=' + boundary);
    req.setHeader('Content-Length', String.valueOf(combinedDataAsBlob.size()));
    req.setBodyAsBlob(combinedDataAsBlob);
    req.setTimeout(120000);

    /* ----- 4.  Callout and logging ----- */
    HttpResponse res;
    List<Api_Log__c> logs = new List<Api_Log__c>();

    try {
      res = new Http().send(req);

      String responseBody = res.getBody();
      Integer maxLength = 10000; // Safe limit for Long Text Area fields
      if (responseBody != null && responseBody.length() > maxLength) {
        responseBody = responseBody.substring(0, maxLength) + ' [TRUNCATED]';
      }

      logs.add(
        new Api_Log__c(
          Endpoint__c = fullEndpoint,
          Method_Type__c = 'POST',
          Response_Code__c = String.valueOf(res.getStatusCode()),
          Response_Body__c = responseBody
        )
      );

      System.debug('LeadDocket upload → status ' + res.getStatusCode());
    } catch (Exception e) {
      logs.add(
        new Api_Log__c(
          Endpoint__c = fullEndpoint,
          Method_Type__c = 'POST',
          Response_Code__c = 'Exception',
          Response_Body__c = e.getMessage()
        )
      );
      System.debug('Callout exception: ' + e.getMessage());
    }

    if (!logs.isEmpty())
      insert logs;
  }

  /**
   * Helper method to get the latest ContentDocument
   *
   * @param clientId - the client record ID
   * @return the latest ContentDocument that matches criteria
   */
  public static List<ContentDocument> checkForDocumentLink(Id clientId) {
    List<ContentDocument> matchingDocuments = new List<ContentDocument>();
    List<ContentDocumentLink> contentDocumentLinks = [
      SELECT ContentDocumentId
      FROM ContentDocumentLink
      WHERE LinkedEntityId = :clientId
    ];

    if (!contentDocumentLinks.isEmpty()) {
      Set<Id> contentDocumentIds = new Set<Id>();
      for (ContentDocumentLink link : contentDocumentLinks) {
        contentDocumentIds.add(link.ContentDocumentId);
      }
      List<ContentDocument> contentDocuments = [
        SELECT Id, Title, LatestPublishedVersionId
        FROM ContentDocument
        WHERE
          Id IN :contentDocumentIds
          AND (Title LIKE 'idv_%'
          OR Title LIKE '%Disclaimer%'
          OR Title LIKE '%Retainer%')
        ORDER BY CreatedDate DESC
      ];

      if (!contentDocuments.isEmpty()) {
        matchingDocuments = contentDocuments;
      }
    }

    return matchingDocuments;
  }

  /**
   * Helper method to get the latest Attachment
   *
   * @param clientId - the client record ID
   * @return the latest Attachment that matches criteria
   */
  public static List<Attachment> checkForAttachment(Id clientId) {
    List<Attachment> matchingAttachments = new List<Attachment>();

    List<Attachment> attachments = [
      SELECT Id, Name, Body
      FROM Attachment
      WHERE
        ParentId = :clientId
        AND (Name LIKE 'idv_%'
        OR Name LIKE '%Disclaimer%'
        OR Name LIKE '%Retainer%')
      ORDER BY CreatedDate DESC
    ];

    if (!attachments.isEmpty()) {
      matchingAttachments = attachments;
    }

    return matchingAttachments;
  }

  /**
   * FOR TESTING PURPOSES ONLY use anonymouse console to call
   * Converts a ContentVersion starting with 'idv_' to an Attachment on the same record
   *
   * @param clientId The Id of the client record
   * @return The Id of the created Attachment, or null if no matching document was found
   */
  // public static Id convertContentVersionToAttachment(Id clientId) {
  //   // First find ContentDocumentLinks for this client
  //   List<ContentDocumentLink> links = [
  //     SELECT ContentDocumentId
  //     FROM ContentDocumentLink
  //     WHERE LinkedEntityId = :clientId
  //   ];

  //   if (links.isEmpty()) {
  //     System.debug('No ContentDocumentLinks found for client: ' + clientId);
  //     return null;
  //   }

  //   // Get all the document IDs
  //   Set<Id> docIds = new Set<Id>();
  //   for (ContentDocumentLink link : links) {
  //     docIds.add(link.ContentDocumentId);
  //   }

  //   // Find a document with 'idv_' in the title
  //   List<ContentDocument> docs = [
  //     SELECT Id, Title, LatestPublishedVersionId
  //     FROM ContentDocument
  //     WHERE Id IN :docIds AND Title LIKE 'idv_%'
  //     ORDER BY CreatedDate DESC
  //     LIMIT 1
  //   ];

  //   if (docs.isEmpty()) {
  //     System.debug('No "idv_" documents found for client: ' + clientId);
  //     return null;
  //   }

  //   // Get the content version data
  //   ContentVersion cv = [
  //     SELECT VersionData, Title, FileExtension
  //     FROM ContentVersion
  //     WHERE Id = :docs[0].LatestPublishedVersionId
  //   ];

  //   // Create an attachment with the same data
  //   Attachment att = new Attachment();
  //   att.ParentId = clientId;
  //   att.Name = cv.Title + '.' + cv.FileExtension;
  //   att.Body = cv.VersionData;
  //   att.ContentType = 'application/pdf';

  //   insert att;
  //   System.debug('Created attachment: ' + att.Id + ' from ContentVersion');

  //   return att.Id;
  // }
}