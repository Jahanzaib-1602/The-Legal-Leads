@isTest
public class QBInvoiceBatchHandlerTest
{
    private class Mock implements HttpCalloutMock
    {
        public HTTPResponse respond(HTTPRequest request)
        {
            HTTPResponse res = new HTTPResponse();
            res.setStatusCode(200);
            res.setBody('{"x_refresh_token_expires_in":8651801,"access_token":"eyJlbmMiOiJBMTI4Q0JDLUhTMjU2IiwiYWxnIjoiZGlyIn0..rddAknwfmJE87BzF2AktnA.-LOlZx2Xk0lvNQKWOM0HumcSsMKQ9LiqOtFN5AZGUVDjDIWw4PvTfHHEjQTbm61Z6dnJXJgmYUdOt-tt8eLFOFkz-AzdC8B8to4nKtjBG2FsWvlUW2pzaubMf9lFv5QMF-eQySR5k9XPltZ_W-IWimG_GbbWvjVMaw-KumtE5Nb-oZS4G6NXvdelfxaq7VhMayG40AQNDvo_tH_hXJ65nx2Bc55OnnxFnXvK6MyHcDhJ5KXGXebSujrbR720-udRUB3IDxT7tYlX6p5wNOJao-Cmt1xMyH27rFEAgKqGxhfANabY3Q6ccZGJ7t_AjZQjCQscvcAmaRnoV0vdrYsqzv2_hwdbexExPcZDR_duAz4JCKDbgeAE-5gpM0Jczb1-jlXOP6iOAB3flj2qcIhCWywJeVrxSsmjwFZrgw-stMMaigyLFjW2n-I9UCq9527_Chjg3xMLf5_oyoMG0OpD5Q2ncMsGu7PKId3Ui45aLH-SVP223dx6ZVgrtw8vgc5nyA28zoq1K0TvC6IVnrT2eWH1D2zwUKKX2D1F3EY2zJ8EyiW9fewJpTpvpqsuoRNa-kb8P0G9RbaaUxmlShgOX_O3GD1OGDuI-4bPEDKLXBB4ekD2-8SsbGwCEXqDAohVIEd23gBwYfheu6ZkMaIIJfLLOeOHFtL9mnYihPJ_PQX0EH7IzQIBUoqe-U6KRSG4DVKDPEgTlHqXCPBRqFeYTcYaM7OAyb1_ynBZbetnG8Grbh0dzw4HoNEjqxC5AxAn.tIM3aKrOmkDdA4A1UIda3Q","refresh_token":"AB11668249941Fp6WFfEWzPoSb4h6Z1M1iGO1TuNtngRad8EEk","token_type":"bearer","expires_in":3600}');
            return res;
        }
    }
    
    @isTest
    public static void testCase1()
    {
        List<QBData__c> qbRecords = new List<QBData__c>();
        
        QBData__c QBRecord =  new QBData__c();
        QBRecord.Client_Id__c = '123456789';
        QBRecord.Client_Secret__c = '987654321';
        QBRecord.Auth_URL__c = 'www.google.com';
        QBRecord.Last_Updated__c = Datetime.now();
        QBRecord.Refresh_Token__c = 'xyz123456789';
        
        qbRecords.add(QBRecord);
        
        insert qbRecords;
        
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new Mock());
        QBInvoiceScheduler qb=new QBInvoiceScheduler();
        String sch = '0 0 23 * * ?';
        System.schedule('Test Schedule',sch,qb);
        Test.stopTest();
    }
}