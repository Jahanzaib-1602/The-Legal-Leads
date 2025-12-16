public class FileUrlUtil {

    public static FileUrlInfo parse(String rawUrl) {

        FileUrlInfo info = new FileUrlInfo();
        info.provider = 'unknown';
        info.extension = 'bin';
        info.downloadUrl = rawUrl;

        if (rawUrl.contains('drive.google.com')) {
            info.provider = 'google';
            String fileId = GoogleDriveUrl.buildGoogleDownloadUrl(rawUrl);
            info.downloadUrl =
                'https://drive.google.com/uc?export=download&id=' + fileId;
            info.extension = 'jpg';

        } else if (rawUrl.contains('dropbox.com')) {
            info.provider = 'dropbox';
            info.downloadUrl = rawUrl.replace('?dl=0', '?dl=1');
            info.extension = 'jpg';
        }

        return info;
    }
}