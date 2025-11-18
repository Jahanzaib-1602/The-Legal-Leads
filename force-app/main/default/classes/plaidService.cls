/**
 * @File Name: plaidService.cls
 * @Description: Adding logic to save plaid ID birth date
 * @author: Alejandro Bernal
 * @modified By: Alejandro Bernal
 * @modification: 3
 * @Last Modified On: August 21, 2025
 * @Modification Log: Should pull the birth date from ID Extracted data.
 *==============================================================================
 * Ver |   Date   |      Author      |  Version
 *==============================================================================
 * 1.1 | 08/21/25 | Alejandro Bernal |  1.1 Version
 **/
public with sharing class plaidService {
  @TestVisible
  public static GeneratePlaidPdfInterface pdfGenerator;

  @AuraEnabled(cacheable=true)
  public static recordWrapper getRecordData(Id recId) {
    try {
      // 1- Get the Object Type of the Record
      String sobjectName = recId.getSObjectType().getDescribe().getName();
      System.debug('sobjectName: ' + sobjectName);
      List<recordWrapper> wrapperList = new List<recordWrapper>();

      // // check if attachments exist
      // List<Attachment> attachments = [
      //   SELECT Id, Name
      //   FROM Attachment
      //   WHERE ParentId = :recId AND Name LIKE 'idv_%'
      //   ORDER BY CreatedDate DESC
      //   LIMIT 1
      // ];

      if (sobjectName == 'Lead') {
        List<Lead> leadList = [
          SELECT
            Id,
            Plaid_ID__c,
            KYC__c,
            Documentation__c,
            Selfie__c,
            Watchlist_Screening__c,
            Risk__c,
            Plaid_Step_Reason__c,
            ID_Verification_Status__c,
            ContentVersionId__c,
            Plaid_Verification_Step__c,
            Social_Security__c,
            PlaidCustomerReference__c,
            plaid_birthdate__c
          FROM Lead
          WHERE Id = :recId
          LIMIT 1
        ];

        // // check for ContentDistribution exists
        // List<ContentDistribution> distributions = new List<ContentDistribution>();
        // if (attachments.isEmpty() && leadList[0].ContentVersionId__c != null) {
        //   System.debug('No attachments found');

        //   // First check if the ID is from a ContentVersion
        //   String idPrefix = ((String) leadList[0].ContentVersionId__c).substring(0, 3);

        //   // '068' is the prefix for ContentVersion
        //   if (idPrefix == '068') {
        //     distributions = [
        //       SELECT Id, DistributionPublicUrl
        //       FROM ContentDistribution
        //       WHERE ContentVersionId = :leadList[0].ContentVersionId__c
        //       LIMIT 1
        //     ];
        //   }

        //   System.debug('[LEAD] Distributions found: ' + distributions);
        // }

        for (Lead lead : leadList) {
          recordWrapper wrapper = new recordWrapper();
          wrapper.Id = lead.Id;
          wrapper.Plaid_ID = lead.Plaid_ID__c;
          wrapper.KYC = lead.KYC__c;
          wrapper.Documentation = lead.Documentation__c;
          wrapper.Selfie = lead.Selfie__c;
          wrapper.Watchlist_Screening = lead.Watchlist_Screening__c;
          wrapper.Risk = lead.Risk__c;
          wrapper.Plaid_Step_Reason = lead.Plaid_Step_Reason__c;
          wrapper.ID_Verification_Status = lead.ID_Verification_Status__c;
          wrapper.ContentVersionId = lead.ContentVersionId__c;
          wrapper.Plaid_Verification_Step = lead.Plaid_Verification_Step__c;
          wrapper.Social_Security = lead.Social_Security__c;
          wrapper.PlaidCustomerReference = lead.PlaidCustomerReference__c;
          wrapper.PlaidBirthDate = lead.plaid_birthdate__c;

          // decide which one we should use on prospect record
          String existingPdfUrl = (pdfGenerator != null)
            ? pdfGenerator.getExistingPlaidPDF(lead.Plaid_ID__c, recId)
            : GeneratePlaidPdf.getExistingPlaidPDF(lead.Plaid_ID__c, recId);

          if (existingPdfUrl == null) {
            // No PDF Found
            System.debug('No existing PDF found for Lead ID: ' + lead.Id);
          } else if (existingPdfUrl != null && existingPdfUrl != '') {
            // PDF Found
            wrapper.AttachmentLink = existingPdfUrl;
            System.debug('Using existing PDF link: ' + wrapper.AttachmentLink);
          } else {
            // No PDF found, clear the link
            // we may need to regenerate the PDF
            wrapper.ContentVersionId = null; // Clear ContentVersionId if no attachment
            System.debug('Cleared ContentVersionId in Lead record: ' + lead.Id);
            wrapper.AttachmentLink = null;
            System.debug('No PDF found for Lead ID: ' + lead.Id + ', clearing AttachmentLink.');
          }

          // Use Attachment link if available, otherwise use ContentDistribution
          // if (!attachments.isEmpty()) {
          //   wrapper.AttachmentLink = '/servlet/servlet.FileDownload?file=' + attachments[0].Id;
          //   System.debug('Using [LEAD-Attachments] Attachment link: ' + wrapper.AttachmentLink);
          // } // If no direct attachments but ContentVersionId__c is an Attachment ID
          // else if (
          //   lead.ContentVersionId__c != null && !isContentVersionId(lead.ContentVersionId__c)
          // ) {
          //   wrapper.AttachmentLink =
          //     '/servlet/servlet.FileDownload?file=' + lead.ContentVersionId__c;
          //   System.debug(
          //     'Using [LEAD-Attachments] from ContentVersionId__c: ' + wrapper.AttachmentLink
          //   );
          // } else if (distributions.size() > 0) {
          //   wrapper.AttachmentLink = distributions[0].DistributionPublicUrl;
          //   System.debug(
          //     'Using [LEAD-ContentDistribution] Attachment link: ' + wrapper.AttachmentLink
          //   );
          // } else {
          //   // clear since none is found start from scratch
          //   System.debug('No attachments or ContentDistribution found for Lead.');
          //   wrapper.AttachmentLink = null;
          //   wrapper.ContentVersionId = null; // Clear ContentVersionId if no attachment
          //   System.debug('Cleared ContentVersionId in Lead record: ' + lead.Id);
          // }

          wrapperList.add(wrapper);
        }
      } else if (sobjectName == 'Client__c') {
        List<Client__c> clientList = [
          SELECT
            Id,
            Plaid_ID__c,
            KYC__c,
            Documentation__c,
            Selfie__c,
            Watchlist_Screening__c,
            Plaid_Step_Reason__c,
            Risk__c,
            ID_Verification_Status__c,
            ContentVersionId__c,
            Plaid_Verification_Step__c,
            Social_Security__c,
            PlaidCustomerReference__c
          FROM Client__c
          WHERE Id = :recId
          LIMIT 1
        ];
        // Only query ContentDistribution if no attachments exist
        // List<ContentDistribution> distributions = new List<ContentDistribution>();
        // if (attachments.isEmpty() && clientList[0].ContentVersionId__c != null) {
        //   // First check if the ID is from a ContentVersion
        //   String idPrefix = ((String) clientList[0].ContentVersionId__c).substring(0, 3);

        //   // '068' is the prefix for ContentVersion
        //   if (idPrefix == '068') {
        //     distributions = [
        //       SELECT Id, DistributionPublicUrl
        //       FROM ContentDistribution
        //       WHERE ContentVersionId = :clientList[0].ContentVersionId__c
        //       LIMIT 1
        //     ];
        //   }
        // }
        // System.debug('[CLIENT] Distribution: ' + distributions);

        // List<recordWrapper> wrapperList = new List<recordWrapper>();
        for (Client__c client : clientList) {
          recordWrapper wrapper = new recordWrapper();
          wrapper.Id = client.Id;
          wrapper.Plaid_ID = client.Plaid_ID__c;
          wrapper.KYC = client.KYC__c;
          wrapper.Documentation = client.Documentation__c;
          wrapper.Selfie = client.Selfie__c;
          wrapper.Watchlist_Screening = client.Watchlist_Screening__c;
          wrapper.Risk = client.Risk__c;
          wrapper.Plaid_Step_Reason = client.Plaid_Step_Reason__c;
          wrapper.ID_Verification_Status = client.ID_Verification_Status__c;
          wrapper.ContentVersionId = client.ContentVersionId__c;
          wrapper.Plaid_Verification_Step = client.Plaid_Verification_Step__c;
          wrapper.Social_Security = client.Social_Security__c;
          wrapper.PlaidCustomerReference = client.PlaidCustomerReference__c;

          // decide which one we should use on prospect record
          String existingPdfUrl = (pdfGenerator != null)
            ? pdfGenerator.getExistingPlaidPDF(client.Plaid_ID__c, recId)
            : GeneratePlaidPdf.getExistingPlaidPDF(client.Plaid_ID__c, recId);

          if (existingPdfUrl == null) {
            // No PDF Found
            System.debug('No existing PDF found for Client ID: ' + client.Id);
          } else if (existingPdfUrl != null && existingPdfUrl != '') {
            // PDF Found
            wrapper.AttachmentLink = existingPdfUrl;
            System.debug('Using existing PDF link: ' + wrapper.AttachmentLink);
          } else {
            // No PDF found, clear the link
            // we may need to regenerate the PDF
            wrapper.ContentVersionId = null; // Clear ContentVersionId if no attachment
            System.debug('Cleared ContentVersionId in Client record: ' + client.Id);
            wrapper.AttachmentLink = null;
            System.debug('No PDF found for Client ID: ' + client.Id + ', clearing AttachmentLink.');
          }

          // Use Attachment link if available, otherwise use ContentDistribution
          // if (!attachments.isEmpty()) {
          //   wrapper.AttachmentLink = '/servlet/servlet.FileDownload?file=' + attachments[0].Id;
          //   System.debug('Using [CLIENT-Attachments] Attachment link: ' + wrapper.AttachmentLink);
          // } else if (
          //   client.ContentVersionId__c != null && !isContentVersionId(client.ContentVersionId__c)
          // ) {
          //   wrapper.AttachmentLink =
          //     '/servlet/servlet.FileDownload?file=' + client.ContentVersionId__c;
          //   System.debug(
          //     'Using [LEAD-Attachments] from ContentVersionId__c: ' + wrapper.AttachmentLink
          //   );
          // } else if (distributions.size() > 0) {
          //   wrapper.AttachmentLink = distributions[0].DistributionPublicUrl;
          //   System.debug(
          //     'Using [CLIENT-ContentDistribution] Attachment link: ' + wrapper.AttachmentLink
          //   );
          // } else {
          //   // Clear since none is found
          //   wrapper.AttachmentLink = null;
          //   wrapper.ContentVersionId = null; // Clear ContentVersionId if no attachment
          //   System.debug('Cleared ContentVersionId in Client__c record: ' + client.Id);
          // }

          wrapperList.add(wrapper);
        }
      }
      System.debug(wrapperList);
      if (wrapperList.size() > 0) {
        return wrapperList[0];
      } else {
        return null;
      }
    } catch (Exception e) {
      System.debug(e.getMessage());
      System.debug(e.getStackTraceString());
      System.debug(e.getLineNumber());
      return null;
    }
  }

  public class recordWrapper {
    @AuraEnabled
    public String Id { get; set; }
    @AuraEnabled
    public String Plaid_ID { get; set; }
    @AuraEnabled
    public String KYC { get; set; }
    @AuraEnabled
    public String Documentation { get; set; }
    @AuraEnabled
    public String Selfie { get; set; }
    @AuraEnabled
    public String Watchlist_Screening { get; set; }
    @AuraEnabled
    public String Risk { get; set; }
    @AuraEnabled
    public String Plaid_Step_Reason { get; set; }
    @AuraEnabled
    public String ID_Verification_Status { get; set; }
    @AuraEnabled
    public String Plaid_Verification_Step { get; set; }
    @AuraEnabled
    public String ContentVersionId { get; set; }
    @AuraEnabled
    public String Social_Security { get; set; }
    @AuraEnabled
    public String AttachmentLink { get; set; }
    @AuraEnabled
    public String PlaidCustomerReference { get; set; }
    @AuraEnabled
    public String PlaidBirthDate { get; set; }
  }

  @AuraEnabled
  public static Map<String, Object> getPlaidStatus(String plaidId) {
    if (String.isEmpty(plaidId)) {
      return null;
    }

    String endpoint =
      'https://idcheck.expressmarketinginc.com/status/?ID=' +
      EncodingUtil.urlEncode(plaidId, 'UTF-8');
    Http http = new Http();
    HttpRequest request = new HttpRequest();
    request.setEndpoint(endpoint);
    request.setMethod('GET');
    request.setHeader('Authorization', 'GUuWroE7XYuk3legdsgganQ7XqJQrDowT40sU0cagLHiCT6R');

    HttpResponse response = http.send(request);
    if (response.getStatusCode() == 200) {
      Map<String, Object> plaidResponse = (Map<String, Object>) JSON.deserializeUntyped(
        response.getBody()
      );
      if (plaidResponse == null || !plaidResponse.containsKey('result')) {
        // throw new AuraHandledException('Invalid Plaid API response.');
        return null;
      }
      // System.debug('GET PLAID STATUS: ' + plaidResponse);
      return plaidResponse;
    } else {
      // throw new AuraHandledException('Error fetching Plaid status: ' + response.getStatus());
      return null;
    }
  }

  // @AuraEnabled
  // public static String getPlaidPDF(String plaidId, Id recId, Boolean forceGenerate) {
  //   try {
  //     if (String.isBlank(plaidId))
  //       return null;

  //     // Check if PDF already exists
  //     String existingPdf = GeneratePlaidPdf.getExistingPlaidPDF(plaidId, recId, forceGenerate);
  //     if (existingPdf != null) {
  //       System.debug('Returning existing Plaid PDF: ' + existingPdf);
  //       System.debug('not calling enqueue');
  //       return existingPdf;
  //     }
  //     // Enqueue PDF generation if not exists
  //     System.enqueueJob(new GeneratePlaidPdf(plaidId, recId));
  //     return 'PDF_PROCESSING';
  //   } catch (Exception e) {
  //     System.debug('Error getting Plaid PDF: ' + e.getMessage());
  //     return null;
  //   }
  // }

  @AuraEnabled
  public static void updateProspectRecord(
    Id recordId,
    String plaidId,
    String kycStatus,
    String selfieStatus,
    String docVerificationStatus,
    String riskStatus,
    String watchlistScreening,
    String idVerificationStatus,
    String socialSecurity,
    String plaidCustomerReference,
    String dateOfBirth
  ) {
    try {
      String sobjectName = recordId.getSObjectType().getDescribe().getName();

      System.debug('USING sobjectName: ' + sobjectName);
      // Lead lead = [SELECT Id FROM Lead WHERE Id = :recordId LIMIT 1];
      if (sobjectName == 'Lead') {
        Lead lead = new Lead();
        lead.Id = recordId;
        lead.Plaid_ID__c = plaidId;
        lead.KYC__c = kycStatus;
        lead.Selfie__c = selfieStatus;
        lead.Documentation__c = docVerificationStatus;
        lead.Risk__c = riskStatus;
        lead.Watchlist_Screening__c = watchlistScreening;
        lead.ID_Verification_Status__c = idVerificationStatus;
        lead.Social_Security__c = socialSecurity;
        lead.PlaidCustomerReference__c = plaidCustomerReference;
        lead.plaid_birthdate__c = dateOfBirth;

        update lead;
      } else if (sobjectName == 'Client__c') {
        Client__c client = new Client__c();
        client.Id = recordId;
        client.Plaid_ID__c = plaidId;
        client.KYC__c = kycStatus;
        client.Selfie__c = selfieStatus;
        client.Documentation__c = docVerificationStatus;
        client.Risk__c = riskStatus;
        client.Watchlist_Screening__c = watchlistScreening;
        client.ID_Verification_Status__c = idVerificationStatus;
        client.Social_Security__c = socialSecurity;
        client.PlaidCustomerReference__c = plaidCustomerReference;

        update client;
      }
    } catch (Exception e) {
      System.debug('Error updating Lead: ' + e.getMessage());
      // throw new AuraHandledException(e.getMessage());
    }
  }

  /**
   * Determines if an ID is for a ContentVersion
   * @param recordId The ID to check
   * @return Boolean true if the ID is for a ContentVersion
   */
  private static Boolean isContentVersionId(Id recordId) {
    if (recordId == null)
      return false;
    String prefix = ((String) recordId).substring(0, 3);
    return prefix == '068'; // ContentVersion prefix is 068
  }

  // Add this right before the final closing brace
  public interface GeneratePlaidPdfInterface {
    String getExistingPlaidPDF(String plaidId, Id recId);
  }
}

// public with sharing class plaidService {

//     @AuraEnabled(cacheable=true)
//     public static recordWrapper getRecordData(Id recId){
//         try {
//             String sobjectName = recId.getSObjectType().getDescribe().getName();
//             System.debug('sobjectName: ' + sobjectName);
//             List<recordWrapper> wrapperList = new List<recordWrapper>();
//             if (sobjectName == 'Lead') {
//                 List<Lead> leadList = [SELECT Id, Plaid_ID__c, KYC__c, Documentation__c, Selfie__c, Watchlist_Screening__c, Risk__c, Plaid_Step_Reason__c, ID_Verification_Status__c, ContentVersionId__c, Plaid_Verification_Step__c FROM Lead WHERE Id =: recId LIMIT 1];
//                 List<ContentDistribution> distributions = [SELECT Id, DistributionPublicUrl FROM ContentDistribution WHERE ContentVersionId = :leadList[0].ContentVersionId__c LIMIT 1];
//                 for (Lead lead : leadList) {
//                     recordWrapper wrapper = new recordWrapper();
//                         wrapper.Id = lead.Id;
//                         wrapper.Plaid_ID = lead.Plaid_ID__c;
//                         wrapper.KYC = lead.KYC__c;
//                         wrapper.Documentation = lead.Documentation__c;
//                         wrapper.Selfie = lead.Selfie__c;
//                         wrapper.Watchlist_Screening = lead.Watchlist_Screening__c;
//                         wrapper.Risk = lead.Risk__c;
//                         wrapper.Plaid_Step_Reason = lead.Plaid_Step_Reason__c;
//                         wrapper.ID_Verification_Status = lead.ID_Verification_Status__c;
//                         wrapper.ContentVersionId = lead.ContentVersionId__c;
//                         wrapper.Plaid_Verification_Step = lead.Plaid_Verification_Step__c;
//                         if (distributions.size() > 0) {
//                             wrapper.AttachmentLink = distributions[0].DistributionPublicUrl;
//                         }

//                     wrapperList.add(wrapper);
//                 }
//             }else if (sobjectName == 'Client__c') {
//                 List<Client__c> clientList = [SELECT Id, Plaid_ID__c, KYC__c, Documentation__c, Selfie__c, Watchlist_Screening__c, Plaid_Step_Reason__c, Risk__c, ID_Verification_Status__c, ContentVersionId__c, Plaid_Verification_Step__c FROM Client__c WHERE Id =: recId LIMIT 1];
//                 List<ContentDistribution> distributions = [SELECT Id, DistributionPublicUrl FROM ContentDistribution WHERE ContentVersionId = :clientList[0].ContentVersionId__c LIMIT 1];
//                 System.debug('Distribution: '+ distributions);

//                 // List<recordWrapper> wrapperList = new List<recordWrapper>();
//                 for (Client__c client : clientList) {
//                     recordWrapper wrapper = new recordWrapper();
//                     wrapper.Id = client.Id;
//                     wrapper.Plaid_ID = client.Plaid_ID__c;
//                     wrapper.KYC = client.KYC__c;
//                     wrapper.Documentation = client.Documentation__c;
//                     wrapper.Selfie = client.Selfie__c;
//                     wrapper.Watchlist_Screening = client.Watchlist_Screening__c;
//                     wrapper.Risk = client.Risk__c;
//                     wrapper.Plaid_Step_Reason = client.Plaid_Step_Reason__c;
//                     wrapper.ID_Verification_Status = client.ID_Verification_Status__c;
//                     wrapper.ContentVersionId = client.ContentVersionId__c;
//                     wrapper.Plaid_Verification_Step = client.Plaid_Verification_Step__c;
//                     if (distributions.size() > 0) {
//                         wrapper.AttachmentLink = distributions[0].DistributionPublicUrl;
//                     }
//                     wrapperList.add(wrapper);

//                 }
//             }
//             System.debug(wrapperList);
//             if (wrapperList.size() > 0) {
//                 return wrapperList[0];
//             }else{
//                 return null;
//             }
//         } catch (Exception e) {
//             System.debug(e.getMessage());
//             System.debug(e.getStackTraceString());
//             System.debug(e.getLineNumber());
//             return null;
//         }
//     }

//     public class recordWrapper {
//         @AuraEnabled public String Id{get; set;}
//         @AuraEnabled public String Plaid_ID{get; set;}
//         @AuraEnabled public String KYC{get; set;}
//         @AuraEnabled public String Documentation{get; set;}
//         @AuraEnabled public String Selfie{get; set;}
//         @AuraEnabled public String Watchlist_Screening{get; set;}
//         @AuraEnabled public String Risk{get; set;}
//         @AuraEnabled public String Plaid_Step_Reason{get; set;}
//         @AuraEnabled public String ID_Verification_Status{get; set;}
//         @AuraEnabled public String Plaid_Verification_Step{get;set;}
//         @AuraEnabled public String ContentVersionId{get; set;}
//         @AuraEnabled public String AttachmentLink{get; set;}
//     }

//     @AuraEnabled
//     public static Map<String, Object> getPlaidStatus(String plaidId) {
//         if (String.isEmpty(plaidId)) {
//             return null;
//         }

//         String endpoint = 'https://idcheck.expressmarketinginc.com/status/?ID=' + EncodingUtil.urlEncode(plaidId, 'UTF-8');
//         Http http = new Http();
//         HttpRequest request = new HttpRequest();
//         request.setEndpoint(endpoint);
//         request.setMethod('GET');
//         request.setHeader('Authorization', 'GUuWroE7XYuk3legdsgganQ7XqJQrDowT40sU0cagLHiCT6R');

//         HttpResponse response = http.send(request);
//         if (response.getStatusCode() == 200) {
//             Map<String, Object> plaidResponse = (Map<String, Object>) JSON.deserializeUntyped(response.getBody());
//             if (plaidResponse == null || !plaidResponse.containsKey('result')) {
//                 // throw new AuraHandledException('Invalid Plaid API response.');
//                 return null;
//             }
//             return plaidResponse;
//         } else {
//             // throw new AuraHandledException('Error fetching Plaid status: ' + response.getStatus());
//             return null;
//         }
//     }

//     @AuraEnabled
//     public static String getPlaidPDF(String plaidId, Id recId) {
//         if (String.isEmpty(plaidId) || recId == null) {
//             return null;
//         }

//         String sobjectName = recId.getSObjectType().getDescribe().getName();
//         System.debug('sObject type: ' + sobjectName);

//         String endpoint = 'https://api.expressmarketinginc.com/pdf_demo_plaid/?ID=' + EncodingUtil.urlEncode(plaidId, 'UTF-8');
//         Http http = new Http();
//         HttpRequest request = new HttpRequest();
//         request.setEndpoint(endpoint);
//         request.setMethod('GET');
//         request.setHeader('Authorization', 'tll%testAlejandroMichael');

//         HttpResponse response = http.send(request);
//         if (response.getStatusCode() != 200) {
//             System.debug('PDF Fetch Failed: ' + response.getStatus());
//             return null;
//         }

//         Blob pdfBlob = response.getBodyAsBlob();
//         System.debug('response: '+response);

//         String filename = plaidId + '_' + String.valueOf(System.currentTimeMillis()) + '.pdf';

//         SObject record;
//         if (sobjectName == 'Lead') {
//             List<Lead> prospects = [
//                 SELECT Id, ContentVersionId__c
//                 FROM Lead
//                 WHERE Plaid_ID__c = :plaidId
//                 LIMIT 1
//             ];
//             if (!prospects.isEmpty()) {
//                 record = prospects[0];
//                 System.debug('prospect: '+record);
//             }
//         } else if (sobjectName == 'Client__c') {
//             List<Client__c> clients = [
//                 SELECT Id, ContentVersionId__c
//                 FROM Client__c
//                 WHERE Plaid_ID__c = :plaidId
//                 LIMIT 1
//             ];
//             if (!clients.isEmpty()) {
//                 record = clients[0];
//                 System.debug('client: '+record);
//             }
//         }

//         if (record != null) {
//             // Delete old attachment if it exists
//             Id oldAttachmentId = (Id) record.get('ContentVersionId__c');

//             // step 1: clear the old reference before deleting old data
//             record.put('ContentVersionId__c', null);
//             update record;

//             if (oldAttachmentId != null) {
//                 try {
//                     // Attachment existing = [
//                     //     SELECT Id, IsDeleted
//                     //     FROM Attachment
//                     //     WHERE Id = :oldAttachmentId
//                     //     LIMIT 1
//                     // ];
//                     ContentDocument existing = [
//                         SELECT Id, IsDeleted FROM ContentDocument WHERE Id IN (SELECT ContentDocumentId
//                         FROM ContentVersion
//                         WHERE Id = :oldAttachmentId)];
//                     List<ContentDistribution> distributions = [
//                         SELECT Id
//                         FROM ContentDistribution
//                         WHERE ContentDocumentId = :existing.Id
//                         LIMIT 1
//                     ];

//                     if (!distributions.isEmpty()) {
//                         delete distributions;
//                     }
//                     if (!existing.IsDeleted) {
//                         delete existing;
//                     } else {
//                         System.debug('Attachment already deleted: ' + existing.Id);
//                     }
//                 } catch (Exception e) {
//                     System.debug('Could not delete old attachment: ' + e.getMessage());
//                 }
//             }

//             // Insert new attachment
//             // Attachment newAttachment = new Attachment();
//             // newAttachment.Name = filename;
//             // newAttachment.Body = pdfBlob;
//             // newAttachment.ParentId = record.Id;
//             // insert newAttachment;

//             ContentVersion contentV=new ContentVersion();
//             contentV.Title = fileName;
//             contentV.PathOnClient = fileName;
//             contentV.VersionData = pdfBlob;
//             contentV.Origin = 'H';
//             contentV.SharingPrivacy='N';
//             insert contentV;

//             ContentDistribution contentD = new ContentDistribution();
//             contentD.Name = filename;
//             contentD.ContentVersionId = contentV.Id;
//             contentD.PreferencesAllowViewInBrowser= true;
//             contentD.PreferencesLinkLatestVersion=true;
//             contentD.PreferencesNotifyOnVisit=false;
//             contentD.PreferencesPasswordRequired=false;
//             contentD.PreferencesAllowOriginalDownload= true;
//             insert contentD;

//             // Update ContentVersionId__c
//             record.put('ContentVersionId__c', contentV.Id);
//             update record;
//             return contentD.Id;
//         }
//         return null;
//     }

//     @AuraEnabled
//     public static void updateProspectRecord(Id recordId, String plaidId, String kycStatus, String selfieStatus,
//                                             String docVerificationStatus, String riskStatus, String watchlistScreening, String idVerificationStatus) {
//         try {
//             System.debug(recordId + ' ' + plaidId + ' ' + kycStatus + ' ' + docVerificationStatus + ' ' + riskStatus + ' ' + watchlistScreening);
//             String sobjectName = recordId.getSObjectType().getDescribe().getName();
//             System.debug('sobjectName: ' + sobjectName);
//             // Lead lead = [SELECT Id FROM Lead WHERE Id = :recordId LIMIT 1];
//             if (sobjectName == 'Lead') {
//                 Lead lead = new Lead();
//                 lead.Id = recordId;
//                 // lead.Plaid_ID__c = plaidId;
//                 lead.KYC__c = kycStatus;
//                 lead.Selfie__c = selfieStatus;
//                 lead.Documentation__c = docVerificationStatus;
//                 lead.Risk__c = riskStatus;
//                 lead.Watchlist_Screening__c = watchlistScreening;
//                 lead.ID_Verification_Status__c = idVerificationStatus;
//                 // if (lead.KYC__c =='success' && lead.Documentation__c == 'success' && lead.Watchlist_Screening__c == 'success' && lead.Risk__c == 'success' && lead.Selfie__c == 'success') {
//                 // }
//                 // lead.Verification_Link__c = verificationLink;

//                 update lead;
//             }
//             else if (sobjectName == 'Client__c') {
//                 Client__c client = new Client__c();
//                 client.Id = recordId;
//                 client.Plaid_ID__c = plaidId;
//                 client.KYC__c = kycStatus;
//                 client.Selfie__c = selfieStatus;
//                 client.Documentation__c = docVerificationStatus;
//                 client.Risk__c = riskStatus;
//                 client.Watchlist_Screening__c = watchlistScreening;
//                 client.ID_Verification_Status__c = idVerificationStatus;
//                 update client;
//             }
//         } catch (Exception e) {
//             System.debug('Error updating Lead: ' + e.getMessage());
//             // throw new AuraHandledException(e.getMessage());

//         }
//     }
// }