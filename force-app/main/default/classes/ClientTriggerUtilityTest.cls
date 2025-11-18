@isTest
public class ClientTriggerUtilityTest {
    
    private static final String VALID_CAMPAIGN_TYPE = 'PFAS';

    // Helper to create a Lead (Prospect)
    private static Lead createProspect(String phone, String email, String campaignType) {
        Lead lead = new Lead(
            LastName = 'Test Lead',
            Company = 'Test Co',
            Phone = phone,
            Email = email,
            Campaign_Type__c = campaignType
        );
        insert lead;
        return lead;
    }

    // Helper to create a Client__c
    private static Client__c createClient(String phone, String email, String campaignType, String plaidId, Boolean converted) {
        Client__c client = new Client__c(
            Name = 'Test Client',
            Phone__c = phone,
            Email__c = email,
            Campaign_Type__c = campaignType,
            Converted_from_Prospect__c = converted,
            Plaid_ID__c = plaidId
        );
        insert client;
        return client;
    }

    @isTest
    static void testCheckDuplicates_FlaggedByPhone() {
        String phone = '1234567890';
        String email = 'not_duplicate@example.com';

        createProspect(phone, 'other@example.com', VALID_CAMPAIGN_TYPE);
        Client__c client = createClient(phone, email, VALID_CAMPAIGN_TYPE, 'PL123', false);

        Test.startTest();
        ClientTriggerUtility.checkDuplicates(new List<Client__c>{ client });
        Test.stopTest();
    }

    @isTest
    static void testCheckDuplicates_FlaggedByEmail() {
        String phone = '0000000000';
        String email = 'dup@example.com';

        createProspect('9999999999', email, VALID_CAMPAIGN_TYPE);
        Client__c client = createClient(phone, email, VALID_CAMPAIGN_TYPE, 'PL124', false);

        Test.startTest();
        ClientTriggerUtility.checkDuplicates(new List<Client__c>{ client });
        Test.stopTest();
    }

    @isTest
    static void testNotifyForRecordings() {
        Client__c client = createClient('1111111111', 'notify@test.com', VALID_CAMPAIGN_TYPE, 'PL125', false);

        Test.startTest();
        ClientTriggerUtility.notifyForRecordings(new List<Client__c>{ client });
        Test.stopTest();
    }

    @isTest
    static void testUpdateDocumentVersionLink() {
        String plaidId = 'PL127';

        // Create a Lead to attach file to
        Lead lead = new Lead(
            LastName = 'Attachment Lead',
            Company = 'TestCo',
            Email = 'attach@test.com',
            Campaign_Type__c = VALID_CAMPAIGN_TYPE,
            Plaid_ID__c = plaidId
        );
        insert lead;

        // Create Attachment for that Lead
        Attachment att = new Attachment(
            Name = 'TestAttachment.pdf',
            Body = Blob.valueOf('Test content'),
            ParentId = lead.Id
        );
        insert att;

        Client__c client = createClient('3333333333', 'attach@test.com', VALID_CAMPAIGN_TYPE, plaidId, false);

        Test.startTest();
        Boolean result = ClientTriggerUtility.updateDocumentVersionLink(new List<Client__c>{ client });
        Test.stopTest();

        System.assert(result, 'Attachment should be cloned and linked');
    }

    @isTest
    static void testGetScheduleTime() {
        String cron = ClientTriggerUtility.getScheduleTime();
        System.debug('Generated Cron Expression: ' + cron);
        System.assert(cron.contains('?'), 'Cron string should contain ?');
    }
}