@IsTest
private class LeadPhotoIDInvocableTest {

    private static Lead makeLead() {
        Lead l = new Lead(LastName='Test', Company='TestCo');
        insert l;
        return l;
    }
    @IsTest
    static void testInvoke_leadIdNull_stillQueues() {
        LeadPhotoIDInvocable.Request r = new LeadPhotoIDInvocable.Request();
        r.leadId = null;
    
        Test.startTest();
        List<LeadPhotoIDInvocable.Response> resp =
            LeadPhotoIDInvocable.invoke(new List<LeadPhotoIDInvocable.Request>{ r });
        Test.stopTest();
    
        System.assertEquals(1, resp.size());
        System.assert(resp[0].message != null && resp[0].message.contains('Queued Successfully'),
            'leadId=null still queues with current code');
    }
    
    @IsTest
    static void testInvoke_nullRequestElement_hitsCatch() {
        Test.startTest();
        // This will cause NullPointer on req.leadId inside try -> goes to catch
        List<LeadPhotoIDInvocable.Response> resp =
            LeadPhotoIDInvocable.invoke(new List<LeadPhotoIDInvocable.Request>{ null });
        Test.stopTest();
    
        System.assertEquals(1, resp.size());
        System.assert(resp[0].message != null && resp[0].message.startsWith('Error enqueuing job:'),
            'Should return error message when request object itself is null');
    }

    @IsTest
    static void testInvoke_success_enqueuesJob() {
        Lead l = makeLead();

        LeadPhotoIDInvocable.Request r = new LeadPhotoIDInvocable.Request();
        r.leadId = l.Id;

        Test.startTest();
        List<LeadPhotoIDInvocable.Response> resp =
            LeadPhotoIDInvocable.invoke(new List<LeadPhotoIDInvocable.Request>{ r });
        Test.stopTest();

        System.assertEquals(1, resp.size());
        System.assert(resp[0].message != null && resp[0].message.contains('Queued Successfully'),
            'Should return queued success message');

        // Optional but useful: verify a Queueable job was created
        Integer jobs = [
            SELECT COUNT()
            FROM AsyncApexJob
            WHERE JobType = 'Queueable'
        ];
        System.assert(jobs > 0, 'Expected at least one Queueable AsyncApexJob');
    }

    @IsTest
    static void testInvoke_multipleRequests_returnsMultipleResponses() {
        Lead l1 = makeLead();
        Lead l2 = makeLead();

        LeadPhotoIDInvocable.Request r1 = new LeadPhotoIDInvocable.Request();
        r1.leadId = l1.Id;

        LeadPhotoIDInvocable.Request r2 = new LeadPhotoIDInvocable.Request();
        r2.leadId = l2.Id;

        Test.startTest();
        List<LeadPhotoIDInvocable.Response> resp =
            LeadPhotoIDInvocable.invoke(new List<LeadPhotoIDInvocable.Request>{ r1, r2 });
        Test.stopTest();

        System.assertEquals(2, resp.size());
        System.assert(resp[0].message.contains('Queued Successfully'));
        System.assert(resp[1].message.contains('Queued Successfully'));
    }
}