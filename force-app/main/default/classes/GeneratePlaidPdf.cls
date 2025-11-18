public class GeneratePlaidPdf implements Queueable, Database.AllowsCallouts {
  // Instance variables for queueable execution
  private String plaidId;
  private Id recordId;

  // Constructor for queueable job
  public GeneratePlaidPdf(String plaidId, Id recordId) {
    this.plaidId = plaidId;
    this.recordId = recordId;
  }

  /**
   * 1- Get Existing Plaid PDF
   */
  @AuraEnabled
  public static String getExistingPlaidPDF(String plaidId, Id recId) {
    if (String.isEmpty(plaidId) || recId == null) {
      System.debug('Invalid plaidId or recId provided.');
      return null;
    }

    String sobjectName = recId.getSObjectType().getDescribe().getName();
    System.debug('[GeneratePlaidPdf] Currently using sObject type: ' + sobjectName);

    // Query record by ID
    String query =
      'SELECT Id, ContentVersionId__c, Plaid_ID__c, ID_Verification_Status__c, Documentation__c FROM ' +
      sobjectName +
      ' WHERE Id = :recId LIMIT 1';

    List<SObject> records = Database.query(query);
    SObject record = !records.isEmpty() ? records[0] : null;

    // If no record found, nothing to do
    if (record == null) {
      System.debug('No record found with ID: ' + recId);
      return null;
    }

    // Variable to store PDF URL if found
    String returnUrl = null;

    // Check if attachments exist
    List<Attachment> existingAttachments = [
      SELECT Id, IsDeleted, Name
      FROM Attachment
      WHERE ParentId = :recId AND Name LIKE 'idv_%'
      ORDER BY CreatedDate DESC
      LIMIT 1
    ];

    // If attachments exist, use this as the PDF
    if (!existingAttachments.isEmpty()) {
      System.debug('Found existing attachment: ' + existingAttachments[0].Name);
      returnUrl = '/servlet/servlet.FileDownload?file=' + existingAttachments[0].Id;
      return returnUrl;
    }

    // Check for existing ContentVersion
    Id oldVersionId = (Id) record.get('ContentVersionId__c');
    if (oldVersionId != null) {
      try {
        // Try to fetch existing ContentVersion
        ContentVersion contentV = [
          SELECT Id, ContentDocumentId
          FROM ContentVersion
          WHERE Id = :oldVersionId
          LIMIT 1
        ];

        // Check for existing ContentDistribution
        List<ContentDistribution> existingDistributions = [
          SELECT Id, DistributionPublicUrl
          FROM ContentDistribution
          WHERE ContentVersionId = :oldVersionId
          LIMIT 1
        ];

        if (
          !existingDistributions.isEmpty() && existingDistributions[0].DistributionPublicUrl != null
        ) {
          System.debug('Found existing ContentDistribution: ' + existingDistributions[0].Id);
          returnUrl = existingDistributions[0].DistributionPublicUrl;
          return returnUrl;
        }
      } catch (Exception e) {
        // return 'No File found';
        System.debug('ContentVersion not found or invalid: ' + e.getMessage());
      }
    }

    // Get verification status
    String verificationStatus = (String) record.get('ID_Verification_Status__c');
    String documentationStatus = (String) record.get('Documentation__c');

    // Only proceed if status is appropriate - FIX: use AND (&&) not OR (||)
    if (
      !((verificationStatus == 'success' || verificationStatus == 'manually_approved') &&
      (documentationStatus == 'success' ||
      documentationStatus == 'manually_approved'))
    ) {
      System.debug('PDF generation blocked: Status not approved.');
      System.debug('No PDF will be pulled yet');
      return 'PDF_GENERATION_BLOCKED';
    }

    // If we reach here, no PDF was found, generate a new one
    return genNewPdf(recId, plaidId);
  }

  /**
   * 2- Generate the Plaid PDF if needed and allowed by status
   */
  public static String genNewPdf(Id recId, String plaidId) {
    String sobjectName = recId.getSObjectType().getDescribe().getName();

    // Query record for status check
    String query =
      'SELECT ID_Verification_Status__c, Documentation__c FROM ' +
      sobjectName +
      ' WHERE Id = :recId LIMIT 1';
    List<SObject> records = Database.query(query);
    SObject record = !records.isEmpty() ? records[0] : null;

    if (record == null) {
      System.debug('No record found with ID: ' + recId);
      return null;
    }

    // If we reach here, we need to generate a new PDF
    System.debug('Enqueuing job to generate PDF for Plaid ID: ' + plaidId);
    System.enqueueJob(new GeneratePlaidPdf(plaidId, recId));

    // Return placeholder response - client will need to refresh
    return 'PDF_PROCESSING';
  }

  // Queueable execute method that processes the PDF
  public void execute(QueueableContext context) {
    System.debug('Starting PDF generation for Plaid ID: ' + plaidId);

    String sobjectName = recordId.getSObjectType().getDescribe().getName();
    String endpoint =
      'https://api.expressmarketinginc.com/pdf_demo_plaid/?ID=' +
      EncodingUtil.urlEncode(plaidId, 'UTF-8');

    Http http = new Http();
    HttpRequest request = new HttpRequest();
    request.setEndpoint(endpoint);
    request.setMethod('GET');
    request.setHeader('Authorization', 'tll%testAlejandroMichael');
    request.setTimeout(120000); // 2 minute timeout

    try {
      HttpResponse response = http.send(request);
      if (response.getStatusCode() != 200) {
        System.debug('PDF Fetch Failed: ' + response.getStatus());
        return;
      }

      Blob pdfBlob = response.getBodyAsBlob();
      String filename = plaidId + '_' + String.valueOf(System.currentTimeMillis()) + '.pdf';

      // Check if the record exists
      String query =
        'SELECT Id, ContentVersionId__c FROM ' +
        sobjectName +
        ' WHERE Id = :recordId LIMIT 1';
      List<SObject> records = Database.query(query);
      SObject record = !records.isEmpty() ? records[0] : null;

      if (record == null) {
        System.debug('Record not found: ' + recordId);
        return;
      }

      // Delete existing PDFs before creating new ones
      deleteExistingPdfFiles(recordId);

      // Create ContentVersion
      ContentVersion contentV = new ContentVersion();
      contentV.Title = filename;
      contentV.PathOnClient = filename;
      contentV.VersionData = pdfBlob;
      contentV.Origin = 'C';
      contentV.SharingPrivacy = 'N';
      insert contentV;

      // Retrieve ContentDocumentId
      contentV = [SELECT Id, ContentDocumentId FROM ContentVersion WHERE Id = :contentV.Id];

      // Link ContentDocument to the record
      ContentDocumentLink cdl = new ContentDocumentLink();
      cdl.LinkedEntityId = record.Id;
      cdl.ContentDocumentId = contentV.ContentDocumentId;
      cdl.ShareType = 'V';
      cdl.Visibility = 'AllUsers';
      insert cdl;

      // Update record with ContentVersion ID
      record.put('ContentVersionId__c', contentV.Id);
      update record;

      // Create ContentDistribution for viewing
      ContentDistribution contentD = new ContentDistribution();
      contentD.Name = filename;
      contentD.ContentVersionId = contentV.Id;
      contentD.PreferencesAllowViewInBrowser = true;
      contentD.PreferencesLinkLatestVersion = true;
      contentD.PreferencesNotifyOnVisit = false;
      contentD.PreferencesPasswordRequired = false;
      contentD.PreferencesAllowOriginalDownload = true;
      insert contentD;

      System.debug('PDF processed successfully. ContentVersion ID: ' + contentV.Id);
    } catch (Exception e) {
      System.debug('Error processing PDF: ' + e.getMessage() + ' - ' + e.getStackTraceString());
    }
  }

  // Helper method to delete existing PDF files
  private static void deleteExistingPdfFiles(Id recordId) {
    try {
      // Delete ContentVersions and related files
      List<ContentDocumentLink> links = [
        SELECT ContentDocumentId
        FROM ContentDocumentLink
        WHERE LinkedEntityId = :recordId
      ];

      Set<Id> contentDocumentIds = new Set<Id>();
      for (ContentDocumentLink link : links) {
        contentDocumentIds.add(link.ContentDocumentId);
      }

      if (!contentDocumentIds.isEmpty()) {
        List<ContentDocument> documentsToDelete = [
          SELECT Id
          FROM ContentDocument
          WHERE Id IN :contentDocumentIds AND Title LIKE 'idv_%'
        ];
        delete documentsToDelete;
      }

      // Delete Attachments
      List<Attachment> attachmentsToDelete = [
        SELECT Id
        FROM Attachment
        WHERE ParentId = :recordId AND Name LIKE 'idv_%'
      ];
      delete attachmentsToDelete;
    } catch (Exception e) {
      System.debug('Error deleting existing PDFs: ' + e.getMessage());
    }
  }
}

// public class GeneratePlaidPdf implements Queueable, Database.AllowsCallouts {
//     // Instance variables for queueable execution
//     private String plaidId;
//     private Id recordId;

//     // Constructor for queueable job
//     public GeneratePlaidPdf(String plaidId, Id recordId) {
//       this.plaidId = plaidId;
//       this.recordId = recordId;
//     }

//     public static String getExistingPlaidPDF(String plaidId, Id recId) {
//       return getExistingPlaidPDF(plaidId, recId, false);
//     }

//     @AuraEnabled
//     public static String getExistingPlaidPDF(String plaidId, Id recId, Boolean forceGenerate) {
//       if (String.isEmpty(plaidId) || recId == null) {
//         System.debug('Invalid plaidId or recId provided.');
//         return null;
//       }

//       String sobjectName = recId.getSObjectType().getDescribe().getName();
//       System.debug('Currently using sObject type: ' + sobjectName);

//       // Check if record exists
//       SObject record;
//       if (sobjectName == 'Lead') {
//         System.debug('Checking for Lead for existing Plaid PDF.');
//         List<Lead> prospects = [
//           SELECT Id, ContentVersionId__c
//           FROM Lead
//           WHERE Plaid_ID__c = :plaidId
//           LIMIT 1
//         ];
//         if (!prospects.isEmpty()) {
//           record = prospects[0];
//         }
//       } else if (sobjectName == 'Client__c') {
//         System.debug('Checking for Client__c for existing Plaid PDF.');
//         List<Client__c> clients = [
//           SELECT Id, ContentVersionId__c
//           FROM Client__c
//           WHERE Plaid_ID__c = :plaidId
//           LIMIT 1
//         ];
//         if (!clients.isEmpty()) {
//           record = clients[0];
//         }
//       }

//       // If no record found, nothing to do
//       if (record == null) {
//         System.debug('No record found with Plaid ID: ' + plaidId);
//         return null;
//       }

//       Boolean shouldClearContentVersionId = true; // Default to clearing unless we find valid content
//       String returnUrl = null;

//       if (forceGenerate != true) {
//         // Check if attachments exist
//         List<Attachment> existingAttachments = [
//           SELECT Id, IsDeleted,Name
//           FROM Attachment
//           WHERE ParentId = :recId AND Name LIKE 'idv_%'
//           ORDER BY CreatedDate DESC
//           LIMIT 1
//         ];

//         // If attachments exist, use this as the PDF
//         if (!existingAttachments.isEmpty()) {
//           System.debug('Found plaid pdf is an attachment.');
//           System.debug('Found existing attachment: ' + existingAttachments[0].Name);

//           // Update record with attachment ID
//           record.put('ContentVersionId__c', existingAttachments[0].Id);
//           shouldClearContentVersionId = false; // Don't clear since we found an attachment
//           returnUrl = '/servlet/servlet.FileDownload?file=' + existingAttachments[0].Id;
//         } else {
//           // Check for existing ContentVersion
//           Id oldVersionId = (Id) record.get('ContentVersionId__c');
//           if (oldVersionId != null) {
//             System.debug('Attempting check for existing ContentVersion: ' + oldVersionId);
//             try {
//               // Try to fetch existing ContentVersion
//               ContentVersion contentV = [
//                 SELECT Id, ContentDocumentId
//                 FROM ContentVersion
//                 WHERE Id = :oldVersionId
//                 LIMIT 1
//               ];

//               // Check for existing ContentDistribution
//               List<ContentDistribution> existingDistributions = [
//                 SELECT Id, DistributionPublicUrl
//                 FROM ContentDistribution
//                 WHERE ContentVersionId = :oldVersionId
//                 LIMIT 1
//               ];

//               if (!existingDistributions.isEmpty()) {
//                 System.debug('Found existing ContentDistribution: ' + existingDistributions[0].Id);
//                 shouldClearContentVersionId = false; // Don't clear since we found valid content
//                 returnUrl = existingDistributions[0].DistributionPublicUrl;
//               } else {
//                 System.debug('ContentVersion exists but has no ContentDistribution');
//                 // ContentVersion exists but has no distribution - we'll clear and create a new one
//               }
//             } catch (Exception e) {
//               // ContentVersion not found or invalid
//               System.debug('ContentVersion not found or invalid: ' + e.getMessage());
//             }
//           }
//         }

//         // Clear ContentVersionId if needed
//         if (shouldClearContentVersionId) {
//           System.debug('Clearing ContentVersionId__c as no valid content was found');
//           record.put('ContentVersionId__c', null);
//         }

//         // Save the record updates
//         update record;
//         record = Database.query('SELECT Id, ContentVersionId__c FROM ' + sobjectName + ' WHERE Id = :recId');

//         // If we have a URL, return it now
//         if (returnUrl != null) {
//           return returnUrl;
//         }
//       } else {
//         System.debug('Force generate flag is true, skipping existing PDF check');
//         record.put('ContentVersionId__c', null);
//       }

//       // If we reach here, we need to generate a new PDF
//       System.debug(
//         'No existing PDF found for Plaid ID: ' + plaidId + '. Enqueuing job to generate PDF.'
//       );
//       System.enqueueJob(new GeneratePlaidPdf(plaidId, recId));

//       // Return placeholder response - client will need to refresh
//       return 'PDF_PROCESSING';
//     }

//     // Queueable execute method that processes the PDF
//     // by default, will create a ContentVersion no more attachments
//     public void execute(QueueableContext context) {
//       System.debug('Starting PDF generation for Plaid ID: ' + plaidId);

//       String sobjectName = recordId.getSObjectType().getDescribe().getName();
//       String endpoint =
//         'https://api.expressmarketinginc.com/pdf_demo_plaid/?ID=' +
//         EncodingUtil.urlEncode(plaidId, 'UTF-8');

//       Http http = new Http();
//       HttpRequest request = new HttpRequest();
//       request.setEndpoint(endpoint);
//       request.setMethod('GET');
//       request.setHeader('Authorization', 'tll%testAlejandroMichael');
//       request.setTimeout(120000); // 2 minute timeout

//       try {
//         HttpResponse response = http.send(request);
//         if (response.getStatusCode() != 200) {
//           System.debug('PDF Fetch Failed: ' + response.getStatus());
//           return;
//         }

//         Blob pdfBlob = response.getBodyAsBlob();
//         String filename = plaidId + '_' + String.valueOf(System.currentTimeMillis()) + '.pdf';

//         // check if plaidId Exists in Lead or Client__c
//         // Check if the record exists
//         String query =
//           'SELECT Id, ContentVersionId__c FROM ' +
//           sobjectName +
//           ' WHERE Id = :recordId LIMIT 1';
//         List<SObject> records = Database.query(query);
//         SObject record = !records.isEmpty() ? records[0] : null;

//         System.debug('Found: SOBJECT: ' + sobjectName + ', Record ID: ' + recordId);

//         if (record == null) {
//           System.debug('Record not found: ' + recordId);
//         }

//         if (record != null) {
//           // Create ContentVersion
//           ContentVersion contentV = new ContentVersion();
//           contentV.Title = filename;
//           contentV.PathOnClient = filename;
//           contentV.VersionData = pdfBlob;
//           contentV.Origin = 'C';
//           contentV.SharingPrivacy = 'N';
//           insert contentV;

//           // Retrieve ContentDocumentId
//           contentV = [SELECT Id, ContentDocumentId FROM ContentVersion WHERE Id = :contentV.Id];

//            // Link ContentDocument to the record
//           ContentDocumentLink cdl = new ContentDocumentLink();
//           cdl.LinkedEntityId = record.Id;
//           cdl.ContentDocumentId = contentV.ContentDocumentId;
//           cdl.ShareType = 'V';
//           cdl.Visibility = 'AllUsers';
//           insert cdl;

//           // Update record with ContentVersion ID
//           record.put('ContentVersionId__c', contentV.Id);
//           System.debug('Updating record with new ContentV.Id');
//           update record;

//           // // Query for ContentDocumentId
//           // Id contentDocId = [
//           //   SELECT ContentDocumentId
//           //   FROM ContentVersion
//           //   WHERE Id = :contentV.Id
//           // ]
//           // .ContentDocumentId;

//           // // Create ContentDocumentLink
//           // ContentDocumentLink cdl = new ContentDocumentLink();
//           // cdl.LinkedEntityId = record.Id;
//           // cdl.ContentDocumentId = contentDocId;
//           // cdl.ShareType = 'V';
//           // cdl.Visibility = 'AllUsers';
//           // insert cdl;

//           // // Update record with ContentVersion ID
//           // System.debug('Updating record with new ContentV.Id');
//           // record.put('ContentVersionId__c', contentV.Id);
//           // update record;

//           // Create ContentDistribution for viewing
//           ContentDistribution contentD = new ContentDistribution();
//           contentD.Name = filename;
//           contentD.ContentVersionId = contentV.Id;
//           contentD.PreferencesAllowViewInBrowser = true;
//           contentD.PreferencesLinkLatestVersion = true;
//           contentD.PreferencesNotifyOnVisit = false;
//           contentD.PreferencesPasswordRequired = false;
//           contentD.PreferencesAllowOriginalDownload = true;
//           insert contentD;

//           System.debug('PDF processed successfully. ContentVersion ID: ' + contentV.Id);
//         }
//       } catch (Exception e) {
//         System.debug('Error processing PDF: ' + e.getMessage() + ' - ' + e.getStackTraceString());
//       }
//     }
//   }