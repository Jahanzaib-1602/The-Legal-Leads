@isTest
private class EmailAttachmentUtilTest {
  @TestSetup
  static void setupTestData() {
    // Create test Clients
    Client__c testClient = new Client__c(Name = 'Test Client');
    insert testClient;

    // Create test Attachments with different file names
    Attachment attachment1 = new Attachment(
      Name = 'Retainer Agreement.pdf',
      Body = Blob.valueOf('Test Retainer Content'),
      ParentId = testClient.Id
    );

    Attachment attachment2 = new Attachment(
      Name = 'Disclaimer Document.pdf',
      Body = Blob.valueOf('Test Disclaimer Content'),
      ParentId = testClient.Id
    );

    Attachment attachment3 = new Attachment(
      Name = 'idv_verification.pdf',
      Body = Blob.valueOf('Test IDV Content'),
      ParentId = testClient.Id
    );

    Attachment attachment4 = new Attachment(
      Name = 'Unrelated Document.pdf',
      Body = Blob.valueOf('This should not be included'),
      ParentId = testClient.Id
    );

    insert new List<Attachment>{ attachment1, attachment2, attachment3, attachment4 };

    // Create ContentVersion records
    ContentVersion cv1 = new ContentVersion(
      Title = 'Retainer Document',
      PathOnClient = 'Retainer.pdf',
      VersionData = Blob.valueOf('Test Content Version 1')
    );

    ContentVersion cv2 = new ContentVersion(
      Title = 'Disclaimer Notice',
      PathOnClient = 'Disclaimer.pdf',
      VersionData = Blob.valueOf('Test Content Version 2')
    );

    ContentVersion cv3 = new ContentVersion(
      Title = 'idv_proof',
      PathOnClient = 'idv.pdf',
      VersionData = Blob.valueOf('Test Content Version 3')
    );

    ContentVersion cv4 = new ContentVersion(
      Title = 'Unrelated Content',
      PathOnClient = 'other.pdf',
      VersionData = Blob.valueOf('This should not be included')
    );

    insert new List<ContentVersion>{ cv1, cv2, cv3, cv4 };

    // Link ContentDocuments to the Client
    List<ContentDocument> documents = [
      SELECT Id
      FROM ContentDocument
      WHERE Title IN ('Retainer Document', 'Disclaimer Notice', 'idv_proof', 'Unrelated Content')
    ];

    List<ContentDocumentLink> links = new List<ContentDocumentLink>();
    for (ContentDocument doc : documents) {
      ContentDocumentLink link = new ContentDocumentLink(
        LinkedEntityId = testClient.Id,
        ContentDocumentId = doc.Id,
        ShareType = 'V'
      );
      links.add(link);
    }

    insert links;
  }

  @isTest
  static void testSendEmailAttachment() {
    // Get the test client ID
    Id clientId = [SELECT Id FROM Client__c WHERE Name = 'Test Client' LIMIT 1].Id;

    // Create the input for the method
    EmailAttachmentUtil.FlowInput input = new EmailAttachmentUtil.FlowInput();
    input.clientId = clientId;

    Test.startTest();
    // Call the method
    List<EmailAttachmentUtil.FlowOutput> outputs = EmailAttachmentUtil.sendEmailAttachment(
      new List<EmailAttachmentUtil.FlowInput>{ input }
    );
    Test.stopTest();

    // Assertions
    System.assertNotEquals(null, outputs, 'Output should not be null');
    System.assertEquals(1, outputs.size(), 'There should be 1 output');

    // Verify attachment IDs are included
    String attachmentIds = outputs[0].attachmentIds;
    System.assertNotEquals('', attachmentIds, 'Attachment IDs should not be empty');

    // Check that expected attachment IDs are in the output
    List<Attachment> expectedAttachments = [
      SELECT Id
      FROM Attachment
      WHERE
        ParentId = :clientId
        AND (Name LIKE '%Retainer%'
        OR Name LIKE '%Disclaimer%'
        OR Name LIKE '%idv_%')
    ];

    for (Attachment att : expectedAttachments) {
      System.assert(
        attachmentIds.contains(att.Id),
        'Output should contain attachment ID: ' + att.Id
      );
    }
  }

  @isTest
  static void testNoMatchingAttachments() {
    // Create client with no matching attachments
    Client__c client = new Client__c(Name = 'Empty Client');
    insert client;

    // Create input
    EmailAttachmentUtil.FlowInput input = new EmailAttachmentUtil.FlowInput();
    input.clientId = client.Id;

    Test.startTest();
    List<EmailAttachmentUtil.FlowOutput> outputs = EmailAttachmentUtil.sendEmailAttachment(
      new List<EmailAttachmentUtil.FlowInput>{ input }
    );
    Test.stopTest();

    // Verify empty result
    System.assertNotEquals(null, outputs, 'Output should not be null');
    System.assertEquals(1, outputs.size(), 'There should be 1 output');
    System.assertEquals('', outputs[0].attachmentIds, 'Attachment IDs should be empty');
  }

  @isTest
  static void testMultipleInputs() {
    // Create two clients
    Client__c client1 = new Client__c(Name = 'Client 1');
    Client__c client2 = new Client__c(Name = 'Client 2');
    insert new List<Client__c>{ client1, client2 };

    // Create attachments for each client
    Attachment att1 = new Attachment(
      Name = 'Retainer for Client 1.pdf',
      Body = Blob.valueOf('Content 1'),
      ParentId = client1.Id
    );

    Attachment att2 = new Attachment(
      Name = 'Retainer for Client 2.pdf',
      Body = Blob.valueOf('Content 2'),
      ParentId = client2.Id
    );

    insert new List<Attachment>{ att1, att2 };

    // Create inputs
    List<EmailAttachmentUtil.FlowInput> inputs = new List<EmailAttachmentUtil.FlowInput>();

    EmailAttachmentUtil.FlowInput input1 = new EmailAttachmentUtil.FlowInput();
    input1.clientId = client1.Id;
    inputs.add(input1);

    EmailAttachmentUtil.FlowInput input2 = new EmailAttachmentUtil.FlowInput();
    input2.clientId = client2.Id;
    inputs.add(input2);

    Test.startTest();
    List<EmailAttachmentUtil.FlowOutput> outputs = EmailAttachmentUtil.sendEmailAttachment(inputs);
    Test.stopTest();

    // Verify results
    System.assertEquals(2, outputs.size(), 'There should be 2 outputs');
    System.assert(
      outputs[0].attachmentIds.contains(att1.Id),
      'First output should contain first attachment'
    );
    System.assert(
      outputs[1].attachmentIds.contains(att2.Id),
      'Second output should contain second attachment'
    );
  }
    
    
    @isTest
static void testWithImageContentVersionConvertedToPdf() {
    // Create test client
    Client__c client = new Client__c(Name = 'PDF Convert Client');
    insert client;

    // Create ContentVersion (not a PDF, will trigger conversion)
    ContentVersion imageCV = new ContentVersion(
        Title = 'idv_test_image',
        PathOnClient = 'idv_test_image.jpg',
        VersionData = Blob.valueOf('fake image content')
    );
    insert imageCV;

    // Link to client
    Id docId = [SELECT ContentDocumentId FROM ContentVersion WHERE Id = :imageCV.Id].ContentDocumentId;

    ContentDocumentLink link = new ContentDocumentLink(
        LinkedEntityId = client.Id,
        ContentDocumentId = docId,
        ShareType = 'V'
    );
    insert link;

    // Setup input
    EmailAttachmentUtil.FlowInput input = new EmailAttachmentUtil.FlowInput();
    input.clientId = client.Id;

    Test.startTest();
    List<EmailAttachmentUtil.FlowOutput> outputs = EmailAttachmentUtil.sendEmailAttachment(
        new List<EmailAttachmentUtil.FlowInput>{ input }
    );
    Test.stopTest();

    System.assertEquals(1, outputs.size(), 'Should return one output');
    //System.assert(outputs[0].attachmentIds.contains('069'), 'Should include a ContentVersion ID');
}

    
    
    @isTest
static void testWithIdvPdfNoConversion() {
    Client__c client = new Client__c(Name = 'Already PDF Client');
    insert client;

    ContentVersion pdfCV = new ContentVersion(
    Title = 'idv_file',                       // Optional title
    PathOnClient = 'idv_file.pdf',            // Determines file extension
    VersionData = Blob.valueOf('fake content') // Required blob content
);

    insert pdfCV;

    Id docId = [SELECT ContentDocumentId FROM ContentVersion WHERE Id = :pdfCV.Id].ContentDocumentId;

    insert new ContentDocumentLink(
        LinkedEntityId = client.Id,
        ContentDocumentId = docId,
        ShareType = 'V'
    );

    EmailAttachmentUtil.FlowInput input = new EmailAttachmentUtil.FlowInput();
    input.clientId = client.Id;

    Test.startTest();
    List<EmailAttachmentUtil.FlowOutput> outputs = EmailAttachmentUtil.sendEmailAttachment(
        new List<EmailAttachmentUtil.FlowInput>{ input }
    );
    Test.stopTest();

    System.assertEquals(1, outputs.size());
    System.assert(outputs[0].attachmentIds.contains(pdfCV.Id), 'Should include original PDF ID');
}

    
  /*  
    @isTest
static void testImageTooLargeSkipsConversion() {
    Client__c client = new Client__c(Name = 'Large Image Client');
    insert client;

    // Create a large fake blob (>12MB)
    

    Blob largeBlob = Blob.valueOf('a');
    for (Integer i = 0; i < 24; i++) {
        largeBlob = Blob.concat(largeBlob, largeBlob); // double size each time
    }

	String largeString = '';
while (largeString.length() < 13000000) { // >13MB
    largeString += 'x';
}
Blob largeBlob = Blob.valueOf(largeString);

    

    ContentVersion bigImageCV = new ContentVersion(
        Title = 'idv_large_image',
        PathOnClient = 'idv_large.jpg',
        VersionData = largeBlob
    );
    insert bigImageCV;

    Id docId = [SELECT ContentDocumentId FROM ContentVersion WHERE Id = :bigImageCV.Id].ContentDocumentId;

    insert new ContentDocumentLink(
        LinkedEntityId = client.Id,
        ContentDocumentId = docId,
        ShareType = 'V'
    );

    EmailAttachmentUtil.FlowInput input = new EmailAttachmentUtil.FlowInput();
    input.clientId = client.Id;

    Test.startTest();
    List<EmailAttachmentUtil.FlowOutput> outputs = EmailAttachmentUtil.sendEmailAttachment(
        new List<EmailAttachmentUtil.FlowInput>{ input }
    );
    Test.stopTest();

    System.assert(outputs[0].attachmentIds.contains(bigImageCV.Id), 'Should fallback to original image ID');
}

    */
    
    
    @isTest
static void testNoContentDocumentLinks() {
    Client__c client = new Client__c(Name = 'No Docs Client');
    insert client;

    EmailAttachmentUtil.FlowInput input = new EmailAttachmentUtil.FlowInput();
    input.clientId = client.Id;

    Test.startTest();
    List<EmailAttachmentUtil.FlowOutput> outputs = EmailAttachmentUtil.sendEmailAttachment(
        new List<EmailAttachmentUtil.FlowInput>{ input }
    );
    Test.stopTest();

    System.assertEquals(1, outputs.size(), 'Should return one output');
    System.assertEquals('', outputs[0].attachmentIds, 'No attachments or content versions expected');
}

    
    @isTest
static void testGetEmailReadyContentVersionsNoIdv() {
    Client__c client = new Client__c(Name = 'No IDV Client');
    insert client;

    ContentVersion cv1 = new ContentVersion(
        Title = 'Retainer Agreement',
        PathOnClient = 'retainer.pdf',
        VersionData = Blob.valueOf('retainer content')
    );
    insert cv1;

    Id docId1 = [SELECT ContentDocumentId FROM ContentVersion WHERE Id = :cv1.Id].ContentDocumentId;

    insert new ContentDocumentLink(
        LinkedEntityId = client.Id,
        ContentDocumentId = docId1,
        ShareType = 'V'
    );

    List<ContentVersion> cvs = EmailAttachmentUtil.getEmailReadyContentVersions(client.Id);

    System.assert(cvs.size() > 0, 'Should return at least general docs');
    Boolean hasIdv = false;
    for (ContentVersion cv : cvs) {
        if (cv.Title != null && cv.Title.toLowerCase().contains('idv_')) {
            hasIdv = true;
        }
    }
    System.assertEquals(false, hasIdv, 'Should not have any IDV content versions');
}

    
    @isTest
static void testGetContentVersionsNoLinks() {
    Client__c client = new Client__c(Name = 'No Links Client');
    insert client;

    List<ContentVersion> cvs = EmailAttachmentUtil.getContentVersions(client.Id);

    //System.assertNotNull(cvs, 'Should return a list');
    System.assertEquals(0, cvs.size(), 'Should be empty when no ContentDocumentLinks found');
}

    
    @isTest
static void testGetAttachmentsExcludesGhostDisclaimer() {
    Client__c client = new Client__c(Name = 'Exclude Test Client');
    insert client;

    Attachment att1 = new Attachment(
        Name = 'Disclaimer_TestJohn_C._Test.pdf',
        Body = Blob.valueOf('Ghost Disclaimer'),
        ParentId = client.Id
    );

    Attachment att2 = new Attachment(
        Name = 'Retainer Document.pdf',
        Body = Blob.valueOf('Retainer Content'),
        ParentId = client.Id
    );

    insert new List<Attachment>{att1, att2};

    // Use TestVisible or temporarily make getAttachments public/protected
    List<Attachment> results = EmailAttachmentUtil.getAttachments(client.Id);

    // The ghost disclaimer should be excluded
    Boolean containsGhost = false;
    for (Attachment att : results) {
        if (att.Name == 'Disclaimer_TestJohn_C._Test.pdf') {
            containsGhost = true;
        }
    }
    System.assertEquals(false, containsGhost, 'Should exclude ghost Disclaimer_TestJohn_C._Test.pdf');

    System.assert(results.size() == 1, 'Should only include 1 valid attachment');
}

    
@isTest
static void testGetImageType() {
    System.assertEquals('png', EmailAttachmentUtil.getImageType('test.PNG'));
    System.assertEquals('jpeg', EmailAttachmentUtil.getImageType('photo.JPG'));
    System.assertEquals('jpeg', EmailAttachmentUtil.getImageType('photo.jpeg'));
    System.assertEquals('jpeg', EmailAttachmentUtil.getImageType('unknown.bmp')); // default case
}
    
    
    
    
    
    
    
    
}