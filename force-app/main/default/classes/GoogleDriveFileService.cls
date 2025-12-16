public with sharing class GoogleDriveFileService {

@AuraEnabled(cacheable=true)
public static String getLatestPhotoIdFile(Id leadId) {
try {
    // Query ContentDocumentLinks for the lead, but only ContentDocuments whose Title contains 'idv_'
    List<ContentDocumentLink> links = [
        SELECT ContentDocumentId, ContentDocument.Title, ContentDocument.CreatedDate
        FROM ContentDocumentLink
        WHERE LinkedEntityId = :leadId
        // AND ContentDocument.Title LIKE '%idv_%'
        ORDER BY ContentDocument.CreatedDate DESC
        LIMIT 1
    ];

    if (links.isEmpty()) {
        System.debug('No IDV ContentDocumentLink found for Lead ID: ' + leadId);
        return null;
    }

    // Get latest ContentVersion for that ContentDocument
    List<ContentVersion> cvs = [
        SELECT Id
        FROM ContentVersion
        WHERE ContentDocumentId = :links[0].ContentDocumentId
        AND IsLatest = TRUE
        ORDER BY VersionNumber DESC
        LIMIT 1
    ];

    if (cvs.isEmpty()) {
        System.debug('No ContentVersion found for ContentDocumentId: ' + links[0].ContentDocumentId);
        return null;
    }

    System.debug('Found IDV ContentVersion Id: ' + cvs[0].Id + ' for Lead: ' + leadId);
    return '/sfc/servlet.shepherd/version/renditionDownload?rendition=THUMB720BY480&versionId=' + cvs[0].Id;
    } catch (Exception e) {
        System.debug('Error in getLatestPhotoIdFile: ' + e.getMessage());
        System.debug('Stack Trace (getLatestPhotoIdFile): ' + e.getStackTraceString());
        return null;
    }
}

    private static final Integer MAX_BYTES = 5 * 1024 * 1024; // 5MB

    public static String downloadAndUploadDriveImage(Id leadId, String driveFileId, String provider) {

        // Build a URL that Tinify can fetch (public / pre-auth)
        String tinifySourceUrl = buildTinifySourceUrl(provider, driveFileId);

        // Try Tinify FIRST (for ALL providers including "direct")
        Blob finalBytes;
        try {
            finalBytes = tinifyCompressFromUrl(tinifySourceUrl);

            if (finalBytes != null && finalBytes.size() > MAX_BYTES) {
                finalBytes = tinifyResizeFitFromLastOutput(1600, 1600);
            }
        } catch (Exception e) {
            System.debug('Tinify failed, fallback. Reason: ' + e.getMessage());
            finalBytes = null;
        }

        // If Tinify failed, fallback to direct download (only if it looks safe)
        if (finalBytes == null) {

            // Try best-effort content-length check (if available)
            Integer len = tryHeadContentLength(tinifySourceUrl);
            if (len != null && len > MAX_BYTES) {
                return JSON.serialize(new Map<String, Object>{
                    'status' => 'TOO_LARGE',
                    'sizeMB' => (Decimal.valueOf(len) / (1024 * 1024)).setScale(2),
                    'message' => 'File > 5MB. Could not compress automatically. Please upload a smaller image.'
                });
            }

            // Download bytes
            finalBytes = httpGetBlobFollowRedirects(tinifySourceUrl);

            if (finalBytes == null) {
                return JSON.serialize(new Map<String, Object>{
                    'status' => 'FAILED',
                    'message' => 'Could not download file from the provided URL.'
                });
            }
        }

        //  Enforce final size (after Tinify or fallback)
        if (finalBytes.size() > MAX_BYTES) {
            Decimal mb = (Decimal.valueOf(finalBytes.size()) / (1024 * 1024)).setScale(2);
            return JSON.serialize(new Map<String, Object>{
                'status' => 'TOO_LARGE',
                'sizeMB' => mb,
                'message' => 'Even after compression, file is still > 5MB.'
            });
        }

        // 5Upload to Files
        ContentVersion cv = new ContentVersion();
        cv.Title = 'idv_Photo_ID_' + leadId;
        cv.PathOnClient = 'Photo_ID.jpg';
        cv.VersionData = finalBytes;
        cv.FirstPublishLocationId = leadId;
        insert cv;

        return cv.Id;
    }

    // URL resolver for Tinify source
    private static String buildTinifySourceUrl(String provider, String driveFileIdOrUrl) {

        if (String.isBlank(provider)) provider = 'direct';

      
        if (provider == 'google') {
            if (driveFileIdOrUrl != null && driveFileIdOrUrl.startsWith('http')) {
                return driveFileIdOrUrl;
            }
            return 'https://drive.google.com/uc?export=download&id=' + driveFileIdOrUrl;
        }


        if (provider == 'dropbox') {
            // driveFileIdOrUrl = FULL URL
            return normalizeDropboxUrl(driveFileIdOrUrl);
        }

        if (provider == 'onedrive') {
          
            try {
                String preAuth = getOneDrivePreAuthDownloadUrl(driveFileIdOrUrl);
                if (String.isNotBlank(preAuth)) return preAuth;
            } catch (Exception e) {
                System.debug('OneDrive preauth failed: ' + e.getMessage());
            }
            return driveFileIdOrUrl;
        }

        // direct / unknown URL
        return driveFileIdOrUrl;
    }

    private static String normalizeDropboxUrl(String url) {
        if (String.isBlank(url)) return url;

        // If already has dl= or raw=, keep it but ensure dl=1 if present as dl=0
        if (url.contains('dl=0')) return url.replace('dl=0', 'dl=1');
        if (url.contains('dl=1') || url.contains('raw=1')) return url;

        // Add dl=1
        return url + (url.contains('?') ? '&' : '?') + 'dl=1';
    }


    private static String lastTinifyOutputUrl;

    private static Blob tinifyCompressFromUrl(String sourceUrl) {
        lastTinifyOutputUrl = null;

        Http http = new Http();
        HttpRequest req = new HttpRequest();
        req.setEndpoint('callout:Tinify/shrink');
        req.setMethod('POST');
        req.setHeader('Content-Type', 'application/json');
        req.setTimeout(60000);
        req.setBody(JSON.serialize(new Map<String, Object>{
            'source' => new Map<String, Object>{ 'url' => sourceUrl }
        }));

        HttpResponse res = http.send(req);

        // if (res.getStatusCode() != 201 && res.getStatusCode() != 200) {
        //     throw new AuraHandledException('Tinify shrink failed. HTTP ' + res.getStatusCode() + ': ' + safeBody(res));
        // }
        if (res.getStatusCode() != 201 && res.getStatusCode() != 200) {
                throw new CalloutException(
                    'Tinify shrink failed. HTTP ' + res.getStatusCode() + ': ' + safeBody(res)
                );
            }



        String out = res.getHeader('Location'); // Tinify output URL
        if (String.isBlank(out)) {
            throw new AuraHandledException('Tinify missing Location header.');
        }

        lastTinifyOutputUrl = out;
        return tinifyDownloadOutput(out);
    }

    private static Blob tinifyResizeFitFromLastOutput(Integer w, Integer h) {
        if (String.isBlank(lastTinifyOutputUrl)) return null;

        Http http = new Http();
        HttpRequest req = new HttpRequest();

        String path = lastTinifyOutputUrl.replace('https://api.tinify.com', '');
        req.setEndpoint('callout:Tinify' + path);
        req.setMethod('POST');
        req.setHeader('Content-Type', 'application/json');
        req.setTimeout(60000);
        req.setBody(JSON.serialize(new Map<String, Object>{
            'resize' => new Map<String, Object>{
                'method' => 'fit',
                'width'  => w,
                'height' => h
            }
        }));

        HttpResponse res = http.send(req);
        if (res.getStatusCode() != 200) {
            throw new AuraHandledException('Tinify resize failed. HTTP ' + res.getStatusCode() + ': ' + safeBody(res));
        }

        return res.getBodyAsBlob(); // resize endpoint can return binary directly
    }

    private static Blob tinifyDownloadOutput(String fullOutputUrl) {
        Http http = new Http();
        HttpRequest req = new HttpRequest();

        String path = fullOutputUrl.replace('https://api.tinify.com', '');
        req.setEndpoint('callout:Tinify' + path);
        req.setMethod('GET');
        req.setTimeout(60000);

        HttpResponse res = http.send(req);
        if (res.getStatusCode() != 200) {
            throw new AuraHandledException('Tinify output download failed. HTTP ' + res.getStatusCode());
        }
        return res.getBodyAsBlob();
    }

    private static String safeBody(HttpResponse r) {
        String b = r.getBody();
        if (b == null) return '';
        return b.length() > 200 ? b.substring(0, 200) : b;
    }


    private static String getOneDrivePreAuthDownloadUrl(String sharingUrl) {

        String encoded = encodeSharingUrl(sharingUrl);

        // Resolve share -> driveItem (id + parentReference.driveId)
        Http http = new Http();
        HttpRequest r1 = new HttpRequest();
        r1.setEndpoint('callout:Microsoft_Graph/v1.0/shares/' + encoded + '/driveItem?$select=id,parentReference');
        r1.setMethod('GET');
        r1.setTimeout(60000);
        HttpResponse resp1 = http.send(r1);

        System.debug('Graph resolve status: ' + resp1.getStatusCode());
        System.debug('Graph resolve body: ' + resp1.getBody());
        // if (resp1.getStatusCode() != 200) {
        //     throw new AuraHandledException('Graph resolve failed. HTTP ' + resp1.getStatusCode());
        // }
        if (resp1.getStatusCode() != 200) {
            throw new CalloutException('Graph resolve failed. HTTP ' + resp1.getStatusCode() + ': ' + resp1.getBody());
        }


        Map<String, Object> di = (Map<String, Object>) JSON.deserializeUntyped(resp1.getBody());
        String itemId = (String) di.get('id');

        Map<String, Object> parentRef = (Map<String, Object>) di.get('parentReference');
        String driveId = parentRef == null ? null : (String) parentRef.get('driveId');

        if (String.isBlank(itemId) || String.isBlank(driveId)) {
            throw new AuraHandledException('Graph response missing driveId/itemId.');
        }

        // /content usually returns 302 with Location (pre-auth download URL)
        HttpRequest r2 = new HttpRequest();
        r2.setEndpoint('callout:Microsoft_Graph/v1.0/drives/' + driveId + '/items/' + itemId + '/content');
        r2.setMethod('GET');
        r2.setTimeout(60000);

        HttpResponse resp2 = http.send(r2);

        if (resp2.getStatusCode() == 302 || resp2.getStatusCode() == 301) {
            String loc = resp2.getHeader('Location');
            if (String.isBlank(loc)) throw new AuraHandledException('Graph redirect missing Location.');
            return loc;
        }

        throw new AuraHandledException('Graph /content did not redirect. HTTP ' + resp2.getStatusCode());
    }

    private static String encodeSharingUrl(String sharingUrl) {
        // Normalize: remove trailing spaces
        sharingUrl = sharingUrl == null ? null : sharingUrl.trim();

        // IMPORTANT: encode the URL before base64
        String urlEncoded = EncodingUtil.urlEncode(sharingUrl, 'UTF-8');

        String b64 = EncodingUtil.base64Encode(Blob.valueOf(urlEncoded));
        String b64url = b64.replace('+', '-').replace('/', '_').replace('=', '');
        return 'u!' + b64url;
    }


    // Generic HTTP helpers

    // private static Integer tryHeadContentLength(String url) {
    //     try {
    //         Http http = new Http();
    //         HttpRequest req = new HttpRequest();
    //         req.setEndpoint(url);
    //         req.setMethod('HEAD');
    //         req.setTimeout(60000);

    //         HttpResponse res = http.send(req);

    //         // follow one redirect
    //         if (res.getStatusCode() >= 300 && res.getStatusCode() < 400) {
    //             String loc = res.getHeader('Location');
    //             if (String.isNotBlank(loc)) {
    //                 HttpRequest req2 = new HttpRequest();
    //                 req2.setEndpoint(loc);
    //                 req2.setMethod('HEAD');
    //                 req2.setTimeout(60000);
    //                 res = http.send(req2);
    //             }
    //         }

    //         String len = res.getHeader('Content-Length');
    //         if (String.isNotBlank(len)) return Integer.valueOf(len);
    //     } catch (Exception e) {
    //         // ignore
    //     }
    //     return null;
    // }
    private static Integer tryHeadContentLength(String url) {
    try {
        Http http = new Http();
        String current = url;

        for (Integer i = 0; i < 10; i++) {
            HttpRequest req = new HttpRequest();
            req.setEndpoint(current);
            req.setMethod('HEAD');
            req.setTimeout(60000);

            HttpResponse res = http.send(req);

            Integer sc = res.getStatusCode();
            if (sc >= 300 && sc < 400) {
                String loc = res.getHeader('Location');
                System.debug('HEAD Redirect[' + i + '] ' + sc + ' -> ' + loc);
                if (String.isBlank(loc)) return null;

                if (loc.startsWith('/')) {
                    String base = current;
                    Integer idx = base.indexOf('/', 8);
                    base = (idx > 0) ? base.substring(0, idx) : base;
                    loc = base + loc;
                }

                current = loc;
                continue;
            }

            String len = res.getHeader('Content-Length');
            if (String.isNotBlank(len)) return Integer.valueOf(len);
            return null;
        }
    } catch (Exception e) {}
    return null;
}


    // private static Blob httpGetBlobFollowRedirects(String url) {
    //     Http http = new Http();
    //     HttpRequest req = new HttpRequest();
    //     req.setEndpoint(url);
    //     req.setMethod('GET');
    //     req.setTimeout(60000);

    //     HttpResponse res = http.send(req);

    //     // follow one redirect
    //     if (res.getStatusCode() >= 300 && res.getStatusCode() < 400) {
    //         String loc = res.getHeader('Location');
    //         if (String.isNotBlank(loc)) {
    //             HttpRequest req2 = new HttpRequest();
    //             req2.setEndpoint(loc);
    //             req2.setMethod('GET');
    //             req2.setTimeout(60000);
    //             res = http.send(req2);
    //         }
    //     }

    //     if (res.getStatusCode() != 200) {
    //         System.debug('Download failed: ' + res.getStatusCode());
    //         return null;
    //     }

    //     String ct = res.getHeader('Content-Type');
    //     if (String.isNotBlank(ct) && !ct.toLowerCase().startsWith('image/')) {
    //         return null;
    //     }

    //     return res.getBodyAsBlob();
    // }
    private static Blob httpGetBlobFollowRedirects(String url) {
    Http http = new Http();
    String current = url;

    for (Integer i = 0; i < 10; i++) { // follow up to 10 redirects
        HttpRequest req = new HttpRequest();
        req.setEndpoint(current);
        req.setMethod('GET');
        req.setTimeout(60000);

        HttpResponse res = http.send(req);

        Integer sc = res.getStatusCode();
        if (sc >= 300 && sc < 400) {
            String loc = res.getHeader('Location');
            System.debug('Redirect[' + i + '] ' + sc + ' -> ' + loc);

            if (String.isBlank(loc)) return null;

            // handle relative redirects
            if (loc.startsWith('/')) {
                // build absolute using current host
                String base = current;
                Integer idx = base.indexOf('/', 8); // after https://
                base = (idx > 0) ? base.substring(0, idx) : base;
                loc = base + loc;
            }

            current = loc;
            continue;
        }

        if (sc != 200) {
            System.debug('Download failed: ' + sc);
            return null;
        }

        String ct = res.getHeader('Content-Type');
        if (String.isNotBlank(ct) && !ct.toLowerCase().startsWith('image/')) {
            System.debug('Not an image. Content-Type=' + ct);
            return null;
        }

        return res.getBodyAsBlob();
    }

    System.debug('Too many redirects for url: ' + url);
    return null;
}

}