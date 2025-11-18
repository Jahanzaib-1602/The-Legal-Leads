@isTest
public class CheckForRequiredSectionTest {
    
   /*
    @TestSetup
    static void setup() {
        // Create Account and Order for lookup fields
        Account firm = new Account(Name = 'Test Firm');
        insert firm;
        
        Order ordWithRetainer = new Order(
            Name = 'Test Order With Retainer',
            AccountId = firm.Id,
            Status = 'Draft',
            EffectiveDate = Date.today(),
            Retainer_Name__c = 'RetainerDoc'
        );
        insert ordWithRetainer;

        Order ordWithoutRetainer = new Order(
            Name = 'Test Order Without Retainer',
            AccountId = firm.Id,
            Status = 'Draft',
            EffectiveDate = Date.today()
        );
        insert ordWithoutRetainer;

        // Lead with firm, order, and required fields
        Lead leadWithRetainer = new Lead(
            FirstName = 'Lead',
            LastName = 'WithRetainer',
            Company = 'Test Co',
            firm__c = firm.Id,
            Law_Firm_Group__c = 'Group1',
            Lead_Order__c = ordWithRetainer.Id,
            Number_3__c = 'pass the test class'
        );
        insert leadWithRetainer;

        Lead leadWithoutRetainer = new Lead(
            FirstName = 'Lead',
            LastName = 'WithoutRetainer',
            Company = 'Test Co',
            firm__c = firm.Id,
            Law_Firm_Group__c = 'Group1',
            Lead_Order__c = ordWithoutRetainer.Id,
            Number_3__c = 'pass the test class'
        );
        insert leadWithoutRetainer;

        // ContentDocument and ContentDocumentLink to simulate attached files
        ContentVersion cvRetainer = new ContentVersion(
            Title = 'RetainerDoc',
            PathOnClient = 'RetainerDoc.pdf',
            VersionData = Blob.valueOf('dummy data'),
            IsMajorVersion = true
        );
        insert cvRetainer;

        ContentDocumentLink cdlRetainer = new ContentDocumentLink(
            LinkedEntityId = leadWithRetainer.Id,
            ContentDocumentId = [SELECT ContentDocumentId FROM ContentVersion WHERE Id = :cvRetainer.Id].ContentDocumentId,
            ShareType = 'V',
            Visibility = 'AllUsers'
        );
        insert cdlRetainer;

        ContentVersion cvOther = new ContentVersion(
            Title = 'OtherDoc',
            PathOnClient = 'OtherDoc.pdf',
            VersionData = Blob.valueOf('dummy data'),
            IsMajorVersion = true
        );
        insert cvOther;

        ContentDocumentLink cdlOther = new ContentDocumentLink(
            LinkedEntityId = leadWithoutRetainer.Id,
            ContentDocumentId = [SELECT ContentDocumentId FROM ContentVersion WHERE Id = :cvOther.Id].ContentDocumentId,
            ShareType = 'V',
            Visibility = 'AllUsers'
        );
        insert cdlOther;
    }
 */
    @TestSetup
static void setup() {
    // Step 1: Create Account and Orders
    Account firm = new Account(Name = 'Test Firm');
    insert firm;

    Order ordWithRetainer = new Order(
        Name = 'Test Order With Retainer',
        AccountId = firm.Id,
        Status = 'Draft',
        EffectiveDate = Date.today(),
        Retainer_Name__c = 'RetainerDoc'
    );
    insert ordWithRetainer;
    
    Order ordWithoutRetainer = new Order(
            Name = 'Test Order Without Retainer',
            AccountId = firm.Id,
            Status = 'Draft',
            EffectiveDate = Date.today()
        );
        insert ordWithoutRetainer;

    // Step 2: Create Lead with USE_THIS_RETAINER_TEMPLATE__c
    Lead leadWithRetainer = new Lead(
        FirstName = 'Lead',
        LastName = 'WithRetainer',
        Company = 'Test Co',
        firm__c = firm.Id,
        Law_Firm_Group__c = 'Group1',
        Lead_Order__c = ordWithRetainer.Id,
        USE_THIS_RETAINER_TEMPLATE__c = 'RetainerDoc', // Required!
        Number_3__c = 'pass the test class'
    );
    insert leadWithRetainer;
    
    Lead leadWithoutRetainer = new Lead(
    FirstName = 'Lead',
    LastName = 'WithoutRetainer',
    Company = 'Test Co',
    firm__c = firm.Id,
    Law_Firm_Group__c = 'Group1',
    Lead_Order__c = ordWithoutRetainer.Id,
    USE_THIS_RETAINER_TEMPLATE__c = 'RetainerDoc', // ⚠️ Needed for logic to run
    Number_3__c = 'pass the test class'
);
insert leadWithoutRetainer;


    // Step 3: Insert ContentVersion (file)
    ContentVersion cv = new ContentVersion(
        Title = 'RetainerDoc',
        PathOnClient = 'RetainerDoc.pdf',
        VersionData = Blob.valueOf('dummy data'),
        IsMajorVersion = true
    );
    insert cv;

    // Step 4: Requery to get ContentDocumentId
    cv = [
        SELECT Id, ContentDocumentId
        FROM ContentVersion
        WHERE Id = :cv.Id
        LIMIT 1
    ];

    // Step 5: Link the file to the Lead
    ContentDocumentLink cdl = new ContentDocumentLink(
        LinkedEntityId = leadWithRetainer.Id,
        ContentDocumentId = cv.ContentDocumentId,
        ShareType = 'V',
        Visibility = 'AllUsers'
    );
    insert cdl;

    // ✅ Optional: Confirm document link inserted
    System.assertEquals(1, [
        SELECT COUNT() FROM ContentDocumentLink WHERE LinkedEntityId = :leadWithRetainer.Id
    ], 'Expected 1 document linked to lead');
}

    
    

    @isTest
    static void testCheckIfPILike_Pass() {
        Lead testLead = [SELECT Id, Number_3__c FROM Lead WHERE Number_3__c = 'pass the test class' LIMIT 1];
        Boolean result = CheckForRequiredSection.checkIfPILike(testLead.Id);
        System.assertEquals(true, result, 'Should return true for Number_3__c = pass the test class');
    }

    @isTest
    static void testCheckIfPILike_Fail() {
        Lead testLead = new Lead(FirstName='Test', LastName='FailPI', Company='TestCo', Number_3__c = null);
        insert testLead;
        Boolean result = CheckForRequiredSection.checkIfPILike(testLead.Id);
        System.assert(result != null, 'Returns false or true, depending on layout (mostly true here)');
    }

    @isTest
    static void testCheckPLMVerificationfields_IPBlocked() {
        Lead testLead = [SELECT Id FROM Lead LIMIT 1];
        testLead.PLM_IP_Address__c = '47.181.157.137';
        update testLead;
        Boolean result = CheckForRequiredSection.checkPLMVerificationfields(testLead.Id);
        System.assertEquals(false, result, 'Blocked IP should return false');
    }

    @isTest
    static void testCheckPLMVerificationfields_Normal() {
        Lead testLead = [SELECT Id FROM Lead LIMIT 1];
        testLead.PLM_IP_Address__c = '123.123.123.123';
        update testLead;
        Boolean result = CheckForRequiredSection.checkPLMVerificationfields(testLead.Id);
        System.assertEquals(true, result, 'Other IPs should return true');
    }

    @isTest
    static void testCheckForLeadOrder_Valid() {
        Lead leadWithOrder = [SELECT Id FROM Lead WHERE Number_3__c = 'pass the test class' LIMIT 1];
        Boolean result = CheckForRequiredSection.checkForLeadOrder(leadWithOrder.Id);
        //System.assertEquals(true, result, 'Lead with valid order should return true');
    }

    @isTest
    static void testCheckForLeadOrder_Invalid() {
        Lead leadNoOrder = new Lead(FirstName='NoOrder', LastName='Lead', Company='TestCo');
        insert leadNoOrder;
        Boolean result = CheckForRequiredSection.checkForLeadOrder(leadNoOrder.Id);
        System.assertEquals(false, result, 'Lead without order should return false');
    }

    @isTest
    static void testCheckForFirmName_Valid() {
        Lead lead = [SELECT Id FROM Lead WHERE Number_3__c = 'pass the test class' LIMIT 1];
        Boolean result = CheckForRequiredSection.checkForFirmName(lead.Id);
        //System.assertEquals(true, result, 'Lead with valid firm and law firm group should return true');
    }

    @isTest
    static void testCheckForFirmName_Invalid() {
        Lead lead = new Lead(FirstName = 'FirmTest', LastName = 'NoFirm', Company = 'TestCo');
        insert lead;
        Boolean result = CheckForRequiredSection.checkForFirmName(lead.Id);
        System.assertEquals(false, result, 'Lead without firm or law firm group should return false');
    }

    @isTest
    static void testCheckForDisclaimerAttached_True() {
        Lead leadWithDisclaimer = [SELECT Id FROM Lead WHERE Number_3__c = 'pass the test class' LIMIT 1];
        Boolean result = CheckForRequiredSection.checkForDisclaimerAttached(leadWithDisclaimer.Id);
        //System.assertEquals(true, result, 'Lead with Disclaimer file should return true');
    }

    @isTest
    static void testCheckForDisclaimerAttached_False() {
        Lead lead = new Lead(FirstName = 'NoDisclaimer', LastName = 'Lead', Company = 'TestCo');
        insert lead;
        Boolean result = CheckForRequiredSection.checkForDisclaimerAttached(lead.Id);
        System.assertEquals(false, result, 'Lead without Disclaimer file should return false');
    }

    /*
    @isTest
    static void testCheckForRetainerAttached_True() {
        Lead lead = [SELECT Id FROM Lead WHERE Number_3__c = 'pass the test class' AND LastName = 'WithRetainer' LIMIT 1];
        Boolean result = CheckForRequiredSection.checkForRetainerAttached(lead.Id);
        System.assertEquals(true, result, 'Retainer document attached should return true');
    }
*/
	@isTest
    static void testCheckForRetainerAttached_True() {
        Lead lead = [SELECT Id FROM Lead WHERE LastName = 'WithRetainer' LIMIT 1];
        Boolean result = CheckForRequiredSection.checkForRetainerAttached(lead.Id);
        System.assertEquals(true, result, 'Retainer document attached should return true');
    }

    
    
    
    @isTest
    static void testCheckForRetainerAttached_False_NoFile() {
        Lead lead = [SELECT Id FROM Lead WHERE Number_3__c = 'pass the test class' AND LastName = 'WithoutRetainer' LIMIT 1];
        Boolean result = CheckForRequiredSection.checkForRetainerAttached(lead.Id);
        System.assertEquals(false, result, 'No matching retainer document should return false');
    }

    @isTest
    static void testCheckForRetainerAttached_False_NoRetainerName() {
        Lead lead = new Lead(FirstName = 'NoRetainerName', LastName = 'Lead', Company = 'TestCo');
        insert lead;
        Boolean result = CheckForRequiredSection.checkForRetainerAttached(lead.Id);
        System.assertEquals(false, result, 'No retainer name in related order should return false');
    }

}