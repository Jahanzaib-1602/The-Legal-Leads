@isTest
private class WeitzAndLuxShareFilePushTest {
  // Mock for all HTTP callouts
  private class ShareFileMock implements HttpCalloutMock {
    private Integer calloutCount = 0;

    public HTTPResponse respond(HTTPRequest req) {
      calloutCount++;
      HttpResponse res = new HttpResponse();
      String endpoint = req.getEndpoint();

      if (endpoint.contains('/oauth/token')) {
        // Mock authentication or token refresh
        res.setStatusCode(200);
        res.setBody(
          '{"access_token":"test_access_token","refresh_token":"test_refresh_token","expires_in":28800}'
        );
      } else if (endpoint.contains('/Upload')) {
        // Mock chunk URI request
        res.setStatusCode(200);
        res.setBody('{"ChunkUri":"https://mock.sf-api.com/chunk/upload123"}');
      } else if (endpoint.contains('mock.sf-api.com')) {
        // Mock file upload to chunk URI
        res.setStatusCode(200);
        res.setBody('{"success":true}');
      } else {
        res.setStatusCode(400);
        res.setBody('{"error":"Unknown endpoint"}');
      }
      return res;
    }
  }

  // Mock for failed authentication
  private class ShareFileAuthFailMock implements HttpCalloutMock {
    public HTTPResponse respond(HTTPRequest req) {
      HttpResponse res = new HttpResponse();
      res.setStatusCode(401);
      res.setBody('{"error":"unauthorized"}');
      return res;
    }
  }

  // Mock for failed chunk URI
  private class ShareFileChunkFailMock implements HttpCalloutMock {
    public HTTPResponse respond(HTTPRequest req) {
      HttpResponse res = new HttpResponse();
      String endpoint = req.getEndpoint();

      if (endpoint.contains('/oauth/token')) {
        res.setStatusCode(200);
        res.setBody(
          '{"access_token":"test_access_token","refresh_token":"test_refresh_token","expires_in":28800}'
        );
      } else if (endpoint.contains('/Upload')) {
        res.setStatusCode(500);
        res.setBody('{"error":"Failed to get chunk URI"}');
      } else {
        res.setStatusCode(400);
        res.setBody('{"error":"Unknown endpoint"}');
      }
      return res;
    }
  }

  /**
   * Test setup - creates Client and ContentVersion records
   */
  @TestSetup
  static void makeData() {
    // Create test Client
    Client__c client = new Client__c(
      Name = 'Test Client',
      First_Name__c = 'John',
      Last_Name__c = 'Doe'
    );
    insert client;

    // Create ContentVersion for Medical Report
    ContentVersion cvMedical = new ContentVersion(
      Title = 'Medical Report',
      PathOnClient = 'MedicalReport.pdf',
      VersionData = Blob.valueOf('Test medical report content'),
      IsMajorVersion = true
    );
    insert cvMedical;

    // Create ContentVersion for Background Verification
    ContentVersion cvBackground = new ContentVersion(
      Title = 'Background Verification Report',
      PathOnClient = 'Background.pdf',
      VersionData = Blob.valueOf('Test background verification content'),
      IsMajorVersion = true
    );
    insert cvBackground;

    // Create ContentVersion for Retainer
    ContentVersion cvRetainer = new ContentVersion(
      Title = 'Retainer Document', // Changed from 'Disclaimer'
      PathOnClient = 'Retainer.pdf',
      VersionData = Blob.valueOf('Test retainer content'),
      IsMajorVersion = true
    );
    insert cvRetainer;

    // Create ContentVersion for Disclaimer
    ContentVersion cvDisclaimer = new ContentVersion(
      Title = 'Disclaimer Document',
      PathOnClient = 'Disclaimer.pdf',
      VersionData = Blob.valueOf('Test disclaimer content'),
      IsMajorVersion = true
    );
    insert cvDisclaimer;

    // Get ContentDocumentIds
    List<ContentVersion> cvList = [
      SELECT Id, ContentDocumentId
      FROM ContentVersion
      WHERE Id IN :new List<Id>{ cvMedical.Id, cvBackground.Id, cvRetainer.Id, cvDisclaimer.Id }
    ];

    // Link ContentDocuments to Client
    List<ContentDocumentLink> cdlList = new List<ContentDocumentLink>();
    for (ContentVersion cv : cvList) {
      ContentDocumentLink cdl = new ContentDocumentLink(
        ContentDocumentId = cv.ContentDocumentId,
        LinkedEntityId = client.Id,
        ShareType = 'V'
      );
      cdlList.add(cdl);
    }
    insert cdlList;
  }

  /**
   * Test successful file upload to ShareFile
   */
  @isTest
  static void testSuccessfulFileUpload() {
    Client__c client = [SELECT Id FROM Client__c LIMIT 1];

    Test.setMock(HttpCalloutMock.class, new ShareFileMock());

    Test.startTest();
    String result = WeitzAndLuxShareFilePush.uploadFilesToShareFileSingle(client.Id);
    Test.stopTest();

    System.assert(result.startsWith('Success'), 'Upload should succeed: ' + result);
    System.assert(result.contains('4 file(s)'), 'Should upload 4 files');
  }

  /**
   * Test authentication failure
   */
  @isTest
  static void testAuthenticationFailure() {
    Client__c client = [SELECT Id FROM Client__c LIMIT 1];

    Test.setMock(HttpCalloutMock.class, new ShareFileAuthFailMock());

    Test.startTest();
    String result = WeitzAndLuxShareFilePush.uploadFilesToShareFileSingle(client.Id);
    Test.stopTest();

    System.assert(
      result.contains('Error') || result.contains('Failed'),
      'Should return error on auth failure'
    );
  }

  /**
   * Test no files attached to Client
   */
  @isTest
  static void testNoFilesFound() {
    // Create a client without files
    Client__c emptyClient = new Client__c(
      Name = 'Empty Client',
      First_Name__c = 'Jane',
      Last_Name__c = 'Smith'
    );
    insert emptyClient;

    Test.setMock(HttpCalloutMock.class, new ShareFileMock());

    Test.startTest();
    String result = WeitzAndLuxShareFilePush.uploadFilesToShareFileSingle(emptyClient.Id);
    Test.stopTest();

    System.assert(result.contains('No files found'), 'Should return no files error');
  }

  /**
   * Test chunk URI failure
   */
  @isTest
  static void testChunkUriFailure() {
    Client__c client = [SELECT Id FROM Client__c LIMIT 1];

    Test.setMock(HttpCalloutMock.class, new ShareFileChunkFailMock());

    Test.startTest();
    String result = WeitzAndLuxShareFilePush.uploadFilesToShareFileSingle(client.Id);
    Test.stopTest();

    // Should still complete but with 0 files uploaded
    System.assert(result.contains('0 file(s)'), 'Should upload 0 files due to chunk URI failure');
  }

  /**
   * Test authenticate method directly
   */
  @isTest
  static void testAuthenticateMethod() {
    Test.setMock(HttpCalloutMock.class, new ShareFileMock());

    Test.startTest();
    Map<String, Object> authResult = WeitzAndLuxShareFilePush.authenticate();
    Test.stopTest();

    System.assertNotEquals(null, authResult, 'Authentication should return result');
    System.assertEquals('test_access_token', authResult.get('access_token'));
    System.assertEquals('test_refresh_token', authResult.get('refresh_token'));
  }

  /**
   * Test refreshAccessToken method directly
   */
  @isTest
  static void testRefreshAccessToken() {
    Test.setMock(HttpCalloutMock.class, new ShareFileMock());

    Test.startTest();
    Map<String, Object> refreshResult = WeitzAndLuxShareFilePush.refreshAccessToken(
      'old_refresh_token'
    );
    Test.stopTest();

    System.assertNotEquals(null, refreshResult, 'Token refresh should return result');
    System.assertEquals('test_access_token', refreshResult.get('access_token'));
  }

  /**
   * Test getValidAccessToken method with token caching
   */
  @isTest
  static void testGetValidAccessToken() {
    Test.setMock(HttpCalloutMock.class, new ShareFileMock());

    Test.startTest();
    String token1 = WeitzAndLuxShareFilePush.getValidAccessToken();
    System.assertNotEquals(null, token1, 'First token should be obtained');

    // Second call should use cached token (no additional callout)
    String token2 = WeitzAndLuxShareFilePush.getValidAccessToken();
    System.assertEquals(token1, token2, 'Second call should return cached token');
    Test.stopTest();
  }

  /**
   * Test with file that doesn't match expected patterns
   */
  @isTest
  static void testUnmatchedFile() {
    Client__c client = [SELECT Id FROM Client__c LIMIT 1];

    // Create a file that doesn't match any expected pattern
    ContentVersion cvOther = new ContentVersion(
      Title = 'Random Document',
      PathOnClient = 'Random.pdf',
      VersionData = Blob.valueOf('Random content'),
      IsMajorVersion = true
    );
    insert cvOther;

    cvOther = [SELECT Id, ContentDocumentId FROM ContentVersion WHERE Id = :cvOther.Id];

    ContentDocumentLink cdl = new ContentDocumentLink(
      ContentDocumentId = cvOther.ContentDocumentId,
      LinkedEntityId = client.Id,
      ShareType = 'V'
    );
    insert cdl;

    Test.setMock(HttpCalloutMock.class, new ShareFileMock());

    Test.startTest();
    String result = WeitzAndLuxShareFilePush.uploadFilesToShareFileSingle(client.Id);
    Test.stopTest();

    // Should still upload the 4 matched files, not the random one
    System.assert(result.contains('4 file(s)'), 'Should upload only matched files');
  }

  /**
   * Test exception handling in main method
   */
  @isTest
  static void testExceptionHandling() {
    // Use invalid ID format to trigger exception
    Id fakeClientId = null;

    Test.setMock(HttpCalloutMock.class, new ShareFileMock());

    Test.startTest();
    String result = WeitzAndLuxShareFilePush.uploadFilesToShareFileSingle(fakeClientId);
    Test.stopTest();

    System.assert(result.contains('Error'), 'Should return error message on exception');
  }

  /**
   * Test authentication failure scenario
   */
  @isTest
  static void testAuthenticateFails() {
    Test.setMock(HttpCalloutMock.class, new ShareFileAuthFailMock());

    Test.startTest();
    Map<String, Object> authResult = WeitzAndLuxShareFilePush.authenticate();
    Test.stopTest();

    System.assertEquals(null, authResult, 'Authentication should return null on failure');
  }

  /**
   * Test refresh token failure scenario
   */
  @isTest
  static void testRefreshTokenFails() {
    Test.setMock(HttpCalloutMock.class, new ShareFileAuthFailMock());

    Test.startTest();
    Map<String, Object> refreshResult = WeitzAndLuxShareFilePush.refreshAccessToken(
      'invalid_token'
    );
    Test.stopTest();

    System.assertEquals(null, refreshResult, 'Token refresh should return null on failure');
  }
}