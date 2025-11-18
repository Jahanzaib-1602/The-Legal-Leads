@isTest
public class ImageToPdfControllerTest {

    @isTest
    static void testWithValidContentVersion() {
        // Create dummy content version
        ContentVersion cv = new ContentVersion(
            Title = 'test_image.jpg',
            PathOnClient = 'test_image.jpg',
            VersionData = Blob.valueOf('dummy image content')
        );
        insert cv;

        // Fetch the ContentVersion Id from the inserted record
        ContentVersion insertedCv = [SELECT Id FROM ContentVersion WHERE Id = :cv.Id LIMIT 1];

        // Set the VF page parameter to simulate ?cvId=xxxx
        Test.setCurrentPageReference(new PageReference('/apex/ImageToPdf'));
        ApexPages.currentPage().getParameters().put('cvId', insertedCv.Id);

        // Instantiate the controller and trigger lazy loading
        ImageToPdfController controller = new ImageToPdfController();
        String html = controller.getImageData();

        System.assertNotEquals(null, html);
        System.assert(html.contains('/sfc/servlet.shepherd/version/download/' + insertedCv.Id), 'Download URL should be in HTML');
        System.assert(html.contains('<img'), 'Should contain image tag');
        System.assert(html.contains('ID Verification Document'), 'Should contain title');


    }

    @isTest
    static void testWithInvalidContentVersionId() {
        // Set invalid parameter
        Test.setCurrentPageReference(new PageReference('/apex/ImageToPdf'));
        ApexPages.currentPage().getParameters().put('cvId', 'invalidId');

        ImageToPdfController controller = new ImageToPdfController();
        String html = controller.getImageData();

        System.assertNotEquals(null, html);
        System.assert(html.contains('Image could not be loaded'), 'Should show error message');
    }

    @isTest
    static void testWithoutContentVersionId() {
        Test.setCurrentPageReference(new PageReference('/apex/ImageToPdf'));

        ImageToPdfController controller = new ImageToPdfController();
        String html = controller.getImageData();

        System.assertNotEquals(null, html);
        System.assert(html.contains('No image specified'), 'Should handle missing ID');
    }

   /* @isTest
    static void testImageTypeDetection() {
        Test.startTest();
        ImageToPdfController controller = new ImageToPdfController();
        // Using reflection because getImageType is private
        System.assertEquals('jpeg', Test.invokePrivateMethod(controller, 'getImageType', new List<Object>{'test.jpg'}));
        System.assertEquals('jpeg', Test.invokePrivateMethod(controller, 'getImageType', new List<Object>{'test.jpeg'}));
        System.assertEquals('png', Test.invokePrivateMethod(controller, 'getImageType', new List<Object>{'test.png'}));
        Test.stopTest();
    }*/
}