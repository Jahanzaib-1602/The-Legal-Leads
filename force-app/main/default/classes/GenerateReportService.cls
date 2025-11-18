public with sharing class GenerateReportService {
  private static final String MongoAuth = 'Bearer' + Label.ID_Verify_Auth_Token;

  public class ReportRequest {
    @InvocableVariable(label='Client ID' required=true)
    public Id clientId;
    @InvocableVariable(label='Report Type' required=true)
    public String reportType; // 'Background' or 'Medical'
  }

  @InvocableMethod(
    label='Generate All Client Reports'
    description='Generates and attaches both the Background and Medical reports for a client.'
  )
  public static void generateReportFromFlow(List<ReportRequest> requests) {
    for (ReportRequest request : requests) {
      if (request.reportType == 'Background' || request.reportType == 'Medical') {
        generateAndAttachReportAsync(request.clientId, request.reportType);
      } else {
        System.debug(
          'Invalid report type: ' + request.reportType + ' for client: ' + request.clientId
        );
      }
    }
  }

  // Original Logic
  public static void generateReportsFromFlow(List<Id> clientIds) {
    for (Id clientId : clientIds) {
      generateAndAttachReportAsync(clientId, 'Background');
      generateAndAttachReportAsync(clientId, 'Medical');
    }
  }

  @future(callout=true)
  private static void generateAndAttachReportAsync(Id clientId, String reportType) {
    try {
      if (reportType == 'Background') {
        fetchAndAttachReport(
          clientId,
          'https://idverify.thelegalleads.com/reports/lexis-nexis/report/background-verification-report',
          'Background Verification Report'
        );
      } else if (reportType == 'Medical') {
        fetchAndAttachReport(
          clientId,
          'https://idverify.thelegalleads.com/reports/lexis-nexis/report/medical-report',
          'Medical Report'
        );
      }
    } catch (Exception e) {
      System.debug(
        'Future Method Error for Client ' + clientId + ' (' + reportType + '): ' + e.getMessage()
      );
      // ======================= DETAILED DEBUG LOGGING =======================
      // This provides a more detailed error log in the Developer Console.
      System.debug('--- GENERATEREPORTSERVICE ERROR ---');
      System.debug('Client ID: ' + clientId);
      System.debug('Report Type: ' + reportType);
      System.debug('Exception Type: ' + e.getTypeName());
      System.debug('Exception Message: ' + e.getMessage());
      System.debug('Stack Trace: ' + e.getStackTraceString());
      System.debug('--- END ERROR ---');
      // ======================================================================
    }
  }

  @AuraEnabled
  public static Id fetchBackgroundReport(Id clientId) {
    return fetchAndAttachReport(
      clientId,
      'https://idverify.thelegalleads.com/reports/lexis-nexis/report/background-verification-report',
      'Background Verification Report'
    );
  }

  @AuraEnabled
  public static Id fetchMedicalReport(Id clientId) {
    return fetchAndAttachReport(
      clientId,
      'https://idverify.thelegalleads.com/reports/lexis-nexis/report/medical-report',
      'Medical Report'
    );
  }

  private static Id fetchAndAttachReport(Id clientId, String endpoint, String baseFileName) {
    try {
      // STEP 1: Lookup client for mongo_id
      Client__c client = [
        SELECT Id, Mongo_ID__c, First_Name__c, Last_Name__c, report_generated_time__c
        FROM Client__c
        WHERE Id = :clientId
        LIMIT 1
      ];

      if (String.isBlank(client.Mongo_ID__c)) {
        throw new AuraHandledException('No Mongo ID found for client');
      }

      // STEP 2: Call Mongo raw report endpoint
      Http http = new Http();
      HttpRequest mongoReq = new HttpRequest();
      mongoReq.setEndpoint(
        'https://idverify.thelegalleads.com/recordverify/mongo/get_raw_report?mongo_id=' +
        client.Mongo_ID__c
      );
      mongoReq.setMethod('GET');
      mongoReq.setHeader(
        'Authorization',
        'Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJzdWIiOiJsZXhpc25leGlzLWFwaSIsInJvbGUiOiJhcGktYWNjZXNzIn0.QVkUiDWSVThv3klVs7Sx1pd2NQSUM501NuJW02uRWQ8'
      );

      HttpResponse mongoRes = http.send(mongoReq);
      if (mongoRes.getStatusCode() != 200) {
        throw new AuraHandledException('Failed to fetch Mongo JSON: ' + mongoRes.getBody());
      }

      String mongoJson = mongoRes.getBody();
      Map<String, Object> fullJson = (Map<String, Object>) JSON.deserializeUntyped(mongoJson);
      Map<String, Object> parsedJson = new Map<String, Object>();

      // STEP 3: Parse depending on report type
      if (endpoint.contains('background-verification-report')) {
        parsedJson.put('unique_id', fullJson.get('unique_id'));
        parsedJson.put('instant_id', fullJson.get('instant_id'));
        parsedJson.put('email_age', fullJson.get('email_age'));
        parsedJson.put('phone_finder', fullJson.get('phone_finder'));
        parsedJson.put('rollup_person_search_report', fullJson.get('rollup_person_search_report'));
        parsedJson.put('identity_fraud_report', fullJson.get('identity_fraud_report'));
        parsedJson.put('criminal_search_report', fullJson.get('criminal_search_report'));
        parsedJson.put('relative_search_report', fullJson.get('relative_search_report'));

        parsedJson.put('status', 'complete');
        parsedJson.put('status_message', 'All reports saved');
      } else if (endpoint.contains('medical-report')) {
        if (fullJson.containsKey('medical_search_report')) {
          parsedJson = (Map<String, Object>) fullJson.get('medical_search_report');
        } else {
          throw new AuraHandledException('No medical report data found in Mongo JSON');
        }
      } else {
        throw new AuraHandledException('Unknown report type for endpoint: ' + endpoint);
      }

      String reportJson = JSON.serialize(parsedJson);

      // STEP 4: Send parsed JSON to Puppeteer report service
      HttpRequest req = new HttpRequest();
      req.setEndpoint(endpoint);
      req.setMethod('POST');
      req.setHeader('Content-Type', 'application/json');
      req.setBody(reportJson);
      req.setHeader(
        'x-api-key',
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJ1c2VybmFtZSI6InRlc3RVc2VyIiwicm9sZSI6ImFkbWluIiwiaWF0IjoxNzU3OTczNTE5LCJleHAiOjE3NTc5NzcxMTl9.TCrxtrNlssmvwKQF-KHYlLrlIKcFH7wmwjbIeJYWw9s'
      );

      HttpResponse res = http.send(req);
      if (res.getStatusCode() != 200) {
        throw new AuraHandledException('Failed to generate report: ' + res.getBody());
      }

      Blob pdfBlob = res.getBodyAsBlob();

      String fullName =
        (String.isNotBlank(client.First_Name__c) ? client.First_Name__c : '') +
        ' ' +
        (String.isNotBlank(client.Last_Name__c) ? client.Last_Name__c : '');
      fullName = fullName.trim();

      String finalFileName =
        baseFileName +
        ' - ' +
        (String.isNotBlank(fullName) ? ' ' + fullName : '') +
        '.pdf';

      // STEP 5: Attach PDF to Client record as ContentVersion
      ContentVersion cv = new ContentVersion();
      cv.Title = finalFileName.replace('.pdf', '');
      cv.PathOnClient = finalFileName;
      cv.VersionData = pdfBlob;
      insert cv;

      // Link to client
      ContentDocumentLink cdl = new ContentDocumentLink();
      cdl.LinkedEntityId = client.Id;
      cdl.ContentDocumentId = [SELECT ContentDocumentId FROM ContentVersion WHERE Id = :cv.Id]
      .ContentDocumentId;
      cdl.ShareType = 'V';
      cdl.Visibility = 'AllUsers';
      insert cdl;

      return cv.Id;
    } catch (Exception e) {
      System.debug('Error in fetchAndAttachReport: ' + e.getMessage());
      throw e;
    }
  }

  @AuraEnabled(cacheable=true)
  public static Boolean hasReport(Id clientId, String reportType) {
    // reportType can be 'Background' or 'Medical'
    String fileNamePattern = reportType == 'Background'
      ? 'Background Verification Report'
      : 'Medical Report';
    List<ContentDocumentLink> cdlList = [
      SELECT Id
      FROM ContentDocumentLink
      WHERE LinkedEntityId = :clientId AND ContentDocument.Title LIKE :('%' + fileNamePattern + '%')
      LIMIT 1
    ];
    return !cdlList.isEmpty();
  }
}