global class MedicalProofInboundHandler implements Messaging.InboundEmailHandler {

    global Messaging.InboundEmailResult handleInboundEmail(
        Messaging.InboundEmail inboundEmail, 
        Messaging.InboundEnvelope envelope
    ) {
        Messaging.InboundEmailResult result = new Messaging.InboundEmailResult();
        result.success = false;

        try {
            System.debug('Inbound email from: ' + inboundEmail.fromAddress);

            // 1) Find the Lead by sender email
            List<Lead> leads = [
                SELECT Id, FirstName, LastName, Email, Medical_Record_Status__c, MRC_Received_Timestamp__c
                FROM Lead
                WHERE Email = :inboundEmail.fromAddress
                LIMIT 1
            ];

            if (leads.isEmpty()) {
                System.debug('No matching Lead found for sender: ' + inboundEmail.fromAddress);
                insert new Api_Log__c(
                    Endpoint__c      = 'MedicalProofInboundHandler',
                    Response_Code__c = 'No Lead',
                    Body__c          = 'From: ' + inboundEmail.fromAddress,
                    Response_Body__c = 'No matching Lead found'
                );
                return result;
            }

            Lead matchedLead = leads[0];
            System.debug('Matched Lead: ' + matchedLead.Id);

            List<ContentVersion> contentVersions = new List<ContentVersion>();
            Integer counter = 1;

            // 2) Binary attachments
            if (inboundEmail.binaryAttachments != null) {
                for (Messaging.InboundEmail.BinaryAttachment ba : inboundEmail.binaryAttachments) {
                    if (ba.body != null && ba.body.size() > 0) {

                        // Determine file extension
                        String extension = '.pdf';
                        if (ba.fileName != null && ba.fileName.contains('.')) {
                            extension = ba.fileName.substring(ba.fileName.lastIndexOf('.'));
                        }

                        // Build naming convention
                        String title = 'Medical Record Proof - ' + counter + ' - ' 
                                     + matchedLead.FirstName + ' ' + matchedLead.LastName + ' [Email]';
                        String fileName = title.replaceAll('[^a-zA-Z0-9\\- ]', '') + extension;

                        ContentVersion cv = new ContentVersion();
                        cv.Title        = title;
                        cv.PathOnClient = fileName;
                        cv.VersionData  = ba.body;
                        contentVersions.add(cv);

                        System.debug('Prepared Binary CV - Title: ' + cv.Title + 
                                     ', PathOnClient: ' + cv.PathOnClient);
                        counter++;
                    }
                }
            }

            // 3) Text attachments
            if (inboundEmail.textAttachments != null) {
                for (Messaging.InboundEmail.TextAttachment ta : inboundEmail.textAttachments) {
                    if (ta.body != null && ta.body.length() > 0) {

                        String extension = '.txt';
                        if (ta.fileName != null && ta.fileName.contains('.')) {
                            extension = ta.fileName.substring(ta.fileName.lastIndexOf('.'));
                        }

                        String title = 'Medical Record Proof - ' + counter + ' - ' 
                                     + matchedLead.FirstName + ' ' + matchedLead.LastName + ' [Email]';
                        String fileName = title.replaceAll('[^a-zA-Z0-9\\- ]', '') + extension;

                        ContentVersion cv = new ContentVersion();
                        cv.Title        = title;
                        cv.PathOnClient = fileName;
                        cv.VersionData  = Blob.valueOf(ta.body);
                        contentVersions.add(cv);

                        System.debug('Prepared Text CV - Title: ' + cv.Title + 
                                     ', PathOnClient: ' + cv.PathOnClient);
                        counter++;
                    }
                }
            }

            // 4) Capture only claimant's reply from email body (text-only support)
            String bodyText = inboundEmail.plainTextBody;
            if (String.isBlank(bodyText)) {
                bodyText = inboundEmail.htmlBody;
            }

            if (!String.isBlank(bodyText)) {

                // Remove inline images like [image: image.png]
                bodyText = bodyText.replaceAll('\\[image: .*?\\]', '');

                // Strip reply history by common markers
                List<String> splitMarkers = new List<String>{ 'On ', 'From:', 'Sent:', 'To:', 'wrote:', '>' };
                Integer firstMarkerIndex = bodyText.length();
                for (String marker : splitMarkers) {
                    Integer idx = bodyText.indexOf(marker);
                    if (idx > 0 && idx < firstMarkerIndex) {
                        firstMarkerIndex = idx;
                    }
                }
                if (firstMarkerIndex < bodyText.length()) {
                    bodyText = bodyText.substring(0, firstMarkerIndex).trim();
                }

                // Remove signatures starting with "--"
                bodyText = bodyText.replaceAll('(?i)--\\s*\\n.*', '');

                // Prepend heading
                String heading = 'Medical Record Proof - ' 
                               + matchedLead.FirstName + ' ' + matchedLead.LastName + '\n\n';
                bodyText = heading + bodyText.trim();

                // Save the body as a ContentVersion (this covers text-only replies)
                String title = 'Medical Record Proof - Body - ' 
                             + matchedLead.FirstName + ' ' + matchedLead.LastName + ' [Email]';
                String fileName = title.replaceAll('[^a-zA-Z0-9\\- ]', '') + '.txt';

                ContentVersion cv = new ContentVersion();
                cv.Title        = title;
                cv.PathOnClient = fileName;
                cv.VersionData  = Blob.valueOf(bodyText);
                contentVersions.add(cv);

                System.debug('Prepared Body CV - Title: ' + cv.Title + ', PathOnClient: ' + cv.PathOnClient);
                counter++;
            }

            // 5) Insert ContentVersions and link to Lead
            if (!contentVersions.isEmpty()) {
                insert contentVersions;
                System.debug('Inserted ' + contentVersions.size() + ' ContentVersions');

                // Query back to get ContentDocumentIds
                Set<Id> cvIds = new Map<Id, ContentVersion>(contentVersions).keySet();
                List<ContentVersion> insertedCVs = [
                    SELECT Id, ContentDocumentId, Title 
                    FROM ContentVersion 
                    WHERE Id IN :cvIds
                ];

                List<ContentDocumentLink> cdlList = new List<ContentDocumentLink>();
                for (ContentVersion cv : insertedCVs) {
                    ContentDocumentLink cdl = new ContentDocumentLink();
                    cdl.ContentDocumentId = cv.ContentDocumentId;
                    cdl.LinkedEntityId    = matchedLead.Id;
                    cdl.ShareType         = 'V';
                    cdl.Visibility        = 'AllUsers';
                    cdlList.add(cdl);

                    System.debug('Prepared CDL for Doc: ' + cv.ContentDocumentId + 
                                 ' linked to Lead: ' + matchedLead.Id);
                }

                insert cdlList;
                System.debug('Linked ' + cdlList.size() + ' files to Lead');

                insert new Api_Log__c(
                    Endpoint__c      = 'MedicalProofInboundHandler',
                    Response_Code__c = 'Success',
                    Body__c          = 'From: ' + inboundEmail.fromAddress,
                    Response_Body__c = 'Saved ' + contentVersions.size() + ' Med Rec file(s) to Lead ' + matchedLead.Id
                );

            } else {
                System.debug('No valid attachments or body content found.');
                insert new Api_Log__c(
                    Endpoint__c      = 'MedicalProofInboundHandler',
                    Response_Code__c = 'No Attachments',
                    Body__c          = 'From: ' + inboundEmail.fromAddress,
                    Response_Body__c = 'Email contained no valid attachments or body content'
                );
            }

            // 6) ALWAYS try to stamp the Lead after successful processing
            try {
                if (matchedLead.MRC_Received_Timestamp__c == null) {
                    matchedLead.MRC_Received_Timestamp__c = System.now(); // first reply only
                }

                //  Make sure this EXACT value exists in the Medical_Record_Status__c picklist
                matchedLead.Medical_Record_Status__c = 'Client Doc In';

                System.debug(
                    'About to update Lead ' + matchedLead.Id +
                    ' | MRC_Received_Timestamp__c=' + String.valueOf(matchedLead.MRC_Received_Timestamp__c) +
                    ' | Medical_Record_Status__c=' + matchedLead.Medical_Record_Status__c
                );

                update matchedLead;
                System.debug('Updated Lead ' + matchedLead.Id + ' with MRC timestamp and status.');

            } catch (DmlException d) {
                System.debug('Failed to update Lead from inbound email: ' + d.getMessage());
                insert new Api_Log__c(
                    Endpoint__c      = 'MedicalProofInboundHandler',
                    Response_Code__c = 'Lead Update Error',
                    Body__c          = 'From: ' + inboundEmail.fromAddress,
                    Response_Body__c = d.getMessage()
                );
            }

            result.success = true;

        } catch (Exception e) {
            System.debug('Error processing inbound email: ' + e.getMessage());
            insert new Api_Log__c(
                Endpoint__c      = 'MedicalProofInboundHandler',
                Response_Code__c = 'Error',
                Body__c          = 'From: ' + inboundEmail.fromAddress,
                Response_Body__c = e.getMessage()
            );

            // Still mark success so email is not re-queued endlessly
            result.success = true;
        }

        return result;
    }
}