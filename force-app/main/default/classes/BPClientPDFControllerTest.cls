@isTest
public class BPClientPDFControllerTest {

    @isTest
    static void testControllerForPFAS() {
        Client__c testClient = new Client__c(
            Name = 'Test Client',
            Campaign_Type__c = 'PFAS',
            Served_in_Military__c = 'Yes',
            Diagnosis__c = 'Cardiac Birth Defects',
            Birth_Date__c = '07/22/1980',
            Date_Diagnosed_Injury_Date__c = String.valueOf(Date.today().addYears(-2)),
            Where_was_the_injured_party_exposed__c = 'Base Camp',
            Location_address_where_incident_occurred__c = '123 Military Ave',
            Proof_of_Residency_in_Specific_ZIP_Code__c = 'Mail',
            How_long_was_IP_exposed__c = '2-4 years',
            When_1st_exposed_used__c = String.valueOf(Date.today().addYears(-10)),
			When_last_exposed_used__c = String.valueOf(Date.today().addYears(-5)),
            Product_Type__c = 'Depo-Provera',
            Name_of_Medical_Provider_Doctor__c = 'Dr. Smith',
            Where_diagnosed_name__c = 'Military Hospital',
            Where_diagnosed_address__c = '456 Health Blvd',
            Where_diagnosed_phone__c = '555-1234',
            Received_Treatment__c = 'Yes',
            Type_of_treatment_received__c = 'Chemotherapy',
            Treatment_Date_s__c = '2022-03-15',
            Where_treated_name__c = 'VA Medical Center',
            Where_treated_address__c = '789 Treatment St',
            Where_treated_phone__c = '555-5678'
        );
        insert testClient;

        Test.startTest();
        ApexPages.StandardController sc = new ApexPages.StandardController(testClient);
        BPClientPDFController controller = new BPClientPDFController(sc);
        Test.stopTest();

        System.assertEquals('PFAS', controller.campaignType);
        System.assert(controller.getIsPFAS(), 'Should be PFAS');
        System.assert(!controller.getIsRoundup(), 'Should not be Roundup');
        System.assertNotEquals(null, controller.client, 'Client should not be null');
    }

    /*
    @isTest
    static void testOtherCampaignTypes() {
        List<String> types = new List<String>{
            'Roundup', 'Depo Birth Control', 'Hair Products', 'Hernia Mesh',
            'NEC', 'Paraquat', 'Semaglutide', 'Toxic Baby Food', 'Catheter'
        };

        for (String type : types) {
            Client__c testClient = new Client__c(
                Name = 'Test ' + type,
                Campaign_Type__c = type
            );
            insert testClient;

            ApexPages.StandardController sc = new ApexPages.StandardController(testClient);
            BPClientPDFController controller = new BPClientPDFController(sc);

            System.assertEquals(type, controller.campaignType);
        }
    }
*/


@isTest
static void testOtherCampaignTypes() {
    Map<String, String> campaignToMethod = new Map<String, String>{
        'Roundup' => 'getIsRoundup',
        'Depo Birth Control' => 'getIsDepoBirthControl',
        'Hair Products' => 'getIsHairProducts',
        'Hernia Mesh' => 'getIsHerniaMesh',
        'NEC' => 'getIsNEC',
        'Paraquat' => 'getIsParaquat',
        'Semaglutide' => 'getIsSemaglutide',
        'Toxic Baby Food' => 'getIsToxicBabyFood',
        'Catheter' => 'getIsCatheter'
    };

    for (String type : campaignToMethod.keySet()) {
        Client__c testClient = new Client__c(
            Name = 'Test ' + type,
            Campaign_Type__c = type
        );
        insert testClient;

        ApexPages.StandardController sc = new ApexPages.StandardController(testClient);
        BPClientPDFController controller = new BPClientPDFController(sc);

        System.assertEquals(type, controller.campaignType);

        // Dynamically call the corresponding getter
        if (type == 'Roundup') {
            System.assert(controller.getIsRoundup(), 'Should be Roundup');
        } else if (type == 'Depo Birth Control') {
            System.assert(controller.getIsDepoBirthControl(), 'Should be Depo');
        } else if (type == 'Hair Products') {
            System.assert(controller.getIsHairProducts(), 'Should be Hair Products');
        } else if (type == 'Hernia Mesh') {
            System.assert(controller.getIsHerniaMesh(), 'Should be Hernia Mesh');
        } else if (type == 'NEC') {
            System.assert(controller.getIsNEC(), 'Should be NEC');
        } else if (type == 'Paraquat') {
            System.assert(controller.getIsParaquat(), 'Should be Paraquat');
        } else if (type == 'Semaglutide') {
            System.assert(controller.getIsSemaglutide(), 'Should be Semaglutide');
        } else if (type == 'Toxic Baby Food') {
            System.assert(controller.getIsToxicBabyFood(), 'Should be Toxic Baby Food');
        } else if (type == 'Catheter') {
            System.assert(controller.getIsCatheter(), 'Should be Catheter');
        }
    }
}

}