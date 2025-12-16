public class GoogleDriveUrl {
public static String buildGoogleDownloadUrl(String rawUrl) {
    Pattern p = Pattern.compile('/d/([a-zA-Z0-9_-]+)');
    Matcher m = p.matcher(rawUrl);

    if (!m.find()) {
        throw new CalloutException('Invalid Google Drive URL');
    }

    return 'https://drive.google.com/uc?export=download&id=' + m.group(1);
}

   /* public static String extractFileId(String url) {

        Pattern p = Pattern.compile('/d/([a-zA-Z0-9-_]+)');
        Matcher m = p.matcher(url);

        return m.find() ? m.group(1) : null;
    }*/
}