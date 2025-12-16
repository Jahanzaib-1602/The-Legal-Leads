public with sharing class LeadPhotoIDInvocable {

    public class Request {
        @InvocableVariable(required=true)
        public Id leadId;
    }

    public class Response {
        @InvocableVariable
        public String message;
    }

    @InvocableMethod(label='Download & Upload Photo ID (Async)')
    public static List<Response> invoke(List<Request> requests) {

        List<Response> results = new List<Response>();

        for (Request req : requests) {
            Response res = new Response();

            try {
                System.debug(' Enqueueing Queueable for Lead: ' + req.leadId);

                System.enqueueJob(new LeadPhotoIdQueueable(req.leadId));

                res.message = 'Queued Successfully for Lead: ' + req.leadId;
            } 
            catch (Exception ex) {
                res.message = 'Error enqueuing job: ' + ex.getMessage();
            }

            results.add(res);
        }

        return results;
    }
}