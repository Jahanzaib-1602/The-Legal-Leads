/**
 * ==============================================================================
 * @Project Name: W&L ShareFile Upload Utility
 * @File Name: WeitzAndLuxShareFilePush.cls
 * @Description: This class will handle authenticating and uploading files to
 *               ShareFile using their API with OAuth2 Password Grant and chunked uploads.
 * @author: Alejandro Bernal
 * @modified By: Alejandro Bernal
 * @modification counter: 0
 * @Last Modified On: October 20, 2025
 * @Modification Log:
 *==============================================================================
 *    Date(DO NOT MODIFY)   |      Author      |  Version
 *==============================================================================
 *       10/20/2025         | Alejandro Bernal |  Initial Version 1.0
 *==============================================================================
 **/
public with sharing class WeitzAndLuxShareFilePush {
  private static final String CLIENT_ID = System.Label.ShareFile_clientid;
  private static final String CLIENT_SECRET = System.Label.ShareFile_clientSecret;
  private static final String GRANT_TYPE = 'password';
  private static final String USERNAME = System.Label.ShareFile_username;
  private static final String PASSWORD = System.Label.ShareFile_password;
  private static final String AUTH_ENDPOINT = System.Label.ShareFile_hostname;
  private static final String SHAREFILE_FOLDER = System.Label.ShareFile_folder;

  // Token cache variables
  private static String cachedAccessToken;
  private static String cachedRefreshToken;
  private static Long accessTokenExpiryTime;
  private static Long refreshTokenExpiryTime;

  // API Log accumulator
  private static List<String> apiLogEntries = new List<String>();

  // Step 1 - Authenticate
  // Step 2 - Make request to Folder and get Chunk uri where we will upload the file
  // Step 3 - Upload the files, how can I send Multiple Files?

  /**
   * Main method to upload files from a Client__c record to ShareFile
   * @param clientId The ID of the Client__c record containing the files
   * @return String indicating success or failure
   */

  @InvocableMethod(
    label='Upload Files to ShareFile'
    description='Uploads client files to ShareFile'
  )
  public static void uploadFilesToShareFile(List<Id> clientIds) {
    for (Id clientId : clientIds) {
      uploadFilesToShareFileSingle(clientId);
    }
  }

  public static String uploadFilesToShareFileSingle(Id clientId) {
    // Clear the log entries at the start of each execution
    apiLogEntries.clear();

    try {
      // STEP 1: Query ALL data BEFORE making any callouts
      // Get Client details for file naming
      Client__c client = [
        SELECT Id, Name, First_Name__c, Last_Name__c, SalesforceIntakeId__c
        FROM Client__c
        WHERE Id = :clientId
        LIMIT 1
      ];

      String personName =
        (client.First_Name__c != null ? client.First_Name__c + ' ' : '') +
        (client.Last_Name__c != null ? client.Last_Name__c : '');

      // Get ContentDocumentLinks for the Client
      List<ContentDocumentLink> docLinks = [
        SELECT ContentDocumentId, ContentDocument.Title, ContentDocument.LatestPublishedVersionId
        FROM ContentDocumentLink
        WHERE LinkedEntityId = :clientId
      ];

      if (docLinks.isEmpty()) {
        System.debug('No files found for Client: ' + clientId);
        return 'Error: No files found for Client';
      }

      // Collect all ContentDocumentIds
      Set<Id> contentDocIds = new Set<Id>();
      for (ContentDocumentLink docLink : docLinks) {
        contentDocIds.add(docLink.ContentDocumentId);
      }

      // Query ALL ContentVersions at once BEFORE any callouts
      Map<Id, ContentVersion> contentVersionMap = new Map<Id, ContentVersion>();
      for (ContentVersion cv : [
        SELECT Id, ContentDocumentId, VersionData, FileExtension, ContentSize
        FROM ContentVersion
        WHERE ContentDocumentId IN :contentDocIds AND IsLatest = TRUE
      ]) {
        contentVersionMap.put(cv.ContentDocumentId, cv);
      }

      // Map file types to new names
      Map<String, String> fileMapping = new Map<String, String>{
        'Medical Report' => client.SalesforceIntakeId__c +
        '~' +
        personName +
        '_Medical Report.pdf',
        'Background Verification Report' => client.SalesforceIntakeId__c +
        '~' +
        personName +
        '_Background Verification Report.pdf',
        'Retainer' => client.SalesforceIntakeId__c +
        '~' +
        personName +
        '_Retainer.pdf',
        'Disclaimer' => client.SalesforceIntakeId__c +
        '~' +
        personName +
        '_Disclaimer.pdf',
        'idv_' => client.SalesforceIntakeId__c +
        '~' +
        personName +
        '_ID Document.pdf'
      };

      // STEP 2: Now make all the callouts (no more SOQL queries after this point)
      // Get valid access token
      String accessToken = getValidAccessToken();
      if (String.isBlank(accessToken)) {
        System.debug('Failed to obtain access token');
        return 'Error: Failed to obtain access token';
      }

      Integer filesUploaded = 0;

      // Process each file
      for (ContentDocumentLink docLink : docLinks) {
        String docTitle = docLink.ContentDocument.Title != null
          ? docLink.ContentDocument.Title
          : '';
        String docTitleLower = docTitle.toLowerCase();

        // Check if this file matches any of our target files (case-insensitive)
        String newFileName = null;
        for (String key : fileMapping.keySet()) {
          if (docTitleLower.contains(key.toLowerCase())) {
            newFileName = fileMapping.get(key);
            break;
          }
        }

        if (newFileName != null) {
          System.debug('Processing file: ' + docTitle + ' -> ' + newFileName);

          // Get ChunkUri for this file
          String chunkUri = getChunkUri(accessToken, newFileName);
          if (String.isBlank(chunkUri)) {
            System.debug('Failed to get ChunkUri for: ' + newFileName);
            apiLogEntries.add('❌ Failed to get ChunkUri for file: ' + newFileName);
            continue;
          }

          // Get file content from the map we queried earlier
          ContentVersion cv = contentVersionMap.get(docLink.ContentDocumentId);
          if (cv == null) {
            System.debug('ContentVersion not found for: ' + newFileName);
            apiLogEntries.add('❌ ContentVersion not found for: ' + newFileName);
            continue;
          }

          // Upload the file
          Boolean uploadSuccess = uploadFileToChunkUri(chunkUri, cv.VersionData, newFileName);

          if (uploadSuccess) {
            filesUploaded++;
            apiLogEntries.add(
              '✅ Successfully uploaded: ' + newFileName + ' (' + cv.VersionData.size() + ' bytes)'
            );
            System.debug('Successfully uploaded: ' + newFileName);
          } else {
            apiLogEntries.add('❌ Failed to upload: ' + newFileName);
            System.debug('Failed to upload: ' + newFileName);
          }
        }
      }

      // Insert a single comprehensive API log at the end
      insertComprehensiveApiLog('SUCCESS', filesUploaded, clientId);

      return 'Success: Uploaded ' + filesUploaded + ' file(s) to ShareFile';
    } catch (Exception e) {
      System.debug('Error in uploadFilesToShareFile: ' + e.getMessage());
      apiLogEntries.add('❌ EXCEPTION: ' + e.getMessage() + '\n' + e.getStackTraceString());

      // Insert comprehensive API log even on failure
      insertComprehensiveApiLog('ERROR', 0, clientId);

      return 'Error: ' + e.getMessage();
    }
  }

  /**
   * Inserts a single comprehensive API log with all the accumulated entries
   */
  private static void insertComprehensiveApiLog(String status, Integer filesUploaded, Id clientId) {
    try {
      Api_Log__c apiLog = new Api_Log__c();
      apiLog.Method_Type__c = 'BATCH_UPLOAD';
      apiLog.Endpoint__c = 'ShareFile Upload Process';
      apiLog.Response_Code__c = status;

      // Build comprehensive body with all log entries
      String logBody = '=== ShareFile Upload Process ===\n';
      logBody += 'Client ID: ' + clientId + '\n';
      logBody += 'Files Uploaded: ' + filesUploaded + '\n';
      logBody += 'Status: ' + status + '\n';
      logBody += 'Timestamp: ' + System.now() + '\n\n';
      logBody += '=== Process Log ===\n';

      for (String entry : apiLogEntries) {
        logBody += entry + '\n';
      }

      apiLog.Response_Body__c = logBody.left(131072); // Respect field length limit
      apiLog.Response_Body__c = 'Total API calls logged: ' + apiLogEntries.size();

      insert apiLog;
      System.debug('Comprehensive API log inserted successfully');
    } catch (Exception e) {
      System.debug('Error inserting comprehensive API log: ' + e.getMessage());
    }
  }

  /**
   * Step 2: Get the ChunkUri from ShareFile for uploading a file
   * @param accessToken The valid access token
   * @param fileName The name of the file to upload
   * @return ChunkUri string or null if failed
   */
  private static String getChunkUri(String accessToken, String fileName) {
    String endpoint = 'https://weitzlux.sf-api.com/sf/v3/Items(' + SHAREFILE_FOLDER + ')/Upload';
    String method = 'POST';
    String contentType = 'application/json';

    // Build request body with file metadata
    Map<String, Object> requestBodyMap = new Map<String, Object>{
      'Method' => 'Standard',
      'Raw' => true,
      'FileName' => fileName,
      'FileSize' => 0,
      'CanResume' => false,
      'StartOver' => false
    };

    String requestBody = JSON.serialize(requestBodyMap);
    String responseBody;
    Integer statusCode;

    try {
      HttpRequest req = new HttpRequest();
      req.setEndpoint(endpoint);
      req.setMethod(method);
      req.setHeader('Content-Type', contentType);
      req.setHeader('Authorization', 'Bearer ' + accessToken);
      req.setBody(requestBody);
      req.setTimeout(120000);

      Http http = new Http();
      HttpResponse res = http.send(req);
      responseBody = res.getBody();
      statusCode = res.getStatusCode();

      System.debug('ShareFile ChunkUri Response Status: ' + statusCode);
      System.debug('ShareFile ChunkUri Response Body: ' + responseBody);

      // Log to accumulator
      apiLogEntries.add('📤 Get ChunkUri for: ' + fileName + ' | Status: ' + statusCode);

      if (statusCode == 200) {
        Map<String, Object> response = (Map<String, Object>) JSON.deserializeUntyped(responseBody);
        String chunkUri = (String) response.get('ChunkUri');
        System.debug('ChunkUri obtained: ' + chunkUri);
        apiLogEntries.add('   ChunkUri obtained successfully');
        return chunkUri;
      } else {
        System.debug('Failed to get ChunkUri with status code: ' + statusCode);
        apiLogEntries.add('   ⚠️ Failed with response: ' + responseBody.left(200));
        return null;
      }
    } catch (Exception e) {
      System.debug('Error getting ChunkUri: ' + e.getMessage());
      apiLogEntries.add('   ❌ Exception: ' + e.getMessage());
      return null;
    }
  }

  /**
   * Step 3: Upload file to ShareFile using the ChunkUri
   * @param chunkUri The ChunkUri obtained from Step 2
   * @param fileData The binary file data (Blob)
   * @param fileName The name of the file
   * @return Boolean indicating success or failure
   */
  private static Boolean uploadFileToChunkUri(String chunkUri, Blob fileData, String fileName) {
    String method = 'POST';
    String responseBody;
    Integer statusCode;

    // Generate a unique boundary string for multipart/form-data
    String boundary =
      '---------------------------' + String.valueOf(Crypto.getRandomLong()).replace('-', '');
    String contentType = 'multipart/form-data; boundary=' + boundary;

    // Determine the correct MIME type based on file extension
    String mimeType = 'application/pdf'; // Default to PDF
    if (fileName.endsWithIgnoreCase('.pdf')) {
      mimeType = 'application/pdf';
    } else if (fileName.endsWithIgnoreCase('.doc')) {
      mimeType = 'application/msword';
    } else if (fileName.endsWithIgnoreCase('.docx')) {
      mimeType = 'application/vnd.openxmlformats-officedocument.wordprocessingml.document';
    } else if (fileName.endsWithIgnoreCase('.jpg') || fileName.endsWithIgnoreCase('.jpeg')) {
      mimeType = 'image/jpeg';
    } else if (fileName.endsWithIgnoreCase('.png')) {
      mimeType = 'image/png';
    }

    try {
      // Build the multipart body as a string (headers + file content)
      String bodyStart =
        '--' +
        boundary +
        '\r\n' +
        'Content-Disposition: form-data; name="File1"; filename="' +
        fileName +
        '"\r\n' +
        'Content-Type: ' +
        mimeType +
        '\r\n\r\n';

      String bodyEnd = '\r\n--' + boundary + '--\r\n';

      // Convert the start and end to Blob
      Blob bodyStartBlob = Blob.valueOf(bodyStart);
      Blob bodyEndBlob = Blob.valueOf(bodyEnd);

      // Concatenate blobs using hex encoding to avoid Blob.concat() issues
      String hexStart = EncodingUtil.convertToHex(bodyStartBlob);
      String hexFile = EncodingUtil.convertToHex(fileData);
      String hexEnd = EncodingUtil.convertToHex(bodyEndBlob);
      String combinedHex = hexStart + hexFile + hexEnd;
      Blob fullBody = EncodingUtil.convertFromHex(combinedHex);

      HttpRequest req = new HttpRequest();
      req.setEndpoint(chunkUri);
      req.setMethod(method);
      req.setHeader('Content-Type', contentType);
      req.setBodyAsBlob(fullBody);
      req.setTimeout(120000);

      Http http = new Http();
      HttpResponse res = http.send(req);
      responseBody = res.getBody();
      statusCode = res.getStatusCode();

      System.debug('ShareFile Upload Response Status: ' + statusCode);
      System.debug('ShareFile Upload Response Body: ' + responseBody);

      // Log to accumulator
      apiLogEntries.add(
        '📤 Upload file: ' +
          fileName +
          ' | Status: ' +
          statusCode +
          ' | Size: ' +
          fileData.size() +
          ' bytes'
      );

      if (statusCode == 200 || statusCode == 201) {
        System.debug('File uploaded successfully: ' + fileName);
        return true;
      } else {
        System.debug('File upload failed with status code: ' + statusCode);
        apiLogEntries.add('   ⚠️ Upload failed: ' + responseBody.left(200));
        return false;
      }
    } catch (Exception e) {
      System.debug('Error uploading file: ' + e.getMessage());
      apiLogEntries.add('   ❌ Exception: ' + e.getMessage());
      return false;
    }
  }

  /**
   * Gets a valid access token, intelligently managing token lifecycle
   * Priority: 1) Use cached access token if valid
   *          2) Use refresh token if access token expired but refresh token is valid
   *          3) Perform full authentication if both tokens expired
   * @return Valid access token or null if authentication fails
   */
  public static String getValidAccessToken() {
    Long currentTime = System.currentTimeMillis();

    // Check if we have a valid cached access token
    if (
      cachedAccessToken != null &&
      accessTokenExpiryTime != null &&
      currentTime < accessTokenExpiryTime
    ) {
      System.debug('Using cached access token (still valid)');
      apiLogEntries.add('🔑 Using cached access token (still valid)');
      return cachedAccessToken;
    }

    // Check if we can use refresh token (refresh token valid for 28 days)
    if (
      cachedRefreshToken != null &&
      refreshTokenExpiryTime != null &&
      currentTime < refreshTokenExpiryTime
    ) {
      System.debug('Access token expired, attempting to refresh using refresh token');
      apiLogEntries.add('🔄 Access token expired, refreshing token...');
      Map<String, Object> refreshResult = refreshAccessToken(cachedRefreshToken);
      if (refreshResult != null) {
        updateTokenCache(refreshResult);
        apiLogEntries.add('✅ Token refreshed successfully');
        return cachedAccessToken;
      } else {
        System.debug('Refresh token failed, will perform full authentication');
        apiLogEntries.add('⚠️ Token refresh failed, performing full authentication');
      }
    }

    // Perform full authentication (both tokens expired or refresh failed)
    System.debug('Performing full authentication (tokens expired or invalid)');
    apiLogEntries.add('🔐 Performing full authentication...');
    Map<String, Object> authResult = authenticate();
    if (authResult != null) {
      updateTokenCache(authResult);
      apiLogEntries.add('✅ Full authentication successful');
      return cachedAccessToken;
    }

    System.debug('All authentication attempts failed');
    apiLogEntries.add('❌ All authentication attempts failed');
    return null;
  }

  /**
   * Updates the token cache with fresh values from authentication response
   * Access token valid for 8 hours (28800 seconds)
   * Refresh token valid for 28 days
   * @param authResponse The authentication response containing tokens and expiry info
   */
  private static void updateTokenCache(Map<String, Object> authResponse) {
    cachedAccessToken = (String) authResponse.get('access_token');
    cachedRefreshToken = (String) authResponse.get('refresh_token');
    Integer expiresIn = Integer.valueOf(authResponse.get('expires_in'));

    Long currentTime = System.currentTimeMillis();

    // Calculate access token expiry (expires_in seconds - 5 minute buffer)
    accessTokenExpiryTime = currentTime + (expiresIn * 1000) - (5 * 60 * 1000);

    // Calculate refresh token expiry (28 days - 1 day buffer)
    refreshTokenExpiryTime = currentTime + (27 * 24 * 60 * 60 * 1000);

    System.debug('Token cache updated successfully');
    System.debug('Access token expires in: ' + expiresIn + ' seconds (8 hours)');
    System.debug('Refresh token expires in: 28 days');
  }

  /**
   * Refreshes an access token using the refresh token
   * @param refreshToken The refresh token to use
   * @return Map containing new access_token and refresh_token, or null if refresh failed
   */
  public static Map<String, Object> refreshAccessToken(String refreshToken) {
    String endpoint = AUTH_ENDPOINT + '/oauth/token';
    String method = 'POST';
    String contentType = 'application/x-www-form-urlencoded';

    // Build the refresh token request body
    String requestBody =
      'client_id=' +
      EncodingUtil.urlEncode(CLIENT_ID, 'UTF-8') +
      '&client_secret=' +
      EncodingUtil.urlEncode(CLIENT_SECRET, 'UTF-8') +
      '&grant_type=refresh_token' +
      '&refresh_token=' +
      EncodingUtil.urlEncode(refreshToken, 'UTF-8');

    String responseBody;
    Integer statusCode;

    try {
      HttpRequest req = new HttpRequest();
      req.setEndpoint(endpoint);
      req.setMethod(method);
      req.setHeader('Content-Type', contentType);
      req.setBody(requestBody);
      req.setTimeout(120000); // 2 minute timeout

      Http http = new Http();
      HttpResponse res = http.send(req);
      responseBody = res.getBody();
      statusCode = res.getStatusCode();

      System.debug('ShareFile Refresh Token Response Status: ' + statusCode);
      System.debug('ShareFile Refresh Token Response Body: ' + responseBody);

      // Log to accumulator
      apiLogEntries.add('🔄 Token Refresh | Status: ' + statusCode);

      if (statusCode == 200) {
        Map<String, Object> authResponse = (Map<String, Object>) JSON.deserializeUntyped(
          responseBody
        );
        System.debug('Token refresh successful. New access token obtained.');
        return authResponse;
      } else {
        System.debug('Token refresh failed with status code: ' + statusCode);
        apiLogEntries.add('   ⚠️ Refresh failed: ' + responseBody.left(200));
        return null;
      }
    } catch (Exception e) {
      System.debug('Error during token refresh: ' + e.getMessage());
      apiLogEntries.add('   ❌ Exception: ' + e.getMessage());
      return null;
    }
  }

  /**
   * Authenticates with ShareFile OAuth2 API using Password Grant
   * @return Map containing access_token and other auth details, or null if failed
   */
  public static Map<String, Object> authenticate() {
    String endpoint = AUTH_ENDPOINT + '/oauth/token';
    String method = 'POST';
    String contentType = 'application/x-www-form-urlencoded';

    // Build the body as URL-encoded parameters
    String requestBody =
      'client_id=' +
      EncodingUtil.urlEncode(CLIENT_ID, 'UTF-8') +
      '&client_secret=' +
      EncodingUtil.urlEncode(CLIENT_SECRET, 'UTF-8') +
      '&grant_type=' +
      EncodingUtil.urlEncode(GRANT_TYPE, 'UTF-8') +
      '&username=' +
      EncodingUtil.urlEncode(USERNAME, 'UTF-8') +
      '&password=' +
      EncodingUtil.urlEncode(PASSWORD, 'UTF-8');

    String responseBody;
    Integer statusCode;

    try {
      HttpRequest req = new HttpRequest();
      req.setEndpoint(endpoint);
      req.setMethod(method);
      req.setHeader('Content-Type', contentType);
      req.setBody(requestBody);
      req.setTimeout(120000); // 2 minute timeout

      Http http = new Http();
      HttpResponse res = http.send(req);
      responseBody = res.getBody();
      statusCode = res.getStatusCode();

      System.debug('ShareFile Auth Response Status: ' + statusCode);
      System.debug('ShareFile Auth Response Body: ' + responseBody);

      // Log to accumulator
      apiLogEntries.add('🔐 Full Authentication | Status: ' + statusCode);

      // Check if authentication was successful
      if (statusCode == 200) {
        Map<String, Object> authResponse = (Map<String, Object>) JSON.deserializeUntyped(
          responseBody
        );
        System.debug('Authentication successful. Access token obtained.');
        return authResponse;
      } else {
        System.debug('Authentication failed with status code: ' + statusCode);
        apiLogEntries.add('   ⚠️ Auth failed: ' + responseBody.left(200));
        return null;
      }
    } catch (Exception e) {
      System.debug('Error during ShareFile authentication: ' + e.getMessage());
      apiLogEntries.add('   ❌ Exception: ' + e.getMessage());
      return null;
    }
  }
}