@isTest()
public class QBInvoiceTest
{
    private class Mock implements HttpCalloutMock
    {
        public HTTPResponse respond(HTTPRequest request)
        {
            HTTPResponse res = new HTTPResponse();
            res.setStatusCode(200);
            if(request.getEndpoint().contains('tokens'))
            {
                res.setBody('{"x_refresh_token_expires_in":8651801,"access_token":"eyJlbmMiOiJBMTI4Q0JDLUhTMjU2IiwiYWxnIjoiZGlyIn0..rddAknwfmJE87BzF2AktnA.-LOlZx2Xk0lvNQKWOM0HumcSsMKQ9LiqOtFN5AZGUVDjDIWw4PvTfHHEjQTbm61Z6dnJXJgmYUdOt-tt8eLFOFkz-AzdC8B8to4nKtjBG2FsWvlUW2pzaubMf9lFv5QMF-eQySR5k9XPltZ_W-IWimG_GbbWvjVMaw-KumtE5Nb-oZS4G6NXvdelfxaq7VhMayG40AQNDvo_tH_hXJ65nx2Bc55OnnxFnXvK6MyHcDhJ5KXGXebSujrbR720-udRUB3IDxT7tYlX6p5wNOJao-Cmt1xMyH27rFEAgKqGxhfANabY3Q6ccZGJ7t_AjZQjCQscvcAmaRnoV0vdrYsqzv2_hwdbexExPcZDR_duAz4JCKDbgeAE-5gpM0Jczb1-jlXOP6iOAB3flj2qcIhCWywJeVrxSsmjwFZrgw-stMMaigyLFjW2n-I9UCq9527_Chjg3xMLf5_oyoMG0OpD5Q2ncMsGu7PKId3Ui45aLH-SVP223dx6ZVgrtw8vgc5nyA28zoq1K0TvC6IVnrT2eWH1D2zwUKKX2D1F3EY2zJ8EyiW9fewJpTpvpqsuoRNa-kb8P0G9RbaaUxmlShgOX_O3GD1OGDuI-4bPEDKLXBB4ekD2-8SsbGwCEXqDAohVIEd23gBwYfheu6ZkMaIIJfLLOeOHFtL9mnYihPJ_PQX0EH7IzQIBUoqe-U6KRSG4DVKDPEgTlHqXCPBRqFeYTcYaM7OAyb1_ynBZbetnG8Grbh0dzw4HoNEjqxC5AxAn.tIM3aKrOmkDdA4A1UIda3Q","refresh_token":"AB11668249941Fp6WFfEWzPoSb4h6Z1M1iGO1TuNtngRad8EEk","token_type":"bearer","expires_in":3600}');
            }
            else if (request.getEndpoint().contains('query'))
            { 
                res.setBody('{"QueryResponse":{"Customer":[{"Taxable":true,"BillAddr":{"Id":"177","Line1":"null","City":"null","Country":"USA","CountrySubDivisionCode":"null","PostalCode":"null"},"Job":false,"BillWithParent":false,"Balance":70.00,"BalanceWithJobs":70.00,"CurrencyRef":{"value":"USD","name":"United States Dollar"},"PreferredDeliveryMethod":"Print","IsProject":false,"ClientEntityId":"0","domain":"QBO","sparse":false,"Id":"81","SyncToken":"0","MetaData":{"CreateTime":"2022-08-03T23:29:09-07:00","LastUpdatedTime":"2022-08-03T23:30:20-07:00"},"GivenName":"null","FamilyName":"null","FullyQualifiedName":"JN","DisplayName":"JN","PrintOnCheckName":"null null","Active":true,"V4IDPseudonym":"002098c6de166ea7c34cd6a0ce52f44b016f4d"}],"startPosition":1,"maxResults":1},"time":"2022-08-03T23:47:22.685-07:00"}');
                
            }else if(request.getEndpoint().contains('invoice'))
            {
                res.setBody('{"Invoice":{"AllowIPNPayment":false,"AllowOnlinePayment":false,"AllowOnlineCreditCardPayment":false,"AllowOnlineACHPayment":false,"domain":"QBO","sparse":false,"Id":"204","SyncToken":"0","MetaData":{"CreateTime":"2022-08-03T23:47:23-07:00","LastModifiedByRef":{"value":"9130354523457206"},"LastUpdatedTime":"2022-08-03T23:47:23-07:00"},"CustomField":[{"DefinitionId":"1","Name":"Crew #","Type":"StringType"}],"DocNumber":"1097","TxnDate":"2022-08-03","CurrencyRef":{"value":"USD","name":"United States Dollar"},"LinkedTxn":[],"Line":[{"Id":"1","LineNum":1,"Description":"Lead Order:","Amount":35.00,"DetailType":"SalesItemLineDetail","SalesItemLineDetail":{"ItemRef":{"value":"1","name":"Services"},"UnitPrice":35,"Qty":1,"ItemAccountRef":{"value":"1","name":"Services"},"TaxCodeRef":{"value":"NON"}}},{"Amount":35.00,"DetailType":"SubTotalLineDetail","SubTotalLineDetail":{}}],"TxnTaxDetail":{"TotalTax":0},"CustomerRef":{"value":"81","name":"JN"},"BillAddr":{"Id":"177","Line1":"null","City":"null","Country":"USA","CountrySubDivisionCode":"null","PostalCode":"null"},"ShipFromAddr":{"Id":"180","Line1":"123 Sierra Way","Line2":"San Pablo, CA  87999 US"},"SalesTermRef":{"value":"1","name":"Due on receipt"},"DueDate":"2022-08-03","TotalAmt":35.00,"ApplyTaxAfterDiscount":false,"PrintStatus":"NeedToPrint","EmailStatus":"NotSet","Balance":35.00},"time":"2022-08-03T23:47:22.908-07:00"}');
                
            }
            return res;
        }
    }
    
    private class Mock1 implements HttpCalloutMock
    {
        public HTTPResponse respond(HTTPRequest request)
        {
            HTTPResponse res = new HTTPResponse();
            res.setStatusCode(200);
            if(request.getEndpoint().contains('tokens'))
            {
                res.setBody('{"x_refresh_token_expires_in":8651801,"access_token":"eyJlbmMiOiJBMTI4Q0JDLUhTMjU2IiwiYWxnIjoiZGlyIn0..rddAknwfmJE87BzF2AktnA.-LOlZx2Xk0lvNQKWOM0HumcSsMKQ9LiqOtFN5AZGUVDjDIWw4PvTfHHEjQTbm61Z6dnJXJgmYUdOt-tt8eLFOFkz-AzdC8B8to4nKtjBG2FsWvlUW2pzaubMf9lFv5QMF-eQySR5k9XPltZ_W-IWimG_GbbWvjVMaw-KumtE5Nb-oZS4G6NXvdelfxaq7VhMayG40AQNDvo_tH_hXJ65nx2Bc55OnnxFnXvK6MyHcDhJ5KXGXebSujrbR720-udRUB3IDxT7tYlX6p5wNOJao-Cmt1xMyH27rFEAgKqGxhfANabY3Q6ccZGJ7t_AjZQjCQscvcAmaRnoV0vdrYsqzv2_hwdbexExPcZDR_duAz4JCKDbgeAE-5gpM0Jczb1-jlXOP6iOAB3flj2qcIhCWywJeVrxSsmjwFZrgw-stMMaigyLFjW2n-I9UCq9527_Chjg3xMLf5_oyoMG0OpD5Q2ncMsGu7PKId3Ui45aLH-SVP223dx6ZVgrtw8vgc5nyA28zoq1K0TvC6IVnrT2eWH1D2zwUKKX2D1F3EY2zJ8EyiW9fewJpTpvpqsuoRNa-kb8P0G9RbaaUxmlShgOX_O3GD1OGDuI-4bPEDKLXBB4ekD2-8SsbGwCEXqDAohVIEd23gBwYfheu6ZkMaIIJfLLOeOHFtL9mnYihPJ_PQX0EH7IzQIBUoqe-U6KRSG4DVKDPEgTlHqXCPBRqFeYTcYaM7OAyb1_ynBZbetnG8Grbh0dzw4HoNEjqxC5AxAn.tIM3aKrOmkDdA4A1UIda3Q","refresh_token":"AB11668249941Fp6WFfEWzPoSb4h6Z1M1iGO1TuNtngRad8EEk","token_type":"bearer","expires_in":3600}');
            }else if (request.getEndpoint().contains('query'))
            { 
                res.setBody('{"QueryResponse": {},"time": "2022-08-04T01:17:53.182-07:00"}');
                
            } else if (request.getEndpoint().contains('customer'))
            { 
                res.setBody('{"Customer": {"Taxable": true,"BillAddr": {"Id": "182","Line1": "null","City": "null","Country": "USA","CountrySubDivisionCode": "null","PostalCode": "null"},"Job": false,"BillWithParent": false,"Balance": 0,"BalanceWithJobs": 0,"CurrencyRef": {"value": "USD","name": "United States Dollar"},"PreferredDeliveryMethod": "Print","IsProject": false,"domain": "QBO","sparse": false,"Id": "82","SyncToken": "0","MetaData": {"CreateTime": "2022-08-04T01:17:29-07:00","LastUpdatedTime": "2022-08-04T01:17:29-07:00"},"GivenName": "hello","FamilyName": "hello2","FullyQualifiedName": "Test76868","CompanyName": "null","DisplayName": "Test76868","PrintOnCheckName": "null","Active": true,"DefaultTaxCodeRef": {"value": "2"}},"time": "2022-08-04T01:17:29.063-07:00"}');
                
            }else if(request.getEndpoint().contains('invoice'))
            {
                res.setBody('{"Invoice":{"AllowIPNPayment":false,"AllowOnlinePayment":false,"AllowOnlineCreditCardPayment":false,"AllowOnlineACHPayment":false,"domain":"QBO","sparse":false,"Id":"204","SyncToken":"0","MetaData":{"CreateTime":"2022-08-03T23:47:23-07:00","LastModifiedByRef":{"value":"9130354523457206"},"LastUpdatedTime":"2022-08-03T23:47:23-07:00"},"CustomField":[{"DefinitionId":"1","Name":"Crew #","Type":"StringType"}],"DocNumber":"1097","TxnDate":"2022-08-03","CurrencyRef":{"value":"USD","name":"United States Dollar"},"LinkedTxn":[],"Line":[{"Id":"1","LineNum":1,"Description":"Lead Order:","Amount":35.00,"DetailType":"SalesItemLineDetail","SalesItemLineDetail":{"ItemRef":{"value":"1","name":"Services"},"UnitPrice":35,"Qty":1,"ItemAccountRef":{"value":"1","name":"Services"},"TaxCodeRef":{"value":"NON"}}},{"Amount":35.00,"DetailType":"SubTotalLineDetail","SubTotalLineDetail":{}}],"TxnTaxDetail":{"TotalTax":0},"CustomerRef":{"value":"81","name":"JN"},"BillAddr":{"Id":"177","Line1":"null","City":"null","Country":"USA","CountrySubDivisionCode":"null","PostalCode":"null"},"ShipFromAddr":{"Id":"180","Line1":"123 Sierra Way","Line2":"San Pablo, CA  87999 US"},"SalesTermRef":{"value":"1","name":"Due on receipt"},"DueDate":"2022-08-03","TotalAmt":35.00,"ApplyTaxAfterDiscount":false,"PrintStatus":"NeedToPrint","EmailStatus":"NotSet","Balance":35.00},"time":"2022-08-03T23:47:22.908-07:00"}');
                
            }
            return res;
        }
    }
    
    private class Mock2 implements HttpCalloutMock
    {
        public HTTPResponse respond(HTTPRequest request)
        {
            HTTPResponse res = new HTTPResponse();
            res.setStatusCode(200);
            if(request.getEndpoint().contains('tokens'))
            {
                res.setBody('{"x_refresh_token_expires_in":8651801,"access_token":"eyJlbmMiOiJBMTI4Q0JDLUhTMjU2IiwiYWxnIjoiZGlyIn0..rddAknwfmJE87BzF2AktnA.-LOlZx2Xk0lvNQKWOM0HumcSsMKQ9LiqOtFN5AZGUVDjDIWw4PvTfHHEjQTbm61Z6dnJXJgmYUdOt-tt8eLFOFkz-AzdC8B8to4nKtjBG2FsWvlUW2pzaubMf9lFv5QMF-eQySR5k9XPltZ_W-IWimG_GbbWvjVMaw-KumtE5Nb-oZS4G6NXvdelfxaq7VhMayG40AQNDvo_tH_hXJ65nx2Bc55OnnxFnXvK6MyHcDhJ5KXGXebSujrbR720-udRUB3IDxT7tYlX6p5wNOJao-Cmt1xMyH27rFEAgKqGxhfANabY3Q6ccZGJ7t_AjZQjCQscvcAmaRnoV0vdrYsqzv2_hwdbexExPcZDR_duAz4JCKDbgeAE-5gpM0Jczb1-jlXOP6iOAB3flj2qcIhCWywJeVrxSsmjwFZrgw-stMMaigyLFjW2n-I9UCq9527_Chjg3xMLf5_oyoMG0OpD5Q2ncMsGu7PKId3Ui45aLH-SVP223dx6ZVgrtw8vgc5nyA28zoq1K0TvC6IVnrT2eWH1D2zwUKKX2D1F3EY2zJ8EyiW9fewJpTpvpqsuoRNa-kb8P0G9RbaaUxmlShgOX_O3GD1OGDuI-4bPEDKLXBB4ekD2-8SsbGwCEXqDAohVIEd23gBwYfheu6ZkMaIIJfLLOeOHFtL9mnYihPJ_PQX0EH7IzQIBUoqe-U6KRSG4DVKDPEgTlHqXCPBRqFeYTcYaM7OAyb1_ynBZbetnG8Grbh0dzw4HoNEjqxC5AxAn.tIM3aKrOmkDdA4A1UIda3Q","refresh_token":"AB11668249941Fp6WFfEWzPoSb4h6Z1M1iGO1TuNtngRad8EEk","token_type":"bearer","expires_in":3600}');
            }
            else if (request.getEndpoint().contains('query'))
            {
                res.setBody('{"QueryResponse": {},"time": "2022-08-04T01:17:53.182-07:00"}');   
            }
            else if (request.getEndpoint().contains('customer'))
            {
                res.setBody('{"Fault": {"Error": [{"Message": "Duplicate Name Exists Error","Detail": "The name supplied already exists. : null","code": "6240"}],"type": "ValidationFault"},"time": "2022-08-04T06:05:36.663-07:00"}');   
            }
            return res;
        }
    }
    
    private class Mock3 implements HttpCalloutMock
    {
        public HTTPResponse respond(HTTPRequest request)
        {
            HTTPResponse res = new HTTPResponse();
            res.setStatusCode(200);
            if(request.getEndpoint().contains('tokens'))
            {
                res.setBody('{"x_refresh_token_expires_in":8651801,"access_token":"eyJlbmMiOiJBMTI4Q0JDLUhTMjU2IiwiYWxnIjoiZGlyIn0..rddAknwfmJE87BzF2AktnA.-LOlZx2Xk0lvNQKWOM0HumcSsMKQ9LiqOtFN5AZGUVDjDIWw4PvTfHHEjQTbm61Z6dnJXJgmYUdOt-tt8eLFOFkz-AzdC8B8to4nKtjBG2FsWvlUW2pzaubMf9lFv5QMF-eQySR5k9XPltZ_W-IWimG_GbbWvjVMaw-KumtE5Nb-oZS4G6NXvdelfxaq7VhMayG40AQNDvo_tH_hXJ65nx2Bc55OnnxFnXvK6MyHcDhJ5KXGXebSujrbR720-udRUB3IDxT7tYlX6p5wNOJao-Cmt1xMyH27rFEAgKqGxhfANabY3Q6ccZGJ7t_AjZQjCQscvcAmaRnoV0vdrYsqzv2_hwdbexExPcZDR_duAz4JCKDbgeAE-5gpM0Jczb1-jlXOP6iOAB3flj2qcIhCWywJeVrxSsmjwFZrgw-stMMaigyLFjW2n-I9UCq9527_Chjg3xMLf5_oyoMG0OpD5Q2ncMsGu7PKId3Ui45aLH-SVP223dx6ZVgrtw8vgc5nyA28zoq1K0TvC6IVnrT2eWH1D2zwUKKX2D1F3EY2zJ8EyiW9fewJpTpvpqsuoRNa-kb8P0G9RbaaUxmlShgOX_O3GD1OGDuI-4bPEDKLXBB4ekD2-8SsbGwCEXqDAohVIEd23gBwYfheu6ZkMaIIJfLLOeOHFtL9mnYihPJ_PQX0EH7IzQIBUoqe-U6KRSG4DVKDPEgTlHqXCPBRqFeYTcYaM7OAyb1_ynBZbetnG8Grbh0dzw4HoNEjqxC5AxAn.tIM3aKrOmkDdA4A1UIda3Q","refresh_token":"AB11668249941Fp6WFfEWzPoSb4h6Z1M1iGO1TuNtngRad8EEk","token_type":"bearer","expires_in":3600}');
            }else if (request.getEndpoint().contains('query'))
            { 
                res.setBody('null');
                
            } else if (request.getEndpoint().contains('customer'))
            { 
                res.setBody('{"Customer": {"Taxable": true,"BillAddr": {"Id": "182","Line1": "null","City": "null","Country": "USA","CountrySubDivisionCode": "null","PostalCode": "null"},"Job": false,"BillWithParent": false,"Balance": 0,"BalanceWithJobs": 0,"CurrencyRef": {"value": "USD","name": "United States Dollar"},"PreferredDeliveryMethod": "Print","IsProject": false,"domain": "QBO","sparse": false,"Id": "82","SyncToken": "0","MetaData": {"CreateTime": "2022-08-04T01:17:29-07:00","LastUpdatedTime": "2022-08-04T01:17:29-07:00"},"GivenName": "hello","FamilyName": "hello2","FullyQualifiedName": "Test76868","CompanyName": "null","DisplayName": "Test76868","PrintOnCheckName": "null","Active": true,"DefaultTaxCodeRef": {"value": "2"}},"time": "2022-08-04T01:17:29.063-07:00"}');
                
            }else if(request.getEndpoint().contains('invoice'))
            {
                res.setBody('{"Invoice":{"AllowIPNPayment":false,"AllowOnlinePayment":false,"AllowOnlineCreditCardPayment":false,"AllowOnlineACHPayment":false,"domain":"QBO","sparse":false,"Id":"204","SyncToken":"0","MetaData":{"CreateTime":"2022-08-03T23:47:23-07:00","LastModifiedByRef":{"value":"9130354523457206"},"LastUpdatedTime":"2022-08-03T23:47:23-07:00"},"CustomField":[{"DefinitionId":"1","Name":"Crew #","Type":"StringType"}],"DocNumber":"1097","TxnDate":"2022-08-03","CurrencyRef":{"value":"USD","name":"United States Dollar"},"LinkedTxn":[],"Line":[{"Id":"1","LineNum":1,"Description":"Lead Order:","Amount":35.00,"DetailType":"SalesItemLineDetail","SalesItemLineDetail":{"ItemRef":{"value":"1","name":"Services"},"UnitPrice":35,"Qty":1,"ItemAccountRef":{"value":"1","name":"Services"},"TaxCodeRef":{"value":"NON"}}},{"Amount":35.00,"DetailType":"SubTotalLineDetail","SubTotalLineDetail":{}}],"TxnTaxDetail":{"TotalTax":0},"CustomerRef":{"value":"81","name":"JN"},"BillAddr":{"Id":"177","Line1":"null","City":"null","Country":"USA","CountrySubDivisionCode":"null","PostalCode":"null"},"ShipFromAddr":{"Id":"180","Line1":"123 Sierra Way","Line2":"San Pablo, CA  87999 US"},"SalesTermRef":{"value":"1","name":"Due on receipt"},"DueDate":"2022-08-03","TotalAmt":35.00,"ApplyTaxAfterDiscount":false,"PrintStatus":"NeedToPrint","EmailStatus":"NotSet","Balance":35.00},"time":"2022-08-03T23:47:22.908-07:00"}');
                
            }
            return res;
        }
    }
    
    private class Mock4 implements HttpCalloutMock
    {
        public HTTPResponse respond(HTTPRequest request)
        {
            HTTPResponse res = new HTTPResponse();
            res.setStatusCode(200);
            if(request.getEndpoint().contains('tokens'))
            {
                res.setBody('{"x_refresh_token_expires_in":8651801,"access_token":"eyJlbmMiOiJBMTI4Q0JDLUhTMjU2IiwiYWxnIjoiZGlyIn0..rddAknwfmJE87BzF2AktnA.-LOlZx2Xk0lvNQKWOM0HumcSsMKQ9LiqOtFN5AZGUVDjDIWw4PvTfHHEjQTbm61Z6dnJXJgmYUdOt-tt8eLFOFkz-AzdC8B8to4nKtjBG2FsWvlUW2pzaubMf9lFv5QMF-eQySR5k9XPltZ_W-IWimG_GbbWvjVMaw-KumtE5Nb-oZS4G6NXvdelfxaq7VhMayG40AQNDvo_tH_hXJ65nx2Bc55OnnxFnXvK6MyHcDhJ5KXGXebSujrbR720-udRUB3IDxT7tYlX6p5wNOJao-Cmt1xMyH27rFEAgKqGxhfANabY3Q6ccZGJ7t_AjZQjCQscvcAmaRnoV0vdrYsqzv2_hwdbexExPcZDR_duAz4JCKDbgeAE-5gpM0Jczb1-jlXOP6iOAB3flj2qcIhCWywJeVrxSsmjwFZrgw-stMMaigyLFjW2n-I9UCq9527_Chjg3xMLf5_oyoMG0OpD5Q2ncMsGu7PKId3Ui45aLH-SVP223dx6ZVgrtw8vgc5nyA28zoq1K0TvC6IVnrT2eWH1D2zwUKKX2D1F3EY2zJ8EyiW9fewJpTpvpqsuoRNa-kb8P0G9RbaaUxmlShgOX_O3GD1OGDuI-4bPEDKLXBB4ekD2-8SsbGwCEXqDAohVIEd23gBwYfheu6ZkMaIIJfLLOeOHFtL9mnYihPJ_PQX0EH7IzQIBUoqe-U6KRSG4DVKDPEgTlHqXCPBRqFeYTcYaM7OAyb1_ynBZbetnG8Grbh0dzw4HoNEjqxC5AxAn.tIM3aKrOmkDdA4A1UIda3Q","refresh_token":"AB11668249941Fp6WFfEWzPoSb4h6Z1M1iGO1TuNtngRad8EEk","token_type":"bearer","expires_in":3600}');
            }else if (request.getEndpoint().contains('query'))
            { 
                res.setBody('{"QueryResponse": {},"time": "2022-08-04T01:17:53.182-07:00"}');
                
            } else if (request.getEndpoint().contains('customer'))
            { 
                res.setBody('null');
                
            }else if(request.getEndpoint().contains('invoice'))
            {
                res.setBody('{"Invoice":{"AllowIPNPayment":false,"AllowOnlinePayment":false,"AllowOnlineCreditCardPayment":false,"AllowOnlineACHPayment":false,"domain":"QBO","sparse":false,"Id":"204","SyncToken":"0","MetaData":{"CreateTime":"2022-08-03T23:47:23-07:00","LastModifiedByRef":{"value":"9130354523457206"},"LastUpdatedTime":"2022-08-03T23:47:23-07:00"},"CustomField":[{"DefinitionId":"1","Name":"Crew #","Type":"StringType"}],"DocNumber":"1097","TxnDate":"2022-08-03","CurrencyRef":{"value":"USD","name":"United States Dollar"},"LinkedTxn":[],"Line":[{"Id":"1","LineNum":1,"Description":"Lead Order:","Amount":35.00,"DetailType":"SalesItemLineDetail","SalesItemLineDetail":{"ItemRef":{"value":"1","name":"Services"},"UnitPrice":35,"Qty":1,"ItemAccountRef":{"value":"1","name":"Services"},"TaxCodeRef":{"value":"NON"}}},{"Amount":35.00,"DetailType":"SubTotalLineDetail","SubTotalLineDetail":{}}],"TxnTaxDetail":{"TotalTax":0},"CustomerRef":{"value":"81","name":"JN"},"BillAddr":{"Id":"177","Line1":"null","City":"null","Country":"USA","CountrySubDivisionCode":"null","PostalCode":"null"},"ShipFromAddr":{"Id":"180","Line1":"123 Sierra Way","Line2":"San Pablo, CA  87999 US"},"SalesTermRef":{"value":"1","name":"Due on receipt"},"DueDate":"2022-08-03","TotalAmt":35.00,"ApplyTaxAfterDiscount":false,"PrintStatus":"NeedToPrint","EmailStatus":"NotSet","Balance":35.00},"time":"2022-08-03T23:47:22.908-07:00"}');
                
            }
            return res;
        }
    }
    
    private class Mock5 implements HttpCalloutMock
    {
        public HTTPResponse respond(HTTPRequest request)
        {
            HTTPResponse res = new HTTPResponse();
            res.setStatusCode(200);
            if(request.getEndpoint().contains('tokens'))
            {
                res.setBody('{"x_refresh_token_expires_in":8651801,"access_token":"eyJlbmMiOiJBMTI4Q0JDLUhTMjU2IiwiYWxnIjoiZGlyIn0..rddAknwfmJE87BzF2AktnA.-LOlZx2Xk0lvNQKWOM0HumcSsMKQ9LiqOtFN5AZGUVDjDIWw4PvTfHHEjQTbm61Z6dnJXJgmYUdOt-tt8eLFOFkz-AzdC8B8to4nKtjBG2FsWvlUW2pzaubMf9lFv5QMF-eQySR5k9XPltZ_W-IWimG_GbbWvjVMaw-KumtE5Nb-oZS4G6NXvdelfxaq7VhMayG40AQNDvo_tH_hXJ65nx2Bc55OnnxFnXvK6MyHcDhJ5KXGXebSujrbR720-udRUB3IDxT7tYlX6p5wNOJao-Cmt1xMyH27rFEAgKqGxhfANabY3Q6ccZGJ7t_AjZQjCQscvcAmaRnoV0vdrYsqzv2_hwdbexExPcZDR_duAz4JCKDbgeAE-5gpM0Jczb1-jlXOP6iOAB3flj2qcIhCWywJeVrxSsmjwFZrgw-stMMaigyLFjW2n-I9UCq9527_Chjg3xMLf5_oyoMG0OpD5Q2ncMsGu7PKId3Ui45aLH-SVP223dx6ZVgrtw8vgc5nyA28zoq1K0TvC6IVnrT2eWH1D2zwUKKX2D1F3EY2zJ8EyiW9fewJpTpvpqsuoRNa-kb8P0G9RbaaUxmlShgOX_O3GD1OGDuI-4bPEDKLXBB4ekD2-8SsbGwCEXqDAohVIEd23gBwYfheu6ZkMaIIJfLLOeOHFtL9mnYihPJ_PQX0EH7IzQIBUoqe-U6KRSG4DVKDPEgTlHqXCPBRqFeYTcYaM7OAyb1_ynBZbetnG8Grbh0dzw4HoNEjqxC5AxAn.tIM3aKrOmkDdA4A1UIda3Q","refresh_token":"AB11668249941Fp6WFfEWzPoSb4h6Z1M1iGO1TuNtngRad8EEk","token_type":"bearer","expires_in":3600}');
            }else if (request.getEndpoint().contains('query'))
            { 
                res.setBody('{"QueryResponse": {},"time": "2022-08-04T01:17:53.182-07:00"}');
                
            } else if (request.getEndpoint().contains('customer'))
            { 
                res.setBody('{"Customer": {"Taxable": true,"BillAddr": {"Id": "182","Line1": "null","City": "null","Country": "USA","CountrySubDivisionCode": "null","PostalCode": "null"},"Job": false,"BillWithParent": false,"Balance": 0,"BalanceWithJobs": 0,"CurrencyRef": {"value": "USD","name": "United States Dollar"},"PreferredDeliveryMethod": "Print","IsProject": false,"domain": "QBO","sparse": false,"Id": "82","SyncToken": "0","MetaData": {"CreateTime": "2022-08-04T01:17:29-07:00","LastUpdatedTime": "2022-08-04T01:17:29-07:00"},"GivenName": "hello","FamilyName": "hello2","FullyQualifiedName": "Test76868","CompanyName": "null","DisplayName": "Test76868","PrintOnCheckName": "null","Active": true,"DefaultTaxCodeRef": {"value": "2"}},"time": "2022-08-04T01:17:29.063-07:00"}');
                
                
            }else if(request.getEndpoint().contains('invoice'))
            {
                res.setBody('null');                
            }
            return res;
        }
    }
    
    private class Mock6 implements HttpCalloutMock
    {
        public HTTPResponse respond(HTTPRequest request)
        {
            HTTPResponse res = new HTTPResponse();
            res.setStatusCode(200);
            if(request.getEndpoint().contains('tokens'))
            {
                res.setBody('{"x_refresh_token_expires_in":8651801,"access_token":"eyJlbmMiOiJBMTI4Q0JDLUhTMjU2IiwiYWxnIjoiZGlyIn0..rddAknwfmJE87BzF2AktnA.-LOlZx2Xk0lvNQKWOM0HumcSsMKQ9LiqOtFN5AZGUVDjDIWw4PvTfHHEjQTbm61Z6dnJXJgmYUdOt-tt8eLFOFkz-AzdC8B8to4nKtjBG2FsWvlUW2pzaubMf9lFv5QMF-eQySR5k9XPltZ_W-IWimG_GbbWvjVMaw-KumtE5Nb-oZS4G6NXvdelfxaq7VhMayG40AQNDvo_tH_hXJ65nx2Bc55OnnxFnXvK6MyHcDhJ5KXGXebSujrbR720-udRUB3IDxT7tYlX6p5wNOJao-Cmt1xMyH27rFEAgKqGxhfANabY3Q6ccZGJ7t_AjZQjCQscvcAmaRnoV0vdrYsqzv2_hwdbexExPcZDR_duAz4JCKDbgeAE-5gpM0Jczb1-jlXOP6iOAB3flj2qcIhCWywJeVrxSsmjwFZrgw-stMMaigyLFjW2n-I9UCq9527_Chjg3xMLf5_oyoMG0OpD5Q2ncMsGu7PKId3Ui45aLH-SVP223dx6ZVgrtw8vgc5nyA28zoq1K0TvC6IVnrT2eWH1D2zwUKKX2D1F3EY2zJ8EyiW9fewJpTpvpqsuoRNa-kb8P0G9RbaaUxmlShgOX_O3GD1OGDuI-4bPEDKLXBB4ekD2-8SsbGwCEXqDAohVIEd23gBwYfheu6ZkMaIIJfLLOeOHFtL9mnYihPJ_PQX0EH7IzQIBUoqe-U6KRSG4DVKDPEgTlHqXCPBRqFeYTcYaM7OAyb1_ynBZbetnG8Grbh0dzw4HoNEjqxC5AxAn.tIM3aKrOmkDdA4A1UIda3Q","refresh_token":"AB11668249941Fp6WFfEWzPoSb4h6Z1M1iGO1TuNtngRad8EEk","token_type":"bearer","expires_in":3600}');
            }
            else if (request.getEndpoint().contains('query'))
            {
                res.setBody('{"QueryResponse": {},"time": "2022-08-04T01:17:53.182-07:00"}');   
            }
            else if (request.getEndpoint().contains('customer'))
            { 
                res.setBody('{"Customer": {"Taxable": true,"BillAddr": {"Id": "182","Line1": "null","City": "null","Country": "USA","CountrySubDivisionCode": "null","PostalCode": "null"},"Job": false,"BillWithParent": false,"Balance": 0,"BalanceWithJobs": 0,"CurrencyRef": {"value": "USD","name": "United States Dollar"},"PreferredDeliveryMethod": "Print","IsProject": false,"domain": "QBO","sparse": false,"Id": "82","SyncToken": "0","MetaData": {"CreateTime": "2022-08-04T01:17:29-07:00","LastUpdatedTime": "2022-08-04T01:17:29-07:00"},"GivenName": "hello","FamilyName": "hello2","FullyQualifiedName": "Test76868","CompanyName": "null","DisplayName": "Test76868","PrintOnCheckName": "null","Active": true,"DefaultTaxCodeRef": {"value": "2"}},"time": "2022-08-04T01:17:29.063-07:00"}');
                
                
            }else if(request.getEndpoint().contains('invoice'))
            {
                res.setBody('{"Fault": {"Error": [{"Message": "Duplicate Name Exists Error","Detail": "The name supplied already exists. : null","code": "6240"}],"type": "ValidationFault"},"time": "2022-08-04T06:05:36.663-07:00"}');   
            }
            return res;
        }
    }
    
    
    private class Mock7 implements HttpCalloutMock
    {
        public HTTPResponse respond(HTTPRequest request)
        {
            HTTPResponse res = new HTTPResponse();
            res.setStatusCode(200);
            if(request.getEndpoint().contains('tokens'))
            {
                res.setBody('{"x_refresh_token_expires_in":8651801,"access_token":"eyJlbmMiOiJBMTI4Q0JDLUhTMjU2IiwiYWxnIjoiZGlyIn0..rddAknwfmJE87BzF2AktnA.-LOlZx2Xk0lvNQKWOM0HumcSsMKQ9LiqOtFN5AZGUVDjDIWw4PvTfHHEjQTbm61Z6dnJXJgmYUdOt-tt8eLFOFkz-AzdC8B8to4nKtjBG2FsWvlUW2pzaubMf9lFv5QMF-eQySR5k9XPltZ_W-IWimG_GbbWvjVMaw-KumtE5Nb-oZS4G6NXvdelfxaq7VhMayG40AQNDvo_tH_hXJ65nx2Bc55OnnxFnXvK6MyHcDhJ5KXGXebSujrbR720-udRUB3IDxT7tYlX6p5wNOJao-Cmt1xMyH27rFEAgKqGxhfANabY3Q6ccZGJ7t_AjZQjCQscvcAmaRnoV0vdrYsqzv2_hwdbexExPcZDR_duAz4JCKDbgeAE-5gpM0Jczb1-jlXOP6iOAB3flj2qcIhCWywJeVrxSsmjwFZrgw-stMMaigyLFjW2n-I9UCq9527_Chjg3xMLf5_oyoMG0OpD5Q2ncMsGu7PKId3Ui45aLH-SVP223dx6ZVgrtw8vgc5nyA28zoq1K0TvC6IVnrT2eWH1D2zwUKKX2D1F3EY2zJ8EyiW9fewJpTpvpqsuoRNa-kb8P0G9RbaaUxmlShgOX_O3GD1OGDuI-4bPEDKLXBB4ekD2-8SsbGwCEXqDAohVIEd23gBwYfheu6ZkMaIIJfLLOeOHFtL9mnYihPJ_PQX0EH7IzQIBUoqe-U6KRSG4DVKDPEgTlHqXCPBRqFeYTcYaM7OAyb1_ynBZbetnG8Grbh0dzw4HoNEjqxC5AxAn.tIM3aKrOmkDdA4A1UIda3Q","refresh_token":"AB11668249941Fp6WFfEWzPoSb4h6Z1M1iGO1TuNtngRad8EEk","token_type":"bearer","expires_in":3600}');
            }else if (request.getEndpoint().contains('query'))
            { 
                res.setBody('{"QueryResponse": {},"time": "2022-08-04T01:17:53.182-07:00"}');
                
            } else if (request.getEndpoint().contains('customer'))
            { 
                res.setBody('{"Customer": {"Taxable": true,"BillAddr": {"Id": "182","Line1": "null","City": "null","Country": "USA","CountrySubDivisionCode": "null","PostalCode": "null"},"Job": false,"BillWithParent": false,"Balance": 0,"BalanceWithJobs": 0,"CurrencyRef": {"value": "USD","name": "United States Dollar"},"PreferredDeliveryMethod": "Print","IsProject": false,"domain": "QBO","sparse": false,"Id": "null","SyncToken": "0","MetaData": {"CreateTime": "2022-08-04T01:17:29-07:00","LastUpdatedTime": "2022-08-04T01:17:29-07:00"},"GivenName": "hello","FamilyName": "hello2","FullyQualifiedName": "Test76868","CompanyName": "null","DisplayName": "Test76868","PrintOnCheckName": "null","Active": true,"DefaultTaxCodeRef": {"value": "2"}},"time": "2022-08-04T01:17:29.063-07:00"}');
                
            }else if(request.getEndpoint().contains('invoice'))
            {
                res.setBody('{"Invoice":{"AllowIPNPayment":false,"AllowOnlinePayment":false,"AllowOnlineCreditCardPayment":false,"AllowOnlineACHPayment":false,"domain":"QBO","sparse":false,"Id":"204","SyncToken":"0","MetaData":{"CreateTime":"2022-08-03T23:47:23-07:00","LastModifiedByRef":{"value":"9130354523457206"},"LastUpdatedTime":"2022-08-03T23:47:23-07:00"},"CustomField":[{"DefinitionId":"1","Name":"Crew #","Type":"StringType"}],"DocNumber":"1097","TxnDate":"2022-08-03","CurrencyRef":{"value":"USD","name":"United States Dollar"},"LinkedTxn":[],"Line":[{"Id":"1","LineNum":1,"Description":"Lead Order:","Amount":35.00,"DetailType":"SalesItemLineDetail","SalesItemLineDetail":{"ItemRef":{"value":"1","name":"Services"},"UnitPrice":35,"Qty":1,"ItemAccountRef":{"value":"1","name":"Services"},"TaxCodeRef":{"value":"NON"}}},{"Amount":35.00,"DetailType":"SubTotalLineDetail","SubTotalLineDetail":{}}],"TxnTaxDetail":{"TotalTax":0},"CustomerRef":{"value":"81","name":"JN"},"BillAddr":{"Id":"177","Line1":"null","City":"null","Country":"USA","CountrySubDivisionCode":"null","PostalCode":"null"},"ShipFromAddr":{"Id":"180","Line1":"123 Sierra Way","Line2":"San Pablo, CA  87999 US"},"SalesTermRef":{"value":"1","name":"Due on receipt"},"DueDate":"2022-08-03","TotalAmt":35.00,"ApplyTaxAfterDiscount":false,"PrintStatus":"NeedToPrint","EmailStatus":"NotSet","Balance":35.00},"time":"2022-08-03T23:47:22.908-07:00"}');
                
            }
            return res;
        }
    }
    
    @testSetup
    public static void setup()
    {
        Account newFirm = new Account(Name = 'Test Firm');
        insert newFirm;
        Id firmId = newFirm.Id;
        
        Id pricebookId = Test.getStandardPricebookId();
        
        //Create your product
        Product2 product1 = new Product2
            (
                Name = 'Test Product 1',
                ProductCode = 'Pro-X',
                isActive = true
            );
        insert product1;
        
        PricebookEntry pbEntry1 = new PricebookEntry
            (
                Pricebook2Id = pricebookId,
                Product2Id = product1.Id,
                UnitPrice = 50.00,
                IsActive = true
            );
        insert pbEntry1;
        
        Account currentFirm = [Select Id,Name from Account where Id = :firmId];
        
        Order newLeadOrder = new Order
            (
                EffectiveDate = date.today(),
                Name = 'Test LeadOrder', 
                Status= 'Pending',
                Account_Name__c = 'Test Account',
                AccountId = newFirm.Id,
                Price_Per_Lead__c = '1',
                Invoice_Amount__c = '100'
            );
        
        insert newLeadOrder;
        
        OrderItem newOrderItem = new OrderItem
            (
                Quantity = 2,
                Product2Id = product1.Id,
                OrderId = newLeadOrder.Id,
                Price_Book__c= pbEntry1.Id,
                UnitPrice = pbEntry1.UnitPrice
            );
        
        QBData__c QBRecord =  new QBData__c();
        QBRecord.Client_Id__c = '123456789';
        QBRecord.Client_Secret__c = '987654321';
        QBRecord.Auth_URL__c = 'www.google.tokens.com';
        QBRecord.Last_Updated__c = Datetime.now();
        QBRecord.Refresh_Token__c = 'xyz123456789';
        
        insert QBRecord;
    }
    
    
    @isTest
    public static void testCase1()
    { 
        Order currentLeadOrder = [Select Id from Order where Name = 'Test LeadOrder'];
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new Mock());
        QBInvoice.QBIntegration(currentLeadOrder.Id);
        Test.stopTest();
    }
    
    @isTest
    public static void testCase2()
    { 
        Order currentLeadOrder = [Select Id from Order where Name = 'Test LeadOrder'];
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new Mock1());
        QBInvoice.QBIntegration(currentLeadOrder.Id);
        Test.stopTest();
    }
    
    @isTest
    public static void testCase3()
    { 
        Order currentLeadOrder = [Select Id from Order where Name = 'Test LeadOrder'];
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new Mock2());
        QBInvoice.QBIntegration(currentLeadOrder.Id);
        Test.stopTest();
    }
    
    @isTest
    public static void testCase4()
    { 
        Order currentLeadOrder = [Select Id from Order where Name = 'Test LeadOrder'];
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new Mock3());
        QBInvoice.QBIntegration(currentLeadOrder.Id);
        Test.stopTest();
    }
    
    @isTest
    public static void testCase5()
    { 
        Order currentLeadOrder = [Select Id from Order where Name = 'Test LeadOrder'];
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new Mock4());
        QBInvoice.QBIntegration(currentLeadOrder.Id);
        Test.stopTest();
    }
    
    @isTest
    public static void testCase6()
    { 
        Order currentLeadOrder = [Select Id from Order where Name = 'Test LeadOrder'];
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new Mock5());
        QBInvoice.QBIntegration(currentLeadOrder.Id);
        Test.stopTest();
    }
    
    @isTest
    public static void testCase7()
    { 
        Order currentLeadOrder = [Select Id from Order where Name = 'Test LeadOrder'];
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new Mock6());
        QBInvoice.QBIntegration(currentLeadOrder.Id);
        Test.stopTest();
    }

    @isTest
    public static void testCase()
    { 
        Order currentLeadOrder = [Select Id from Order where Name = 'Test LeadOrder'];
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new Mock7());
        QBInvoice.QBIntegration(currentLeadOrder.Id);
        Test.stopTest();
    }
}