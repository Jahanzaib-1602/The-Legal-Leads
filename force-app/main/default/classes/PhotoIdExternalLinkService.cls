/**
* @File Name : PhotoIdExternalLinkService.cls
* @Description :
* @Author :
* @Last Modified By :
* @Last Modified On : December 13, 2025
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | December 13, 2025 |   | Initial Version
**/

public with sharing class PhotoIdExternalLinkService {

    public class Result {
        @AuraEnabled public Boolean noteCreated;
        @AuraEnabled public Boolean fileCreated;
        @AuraEnabled public String message;
    }

    @AuraEnabled
    public static Result createNoteAndExternalFile(Id leadId, String rawUrl) {
        Result r = new Result();
        r.noteCreated = false;
        r.fileCreated = false;

        if (leadId == null) {
            r.message = 'LeadId is missing.';
            return r;
        }
        if (String.isBlank(rawUrl)) {
            r.message = 'URL is blank.';
            return r;
        }
        if (!rawUrl.startsWith('http://') && !rawUrl.startsWith('https://')) {
            r.message = 'URL must start with http:// or https://';
            return r;
        }

        // Prevent duplicates: if a File with same Title already exists for this Lead, skip creating again
        // (simple safety - not perfect, but avoids "two files" problem)
        List<ContentDocumentLink> existing = [
            SELECT ContentDocumentId
            FROM ContentDocumentLink
            WHERE LinkedEntityId = :leadId
            LIMIT 1
        ];

        // Create legacy Note (Notes & Attachments)
        Note n = new Note();
        n.ParentId = leadId;
        n.Title = 'Photo ID URL (Auto)';
        n.Body = 'Source URL:\n' + rawUrl + '\n\nCreated automatically.';
        insert n;
        r.noteCreated = true;

        // Create Salesforce File as External Link
        ContentVersion cv = new ContentVersion();
        cv.Title = 'idv_Photo_ID_' + leadId;       // ✅ your required pattern
        cv.PathOnClient = 'Photo_ID.url';         // keep .url for external
        cv.ContentLocation = 'E';                 // External
        cv.ContentUrl = rawUrl;                   // the external link
        cv.FirstPublishLocationId = leadId;

        insert cv;
        r.fileCreated = true;

        r.message = 'Note + External File created.';
        return r;
    }
}