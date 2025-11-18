public class ImageToPdfController {
    public String imageData { 
        get {
            if (imageData == null) {
                String contentVersionId = ApexPages.currentPage().getParameters().get('cvId');
                if (contentVersionId != null) {
                    try {
                        ContentVersion cv = [
                            SELECT VersionData, Title 
                            FROM ContentVersion 
                            WHERE Id = :contentVersionId 
                            LIMIT 1
                        ];
                                              
                        String downloadUrl = '/sfc/servlet.shepherd/version/download/' + cv.Id;

                        imageData = '<html><body style="margin:0; padding:20px; font-family: Arial, sans-serif;">' +
                            '<h2 style="color: #333; margin-bottom: 20px; text-align: center;">ID Verification Document</h2>' +
                            '<img src="' + downloadUrl + '" ' +
                            'style="width: 550px; max-width:95%; height:auto; border:1px solid #ccc; display:block;"/>' +
                            '</body></html>';
                        
                    } catch (Exception e) {
                        System.debug('Error retrieving ContentVersion: ' + e.getMessage());
                        imageData = '<html><body><p>Image could not be loaded.</p></body></html>';
                    }
                } else {
                    imageData = '<html><body><p>No image specified.</p></body></html>';
                }
            }
            return imageData;
        }
        set;
    }
    
    public String getImageData() {
        return imageData;
    }
    
    private String getImageType(String fileName) {
        if (fileName.toLowerCase().contains('.png')) return 'png';
        if (fileName.toLowerCase().contains('.jpg') || fileName.toLowerCase().contains('.jpeg')) return 'jpeg';
        return 'jpeg'; // default
    }
}