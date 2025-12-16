public class HttpUtil {

    public static Long tryGetContentLength(String url) {
        try {
            HttpRequest req = new HttpRequest();
            req.setEndpoint(url);
            req.setMethod('HEAD');
            req.setTimeout(120000);

            HttpResponse res = new Http().send(req);

            if (res.getStatusCode() >= 200 &&
                res.getStatusCode() < 400) {

                String len = res.getHeader('Content-Length');
                if (String.isNotBlank(len)) {
                    return Long.valueOf(len);
                }
            }
        } catch (Exception e) {
            // ignore
        }
        return null;
    }

   /* public static Blob getAsBlob(String url) {

        HttpRequest req = new HttpRequest();
        req.setEndpoint(url);
        req.setMethod('GET');
        req.setTimeout(120000);

        HttpResponse res = new Http().send(req);

        if (res.getStatusCode() >= 200 &&
            res.getStatusCode() < 300) {

            return res.getBodyAsBlob();
        }

        throw new CalloutException(
            'Download failed. HTTP ' + res.getStatusCode()
        );
    }*/
public static Blob getAsBlob(String url) {

    Http http = new Http();

    // ---- First request
    HttpRequest req = new HttpRequest();
    req.setEndpoint(url);
    req.setMethod('GET');
    req.setTimeout(120000);

    HttpResponse res = http.send(req);

    // ---- If Google sends redirect
    if (res.getStatusCode() == 303 || res.getStatusCode() == 302) {

        String redirectUrl = res.getHeader('Location');
        System.debug('➡ Redirect URL: ' + redirectUrl);

        if (String.isBlank(redirectUrl)) {
            throw new CalloutException('Redirect received but no Location header');
        }

        // ---- Second request to redirected URL
        HttpRequest redirectReq = new HttpRequest();
        redirectReq.setEndpoint(redirectUrl);
        redirectReq.setMethod('GET');
        redirectReq.setTimeout(120000);
        HttpResponse redirectRes = http.send(redirectReq);

        if (redirectRes.getStatusCode() >= 200 &&
            redirectRes.getStatusCode() < 300) {

            return redirectRes.getBodyAsBlob();
        }

        throw new CalloutException(
            'Redirect download failed. HTTP ' +
            redirectRes.getStatusCode()
        );
    }

    // ---- Normal success
    if (res.getStatusCode() >= 200 && res.getStatusCode() < 300) {
        return res.getBodyAsBlob();
    }

    throw new CalloutException(
        'Download failed. HTTP ' + res.getStatusCode()
    );
}

}