@isTest
public class PandaDocDraftTest
{
    private class Mock implements HttpCalloutMock
    {
        public HTTPResponse respond(HTTPRequest request)
        {
            HTTPResponse res = new HTTPResponse();
            res.setStatusCode(200);
            if (request.getEndpoint().endsWith('details'))
            { 
                res.setBody('{"id":"TsL6QrmtLbuWwCQJmVcwXR","name":"Updated IO","date_created":"2022-11-29T23:44:16.145627Z","date_modified":"2022-11-29T23:57:44.187659Z","created_by":{"id":"KoVouaVXmkz8qzHJdAGPbf","email":"accounting@expressmarketinginc.com","first_name":"Express","last_name":"Marketing","avatar":null,"membership_id":"QHEAF6WCMWSqvGtLoeyxFK"},"metadata":{},"tokens":[{"name":"Firms.POCFirstName","value":""},{"name":"Firms.POCLastName","value":""},{"name":"Firms.Phone","value":""},{"name":"LeadOrder.AccountName","value":""},{"name":"LeadOrder.BillingCity","value":""},{"name":"LeadOrder.BillingCode","value":""},{"name":"LeadOrder.BillingEmail","value":""},{"name":"LeadOrder.BillingState","value":""},{"name":"LeadOrder.BillingStreet","value":""},{"name":"LeadOrder.CampaignType","value":""},{"name":"LeadOrder.InvoiceAmount","value":""},{"name":"LeadOrder.InvoiceDate","value":""},{"name":"LeadOrder.OrderAmount","value":""},{"name":"LeadOrder.PricePerLead","value":""},{"name":"LeadOrder.Qualifiers","value":""}],"fields":[{"uuid":"07cdbefe-5785-4738-8a78-b3c7c2ae5874","name":"Initials","title":"","placeholder":"Initials","value":{},"assigned_to":{"id":"Lq2wbFsvFMopLAGUn668Tc","name":"Client","signing_order":"1","preassigned_person":null,"type":"role"},"field_id":"Initials2","type":"initials"},{"uuid":"5396bf8f-7603-481a-bb00-dcb8486ec1f8","name":"Initials","title":"","placeholder":"Initials","value":{},"assigned_to":{"id":"Lq2wbFsvFMopLAGUn668Tc","name":"Client","signing_order":"1","preassigned_person":null,"type":"role"},"field_id":"Initials1","type":"initials"},{"uuid":"997a846e-6d80-4979-bed2-469457c599c4","name":"Initials","title":"","placeholder":"Initials","value":{},"assigned_to":{"id":"Lq2wbFsvFMopLAGUn668Tc","name":"Client","signing_order":"1","preassigned_person":null,"type":"role"},"field_id":"Initials3","type":"initials"},{"uuid":"90fdf832-452a-403d-8ef2-fbe159f4b74e","name":"Initials","title":"","placeholder":"Initials","value":{},"assigned_to":{"id":"Lq2wbFsvFMopLAGUn668Tc","name":"Client","signing_order":"1","preassigned_person":null,"type":"role"},"field_id":"Initials4","type":"initials"},{"uuid":"c7055dea-d444-483a-8b2d-ef12601cd92b","name":"Initials","title":"","placeholder":"Initials","value":{},"assigned_to":{"id":"Lq2wbFsvFMopLAGUn668Tc","name":"Client","signing_order":"1","preassigned_person":null,"type":"role"},"field_id":"Initials5","type":"initials"},{"uuid":"c9e18eaa-5dec-4d9f-8754-74131eb7792d","name":"Signature","title":"","placeholder":"Signature","value":{},"assigned_to":{"id":"Lq2wbFsvFMopLAGUn668Tc","name":"Client","signing_order":"1","preassigned_person":null,"type":"role"},"field_id":"Signature1","type":"signature"},{"uuid":"4856aa7e-a28f-4065-9ab8-7cdf86e87bc6","name":"Date","title":"","placeholder":"Select date","value":null,"assigned_to":{"id":"Lq2wbFsvFMopLAGUn668Tc","name":"Client","signing_order":"1","preassigned_person":null,"type":"role"},"field_id":"Date1","type":"date","merge_field":null},{"uuid":"9c5ba787-894d-4c01-8b3e6f6d5276","name":"Initials","title":"","placeholder":"Initials","value":{},"assigned_to":{"id":"Lq2wbFsvFMopLAGUn668Tc","name":"Client","signing_order":"1","preassigned_person":null,"type":"role"},"field_id":"Initials6","type":"initials"}],"pricing":{},"tags":["Use Me"],"roles":[{"id":"Lq2wbFsvFMopLAGUn668Tc","name":"Client","signing_order":"1","preassigned_person":null},{"id":"4niRPZ3vZRzSCpUimCqSW6","name":"Matthew","signing_order":"2","preassigned_person":{"email":"matt.m@thelegalleads.com","type":"preassigned contact","placeholder_name":null,"placeholder_source":null}}],"version":"2","content_placeholders":[],"images":[]}}');
                
            }else if(request.getMethod().equals('POST'))
            {
                res.setBody('{"id":"WrPJERrnroUpMFACc6eqo2","name":"LogicMount - 0.00 - Roundup - 12/15/2022","status":"document.uploaded","date_created":"2022-12-16T12:28:41.237788Z","date_modified":"2022-12-16T12:28:41.237788Z","expiration_date":null,"version":null,"uuid":"WrPJERrnroUpMFACc6eqo2","links":[{"rel":"status","href":"https://api.pandadoc.com/public/v1/documents/WrPJERrnroUpMFACc6eqo2","type":"GET"}],"info_message":"You need to poll the Document Status method until the status will be changed to document.draft"}');
                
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
            if (request.getEndpoint().endsWith('details'))
            { 
                res.setBody('{"id":"TsL6QrmtLbuWwCQJmVcwXR","name":"Updated IO","date_created":"2022-11-29T23:44:16.145627Z","date_modified":"2022-11-29T23:57:44.187659Z","created_by":{"id":"KoVouaVXmkz8qzHJdAGPbf","email":"accounting@expressmarketinginc.com","first_name":"Express","last_name":"Marketing","avatar":null,"membership_id":"QHEAF6WCMWSqvGtLoeyxFK"},"metadata":{},"tokens":[{"name":"Firms.POCFirstName","value":""},{"name":"Firms.POCLastName","value":""},{"name":"Firms.Phone","value":""},{"name":"LeadOrder.AccountName","value":""},{"name":"LeadOrder.BillingCity","value":""},{"name":"LeadOrder.BillingCode","value":""},{"name":"LeadOrder.BillingEmail","value":""},{"name":"LeadOrder.BillingState","value":""},{"name":"LeadOrder.BillingStreet","value":""},{"name":"LeadOrder.CampaignType","value":""},{"name":"LeadOrder.InvoiceAmount","value":""},{"name":"LeadOrder.InvoiceDate","value":""},{"name":"LeadOrder.OrderAmount","value":""},{"name":"LeadOrder.PricePerLead","value":""},{"name":"LeadOrder.Qualifiers","value":""}],"fields":[{"uuid":"07cdbefe-5785-4738-8a78-b3c7c2ae5874","name":"Initials","title":"","placeholder":"Initials","value":{},"assigned_to":{"id":"Lq2wbFsvFMopLAGUn668Tc","name":"Client","signing_order":"1","preassigned_person":null,"type":"role"},"field_id":"Initials2","type":"initials"},{"uuid":"5396bf8f-7603-481a-bb00-dcb8486ec1f8","name":"Initials","title":"","placeholder":"Initials","value":{},"assigned_to":{"id":"Lq2wbFsvFMopLAGUn668Tc","name":"Client","signing_order":"1","preassigned_person":null,"type":"role"},"field_id":"Initials1","type":"initials"},{"uuid":"997a846e-6d80-4979-bed2-469457c599c4","name":"Initials","title":"","placeholder":"Initials","value":{},"assigned_to":{"id":"Lq2wbFsvFMopLAGUn668Tc","name":"Client","signing_order":"1","preassigned_person":null,"type":"role"},"field_id":"Initials3","type":"initials"},{"uuid":"90fdf832-452a-403d-8ef2-fbe159f4b74e","name":"Initials","title":"","placeholder":"Initials","value":{},"assigned_to":{"id":"Lq2wbFsvFMopLAGUn668Tc","name":"Client","signing_order":"1","preassigned_person":null,"type":"role"},"field_id":"Initials4","type":"initials"},{"uuid":"c7055dea-d444-483a-8b2d-ef12601cd92b","name":"Initials","title":"","placeholder":"Initials","value":{},"assigned_to":{"id":"Lq2wbFsvFMopLAGUn668Tc","name":"Client","signing_order":"1","preassigned_person":null,"type":"role"},"field_id":"Initials5","type":"initials"},{"uuid":"c9e18eaa-5dec-4d9f-8754-74131eb7792d","name":"Signature","title":"","placeholder":"Signature","value":{},"assigned_to":{"id":"Lq2wbFsvFMopLAGUn668Tc","name":"Client","signing_order":"1","preassigned_person":null,"type":"role"},"field_id":"Signature1","type":"signature"},{"uuid":"4856aa7e-a28f-4065-9ab8-7cdf86e87bc6","name":"Date","title":"","placeholder":"Select date","value":null,"assigned_to":{"id":"Lq2wbFsvFMopLAGUn668Tc","name":"Client","signing_order":"1","preassigned_person":null,"type":"role"},"field_id":"Date1","type":"date","merge_field":null},{"uuid":"9c5ba787-894d-4c01-8b3e6f6d5276","name":"Initials","title":"","placeholder":"Initials","value":{},"assigned_to":{"id":"Lq2wbFsvFMopLAGUn668Tc","name":"Client","signing_order":"1","preassigned_person":null,"type":"role"},"field_id":"Initials6","type":"initials"}],"pricing":{},"tags":["Use Me"],"roles":[{"id":"Lq2wbFsvFMopLAGUn668Tc","name":"Client","signing_order":"1","preassigned_person":null},{"id":"4niRPZ3vZRzSCpUimCqSW6","name":"Matthew","signing_order":"2","preassigned_person":{"email":"matt.m@thelegalleads.com","type":"preassigned contact","placeholder_name":null,"placeholder_source":null}}],"version":"2","content_placeholders":[],"images":[]}}');
                
            }else if(request.getMethod().equals('POST'))
            {
                res.setBody('{"id":"","name":"LogicMount - 0.00 - Roundup - 12/15/2022","status":"document.uploaded","date_created":"2022-12-16T12:28:41.237788Z","date_modified":"2022-12-16T12:28:41.237788Z","expiration_date":null,"version":null,"uuid":"WrPJERrnroUpMFACc6eqo2","links":[{"rel":"status","href":"https://api.pandadoc.com/public/v1/documents/WrPJERrnroUpMFACc6eqo2","type":"GET"}],"info_message":"You need to poll the Document Status method until the status will be changed to document.draft"}');
                
            }
            return res;
        }
        
    }
    
    
    private class Mock1 implements HttpCalloutMock
    {
        public HTTPResponse respond(HTTPRequest request)
        {
            HTTPResponse res = new HTTPResponse();
            
            if (request.getEndpoint().endsWith('details'))
            { 
                res.setStatusCode(400);
                res.setBody('{"id":"TsL6QrmtLbuWwCQJmVcwXR","name":"Updated IO","date_created":"2022-11-29T23:44:16.145627Z","date_modified":"2022-11-29T23:57:44.187659Z","created_by":{"id":"KoVouaVXmkz8qzHJdAGPbf","email":"accounting@expressmarketinginc.com","first_name":"Express","last_name":"Marketing","avatar":null,"membership_id":"QHEAF6WCMWSqvGtLoeyxFK"},"metadata":{},"tokens":[{"name":"Firms.POCFirstName","value":""},{"name":"Firms.POCLastName","value":""},{"name":"Firms.Phone","value":""},{"name":"LeadOrder.AccountName","value":""},{"name":"LeadOrder.BillingCity","value":""},{"name":"LeadOrder.BillingCode","value":""},{"name":"LeadOrder.BillingEmail","value":""},{"name":"LeadOrder.BillingState","value":""},{"name":"LeadOrder.BillingStreet","value":""},{"name":"LeadOrder.CampaignType","value":""},{"name":"LeadOrder.InvoiceAmount","value":""},{"name":"LeadOrder.InvoiceDate","value":""},{"name":"LeadOrder.OrderAmount","value":""},{"name":"LeadOrder.PricePerLead","value":""},{"name":"LeadOrder.Qualifiers","value":""}],"fields":[{"uuid":"07cdbefe-5785-4738-8a78-b3c7c2ae5874","name":"Initials","title":"","placeholder":"Initials","value":{},"assigned_to":{"id":"Lq2wbFsvFMopLAGUn668Tc","name":"Client","signing_order":"1","preassigned_person":null,"type":"role"},"field_id":"Initials2","type":"initials"},{"uuid":"5396bf8f-7603-481a-bb00-dcb8486ec1f8","name":"Initials","title":"","placeholder":"Initials","value":{},"assigned_to":{"id":"Lq2wbFsvFMopLAGUn668Tc","name":"Client","signing_order":"1","preassigned_person":null,"type":"role"},"field_id":"Initials1","type":"initials"},{"uuid":"997a846e-6d80-4979-bed2-469457c599c4","name":"Initials","title":"","placeholder":"Initials","value":{},"assigned_to":{"id":"Lq2wbFsvFMopLAGUn668Tc","name":"Client","signing_order":"1","preassigned_person":null,"type":"role"},"field_id":"Initials3","type":"initials"},{"uuid":"90fdf832-452a-403d-8ef2-fbe159f4b74e","name":"Initials","title":"","placeholder":"Initials","value":{},"assigned_to":{"id":"Lq2wbFsvFMopLAGUn668Tc","name":"Client","signing_order":"1","preassigned_person":null,"type":"role"},"field_id":"Initials4","type":"initials"},{"uuid":"c7055dea-d444-483a-8b2d-ef12601cd92b","name":"Initials","title":"","placeholder":"Initials","value":{},"assigned_to":{"id":"Lq2wbFsvFMopLAGUn668Tc","name":"Client","signing_order":"1","preassigned_person":null,"type":"role"},"field_id":"Initials5","type":"initials"},{"uuid":"c9e18eaa-5dec-4d9f-8754-74131eb7792d","name":"Signature","title":"","placeholder":"Signature","value":{},"assigned_to":{"id":"Lq2wbFsvFMopLAGUn668Tc","name":"Client","signing_order":"1","preassigned_person":null,"type":"role"},"field_id":"Signature1","type":"signature"},{"uuid":"4856aa7e-a28f-4065-9ab8-7cdf86e87bc6","name":"Date","title":"","placeholder":"Select date","value":null,"assigned_to":{"id":"Lq2wbFsvFMopLAGUn668Tc","name":"Client","signing_order":"1","preassigned_person":null,"type":"role"},"field_id":"Date1","type":"date","merge_field":null},{"uuid":"9c5ba787-894d-4c01-8b3e6f6d5276","name":"Initials","title":"","placeholder":"Initials","value":{},"assigned_to":{"id":"Lq2wbFsvFMopLAGUn668Tc","name":"Client","signing_order":"1","preassigned_person":null,"type":"role"},"field_id":"Initials6","type":"initials"}],"pricing":{},"tags":["Use Me"],"roles":[{"id":"Lq2wbFsvFMopLAGUn668Tc","name":"Client","signing_order":"1","preassigned_person":null},{"id":"4niRPZ3vZRzSCpUimCqSW6","name":"Matthew","signing_order":"2","preassigned_person":{"email":"matt.m@thelegalleads.com","type":"preassigned contact","placeholder_name":null,"placeholder_source":null}}],"version":"2","content_placeholders":[],"images":[]}}');
                
            }else if(request.getMethod().equals('POST'))
            {
                res.setStatusCode(400);
                res.setBody('{"id":"WrPJERrnroUpMFACc6eqo2","name":"LogicMount - 0.00 - Roundup - 12/15/2022","status":"document.uploaded","date_created":"2022-12-16T12:28:41.237788Z","date_modified":"2022-12-16T12:28:41.237788Z","expiration_date":null,"version":null,"uuid":"WrPJERrnroUpMFACc6eqo2","links":[{"rel":"status","href":"https://api.pandadoc.com/public/v1/documents/WrPJERrnroUpMFACc6eqo2","type":"GET"}],"info_message":"You need to poll the Document Status method until the status will be changed to document.draft"}');
                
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
            if (request.getEndpoint().endsWith('details'))
            { 
                res.setStatusCode(400);
                res.setBody('{"id":"TsL6QrmtLbuWwCQJmVcwXR","name":"Updated IO","date_created":"2022-11-29T23:44:16.145627Z","date_modified":"2022-11-29T23:57:44.187659Z","created_by":{"id":"KoVouaVXmkz8qzHJdAGPbf","email":"accounting@expressmarketinginc.com","first_name":"Express","last_name":"Marketing","avatar":null,"membership_id":"QHEAF6WCMWSqvGtLoeyxFK"},"metadata":{},"tokens":[{"name":"Firms.POCFirstName","value":""},{"name":"Firms.POCLastName","value":""},{"name":"Firms.Phone","value":""},{"name":"LeadOrder.AccountName","value":""},{"name":"LeadOrder.BillingCity","value":""},{"name":"LeadOrder.BillingCode","value":""},{"name":"LeadOrder.BillingEmail","value":""},{"name":"LeadOrder.BillingState","value":""},{"name":"LeadOrder.BillingStreet","value":""},{"name":"LeadOrder.CampaignType","value":""},{"name":"LeadOrder.InvoiceAmount","value":""},{"name":"LeadOrder.InvoiceDate","value":""},{"name":"LeadOrder.OrderAmount","value":""},{"name":"LeadOrder.PricePerLead","value":""},{"name":"LeadOrder.Qualifiers","value":""}],"fields":[{"uuid":"07cdbefe-5785-4738-8a78-b3c7c2ae5874","name":"Initials","title":"","placeholder":"Initials","value":{},"assigned_to":{"id":"Lq2wbFsvFMopLAGUn668Tc","name":"Client","signing_order":"1","preassigned_person":null,"type":"role"},"field_id":"Initials2","type":"initials"},{"uuid":"5396bf8f-7603-481a-bb00-dcb8486ec1f8","name":"Initials","title":"","placeholder":"Initials","value":{},"assigned_to":{"id":"Lq2wbFsvFMopLAGUn668Tc","name":"Client","signing_order":"1","preassigned_person":null,"type":"role"},"field_id":"Initials1","type":"initials"},{"uuid":"997a846e-6d80-4979-bed2-469457c599c4","name":"Initials","title":"","placeholder":"Initials","value":{},"assigned_to":{"id":"Lq2wbFsvFMopLAGUn668Tc","name":"Client","signing_order":"1","preassigned_person":null,"type":"role"},"field_id":"Initials3","type":"initials"},{"uuid":"90fdf832-452a-403d-8ef2-fbe159f4b74e","name":"Initials","title":"","placeholder":"Initials","value":{},"assigned_to":{"id":"Lq2wbFsvFMopLAGUn668Tc","name":"Client","signing_order":"1","preassigned_person":null,"type":"role"},"field_id":"Initials4","type":"initials"},{"uuid":"c7055dea-d444-483a-8b2d-ef12601cd92b","name":"Initials","title":"","placeholder":"Initials","value":{},"assigned_to":{"id":"Lq2wbFsvFMopLAGUn668Tc","name":"Client","signing_order":"1","preassigned_person":null,"type":"role"},"field_id":"Initials5","type":"initials"},{"uuid":"c9e18eaa-5dec-4d9f-8754-74131eb7792d","name":"Signature","title":"","placeholder":"Signature","value":{},"assigned_to":{"id":"Lq2wbFsvFMopLAGUn668Tc","name":"Client","signing_order":"1","preassigned_person":null,"type":"role"},"field_id":"Signature1","type":"signature"},{"uuid":"4856aa7e-a28f-4065-9ab8-7cdf86e87bc6","name":"Date","title":"","placeholder":"Select date","value":null,"assigned_to":{"id":"Lq2wbFsvFMopLAGUn668Tc","name":"Client","signing_order":"1","preassigned_person":null,"type":"role"},"field_id":"Date1","type":"date","merge_field":null},{"uuid":"9c5ba787-894d-4c01-8b3e6f6d5276","name":"Initials","title":"","placeholder":"Initials","value":{},"assigned_to":{"id":"Lq2wbFsvFMopLAGUn668Tc","name":"Client","signing_order":"1","preassigned_person":null,"type":"role"},"field_id":"Initials6","type":"initials"}],"pricing":{},"tags":["Use Me"],"roles":[{"id":"Lq2wbFsvFMopLAGUn668Tc","name":"Client","signing_order":"1","preassigned_person":null},{"id":"4niRPZ3vZRzSCpUimCqSW6","name":"Matthew","signing_order":"2","preassigned_person":{"email":"matt.m@thelegalleads.com","type":"preassigned contact","placeholder_name":null,"placeholder_source":null}}],"version":"2","content_placeholders":[],"images":[]}}');
                
            }else if(request.getMethod().equals('POST'))
            {
                res.setBody('{"id":"WrPJERrnroUpMFACc6eqo2","name":"LogicMount - 0.00 - Roundup - 12/15/2022","status":"document.uploaded","date_created":"2022-12-16T12:28:41.237788Z","date_modified":"2022-12-16T12:28:41.237788Z","expiration_date":null,"version":null,"uuid":"WrPJERrnroUpMFACc6eqo2","links":[{"rel":"status","href":"https://api.pandadoc.com/public/v1/documents/WrPJERrnroUpMFACc6eqo2","type":"GET"}],"info_message":"You need to poll the Document Status method until the status will be changed to document.draft"}');
                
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
            if (request.getEndpoint().endsWith('details'))
            { 
                
                res.setBody('{"id":"TsL6QrmtLbuWwCQJmVcwXR","name":"Updated IO","date_created":"2022-11-29T23:44:16.145627Z","date_modified":"2022-11-29T23:57:44.187659Z","created_by":{"id":"KoVouaVXmkz8qzHJdAGPbf","email":"accounting@expressmarketinginc.com","first_name":"Express","last_name":"Marketing","avatar":null,"membership_id":"QHEAF6WCMWSqvGtLoeyxFK"},"metadata":{},"tokens":[{"name":"Firms.POCFirstName","value":""},{"name":"Firms.POCLastName","value":""},{"name":"Firms.Phone","value":""},{"name":"LeadOrder.AccountName","value":""},{"name":"LeadOrder.BillingCity","value":""},{"name":"LeadOrder.BillingCode","value":""},{"name":"LeadOrder.BillingEmail","value":""},{"name":"LeadOrder.BillingState","value":""},{"name":"LeadOrder.BillingStreet","value":""},{"name":"LeadOrder.CampaignType","value":""},{"name":"LeadOrder.InvoiceAmount","value":""},{"name":"LeadOrder.InvoiceDate","value":""},{"name":"LeadOrder.OrderAmount","value":""},{"name":"LeadOrder.PricePerLead","value":""},{"name":"LeadOrder.Qualifiers","value":""}],"fields":[{"uuid":"07cdbefe-5785-4738-8a78-b3c7c2ae5874","name":"Initials","title":"","placeholder":"Initials","value":{},"assigned_to":{"id":"Lq2wbFsvFMopLAGUn668Tc","name":"Client","signing_order":"1","preassigned_person":null,"type":"role"},"field_id":"Initials2","type":"initials"},{"uuid":"5396bf8f-7603-481a-bb00-dcb8486ec1f8","name":"Initials","title":"","placeholder":"Initials","value":{},"assigned_to":{"id":"Lq2wbFsvFMopLAGUn668Tc","name":"Client","signing_order":"1","preassigned_person":null,"type":"role"},"field_id":"Initials1","type":"initials"},{"uuid":"997a846e-6d80-4979-bed2-469457c599c4","name":"Initials","title":"","placeholder":"Initials","value":{},"assigned_to":{"id":"Lq2wbFsvFMopLAGUn668Tc","name":"Client","signing_order":"1","preassigned_person":null,"type":"role"},"field_id":"Initials3","type":"initials"},{"uuid":"90fdf832-452a-403d-8ef2-fbe159f4b74e","name":"Initials","title":"","placeholder":"Initials","value":{},"assigned_to":{"id":"Lq2wbFsvFMopLAGUn668Tc","name":"Client","signing_order":"1","preassigned_person":null,"type":"role"},"field_id":"Initials4","type":"initials"},{"uuid":"c7055dea-d444-483a-8b2d-ef12601cd92b","name":"Initials","title":"","placeholder":"Initials","value":{},"assigned_to":{"id":"Lq2wbFsvFMopLAGUn668Tc","name":"Client","signing_order":"1","preassigned_person":null,"type":"role"},"field_id":"Initials5","type":"initials"},{"uuid":"c9e18eaa-5dec-4d9f-8754-74131eb7792d","name":"Signature","title":"","placeholder":"Signature","value":{},"assigned_to":{"id":"Lq2wbFsvFMopLAGUn668Tc","name":"Client","signing_order":"1","preassigned_person":null,"type":"role"},"field_id":"Signature1","type":"signature"},{"uuid":"4856aa7e-a28f-4065-9ab8-7cdf86e87bc6","name":"Date","title":"","placeholder":"Select date","value":null,"assigned_to":{"id":"Lq2wbFsvFMopLAGUn668Tc","name":"Client","signing_order":"1","preassigned_person":null,"type":"role"},"field_id":"Date1","type":"date","merge_field":null},{"uuid":"9c5ba787-894d-4c01-8b3e6f6d5276","name":"Initials","title":"","placeholder":"Initials","value":{},"assigned_to":{"id":"Lq2wbFsvFMopLAGUn668Tc","name":"Client","signing_order":"1","preassigned_person":null,"type":"role"},"field_id":"Initials6","type":"initials"}],"pricing":{},"tags":["Use Me"],"roles":[{"id":"Lq2wbFsvFMopLAGUn668Tc","name":"Client","signing_order":"1","preassigned_person":null},{"id":"4niRPZ3vZRzSCpUimCqSW6","name":"Matthew","signing_order":"2","preassigned_person":{"email":"matt.m@thelegalleads.com","type":"preassigned contact","placeholder_name":null,"placeholder_source":null}}],"version":"2","content_placeholders":[],"images":[]}}');
                
            }else if(request.getMethod().equals('POST'))
            {
                res.setStatusCode(400);
                res.setBody('{"id":"WrPJERrnroUpMFACc6eqo2","name":"LogicMount - 0.00 - Roundup - 12/15/2022","status":"document.uploaded","date_created":"2022-12-16T12:28:41.237788Z","date_modified":"2022-12-16T12:28:41.237788Z","expiration_date":null,"version":null,"uuid":"WrPJERrnroUpMFACc6eqo2","links":[{"rel":"status","href":"https://api.pandadoc.com/public/v1/documents/WrPJERrnroUpMFACc6eqo2","type":"GET"}],"info_message":"You need to poll the Document Status method until the status will be changed to document.draft"}');
                
            }
            return res;
        }
        
    }

    private class Mock5 implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest request) {
            HTTPResponse response = new HTTPResponse();
            if(request.getEndpoint().contains('tag') && request.getMethod() == 'GET'){
                response.setStatusCode(400);
                response.setBody('');
            }
            else if (request.getEndpoint().endsWith('details')){ 
                response.setStatusCode(200);
                response.setBody('{"id":"TsL6QrmtLbuWwCQJmVcwXR","name":"Updated IO","date_created":"2022-11-29T23:44:16.145627Z","date_modified":"2022-11-29T23:57:44.187659Z","created_by":{"id":"KoVouaVXmkz8qzHJdAGPbf","email":"accounting@expressmarketinginc.com","first_name":"Express","last_name":"Marketing","avatar":null,"membership_id":"QHEAF6WCMWSqvGtLoeyxFK"},"metadata":{},"tokens":[{"name":"Firms.POCFirstName","value":""},{"name":"Firms.POCLastName","value":""},{"name":"Firms.Phone","value":""},{"name":"LeadOrder.AccountName","value":""},{"name":"LeadOrder.BillingCity","value":""},{"name":"LeadOrder.BillingCode","value":""},{"name":"LeadOrder.BillingEmail","value":""},{"name":"LeadOrder.BillingState","value":""},{"name":"LeadOrder.BillingStreet","value":""},{"name":"LeadOrder.CampaignType","value":""},{"name":"LeadOrder.InvoiceAmount","value":""},{"name":"LeadOrder.InvoiceDate","value":""},{"name":"LeadOrder.OrderAmount","value":""},{"name":"LeadOrder.PricePerLead","value":""},{"name":"LeadOrder.Qualifiers","value":""}],"fields":[{"uuid":"07cdbefe-5785-4738-8a78-b3c7c2ae5874","name":"Initials","title":"","placeholder":"Initials","value":{},"assigned_to":{"id":"Lq2wbFsvFMopLAGUn668Tc","name":"Client","signing_order":"1","preassigned_person":null,"type":"role"},"field_id":"Initials2","type":"initials"},{"uuid":"5396bf8f-7603-481a-bb00-dcb8486ec1f8","name":"Initials","title":"","placeholder":"Initials","value":{},"assigned_to":{"id":"Lq2wbFsvFMopLAGUn668Tc","name":"Client","signing_order":"1","preassigned_person":null,"type":"role"},"field_id":"Initials1","type":"initials"},{"uuid":"997a846e-6d80-4979-bed2-469457c599c4","name":"Initials","title":"","placeholder":"Initials","value":{},"assigned_to":{"id":"Lq2wbFsvFMopLAGUn668Tc","name":"Client","signing_order":"1","preassigned_person":null,"type":"role"},"field_id":"Initials3","type":"initials"},{"uuid":"90fdf832-452a-403d-8ef2-fbe159f4b74e","name":"Initials","title":"","placeholder":"Initials","value":{},"assigned_to":{"id":"Lq2wbFsvFMopLAGUn668Tc","name":"Client","signing_order":"1","preassigned_person":null,"type":"role"},"field_id":"Initials4","type":"initials"},{"uuid":"c7055dea-d444-483a-8b2d-ef12601cd92b","name":"Initials","title":"","placeholder":"Initials","value":{},"assigned_to":{"id":"Lq2wbFsvFMopLAGUn668Tc","name":"Client","signing_order":"1","preassigned_person":null,"type":"role"},"field_id":"Initials5","type":"initials"},{"uuid":"c9e18eaa-5dec-4d9f-8754-74131eb7792d","name":"Signature","title":"","placeholder":"Signature","value":{},"assigned_to":{"id":"Lq2wbFsvFMopLAGUn668Tc","name":"Client","signing_order":"1","preassigned_person":null,"type":"role"},"field_id":"Signature1","type":"signature"},{"uuid":"4856aa7e-a28f-4065-9ab8-7cdf86e87bc6","name":"Date","title":"","placeholder":"Select date","value":null,"assigned_to":{"id":"Lq2wbFsvFMopLAGUn668Tc","name":"Client","signing_order":"1","preassigned_person":null,"type":"role"},"field_id":"Date1","type":"date","merge_field":null},{"uuid":"9c5ba787-894d-4c01-8b3e6f6d5276","name":"Initials","title":"","placeholder":"Initials","value":{},"assigned_to":{"id":"Lq2wbFsvFMopLAGUn668Tc","name":"Client","signing_order":"1","preassigned_person":null,"type":"role"},"field_id":"Initials6","type":"initials"}],"pricing":{},"tags":["Use Me"],"roles":[{"id":"Lq2wbFsvFMopLAGUn668Tc","name":"Client","signing_order":"1","preassigned_person":null},{"id":"4niRPZ3vZRzSCpUimCqSW6","name":"Matthew","signing_order":"2","preassigned_person":{"email":"matt.m@thelegalleads.com","type":"preassigned contact","placeholder_name":null,"placeholder_source":null}}],"version":"2","content_placeholders":[],"images":[]}}');
            }
            return response;
        }
    }
    private class Mock6 implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest request) {
            HTTPResponse response = new HTTPResponse();
            
                response.setStatusCode(200);
response.setBody('{ "results": [ { "id": "TsL6QrmtLbuWwCQJmVcwXR", "roles":[{"id":"Lq2wbFsvFMopLAGUn668Tc","name":"Client","signing_order":"1","preassigned_person":null},{"id":"4niRPZ3vZRzSCpUimCqSW6","name":"Matthew","signing_order":"2","preassigned_person":{"email":"matt.m@thelegalleads.com","type":"preassigned contact","placeholder_name":null,"placeholder_source":null}}] } ] }');
            return response;
        }
    }
    private class Mock7 implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest request) {
            HTTPResponse response = new HTTPResponse();
            if(request.getEndpoint().contains('tag') && request.getMethod() == 'GET'){
                response.setStatusCode(200);
                response.setBody('{ "results": [ { "id": "TsL6QrmtLbuWwCQJmVcwXR" } ] }');
            }
            else if(request.getEndpoint().contains('documents') && request.getMethod() == 'POST'){
                response.setStatusCode(200);
                response.setBody('{"id":"WrPJERrnroUpMFACc6eqo2","name":"LogicMount - 0.00 - Roundup - 12/15/2022","status":"document.uploaded","date_created":"2022-12-16T12:28:41.237788Z","date_modified":"2022-12-16T12:28:41.237788Z","expiration_date":null,"version":null,"uuid":"WrPJERrnroUpMFACc6eqo2","links":[{"rel":"status","href":"https://api.pandadoc.com/public/v1/documents/WrPJERrnroUpMFACc6eqo2","type":"GET"}],"info_message":"You need to poll the Document Status method until the status will be changed to document.draft"}');
                
            }
            return response;
        }
    }
    
    @isTest
    public static void testCase1()
    { 
        Account firmRecord = new Account(Name='Test Firm'); 
        insert firmRecord;
        
        Order orderRecord = new Order(EffectiveDate=date.today(), AccountId= firmRecord.Id, Status='Pending', Invoice_Date__c= date.today(), Description='aasdsad adssad', Promoter__c=true);
        insert orderRecord;
        
        Test.startTest();
        
        PandaDocDraft.createDocument(orderRecord.Id);
        
        Test.stopTest();
    }
    
    @isTest
    public static void testCase2()
    { 
        Account firmRecord = new Account(Name='Test Firm'); 
        insert firmRecord;
        
        Order orderRecord = new Order(EffectiveDate=date.today(), AccountId= firmRecord.Id,Status='Pending', Invoice_Date__c= date.today(), Description='aasdsad adssad', Promoter__c=true);
        insert orderRecord;
        
        Test.startTest();
        
        Test.setMock(HttpCalloutMock.class, new Mock());
        
        PandaDocDraft.createDocument(orderRecord.Id);
        
        Test.stopTest();
    }
    
    @isTest
    public static void testCase3()
    { 
        Account firmRecord = new Account(Name='Test Firm'); 
        insert firmRecord;
        
        Order orderRecord = new Order(EffectiveDate=date.today(), AccountId= firmRecord.Id, Status='Pending', Invoice_Date__c= date.today(), Description='aasdsad adssad', Promoter__c=true);
        insert orderRecord;
        
        Test.startTest();
        
        Test.setMock(HttpCalloutMock.class, new Mock1());
        
        PandaDocDraft.createDocument(orderRecord.Id);
        
        Test.stopTest();
    }
    
    @isTest
    public static void testCase4()
    { 
        Account firmRecord = new Account(Name='Test Firm'); 
        insert firmRecord;
        
        Order orderRecord = new Order(EffectiveDate=date.today(), AccountId= firmRecord.Id, Status='Pending', Invoice_Date__c= date.today(), Description='aasdsad adssad', Promoter__c=true);
        insert orderRecord;
        
        Test.startTest();
        
        Test.setMock(HttpCalloutMock.class, new Mock2());
        
        PandaDocDraft.createDocument(orderRecord.Id);
        
        Test.stopTest();
    }
    
    @isTest
    public static void testCase5()
    { 
        Account firmRecord = new Account(Name='Test Firm'); 
        insert firmRecord;
        
        Order orderRecord = new Order(EffectiveDate=date.today(), AccountId= firmRecord.Id, Status='Pending', Invoice_Date__c= date.today(), Description='aasdsad adssad', Promoter__c=true);
        insert orderRecord;
        
        Test.startTest();
        
        Test.setMock(HttpCalloutMock.class, new Mock3());
        
        PandaDocDraft.createDocument(orderRecord.Id);
        
        Test.stopTest();
    }
    @isTest
    public static void testCase6()
    { 
        Account firmRecord = new Account(Name='Test Firm'); 
        insert firmRecord;
        
        Order orderRecord = new Order(EffectiveDate=date.today(), AccountId= firmRecord.Id, Status='Pending', Invoice_Date__c= date.today(), Description='aasdsad adssad', Promoter__c=true);
        insert orderRecord;
        Test.startTest();
        
        Test.setMock(HttpCalloutMock.class, new Mock3());
        
        PandaDocDraft.createDocument(orderRecord.Id);
        
        Test.stopTest();
    }
    @isTest
    public static void testCase7()
    { 
        Account firmRecord = new Account(Name='Test Firm'); 
        insert firmRecord;
        
        Order orderRecord = new Order(EffectiveDate=date.today(), AccountId= firmRecord.Id, Status='Pending', Invoice_Date__c= date.today(), Description='aasdsad adssad', Promoter__c=false);
        insert orderRecord;
        Test.startTest();
        
        Test.setMock(HttpCalloutMock.class, new Mock4());
        
        PandaDocDraft.createDocument(orderRecord.Id);
        
        Test.stopTest();
    }
    @isTest
    public static void testCase8()
    { 
        Account firmRecord = new Account(Name='Test Firm'); 
        insert firmRecord;
        
        Order orderRecord = new Order(EffectiveDate=date.today(), AccountId= firmRecord.Id, Status='Pending', Invoice_Date__c= date.today(), Description='aasdsad adssad', Promoter__c=false);
        insert orderRecord;
        Test.startTest();
        
        Test.setMock(HttpCalloutMock.class, new Mock());
        
        PandaDocDraft.createDocument(orderRecord.Id);
        
        Test.stopTest();
    }
    @isTest
    public static void testCase9()
    { 
        Account firmRecord = new Account(Name='Test Firm'); 
        insert firmRecord;
        
        Order orderRecord = new Order(EffectiveDate=date.today(), AccountId= firmRecord.Id, Status='Pending', Invoice_Date__c= date.today(), PandaDoc_Document_ID__c='123456789', Description='aasdsad adssad', Promoter__c=false);
        insert orderRecord;
        Test.startTest();
        
        PandaDocDraft.createDocument(orderRecord.Id);
        
        Test.stopTest();
    }
    @isTest
    public static void testCase10(){
        Account firmRecord = new Account(Name = 'Test Firm');
        insert firmRecord;
        Order orderRecord = new Order(EffectiveDate=date.today(), AccountId= firmRecord.Id, Status='Pending', Invoice_Date__c= date.today(), Contract_Type__c='Partial Payment', PandaDoc_Document_ID__c='123456789', Description='aasdsad adssad', Promoter__c=false);
        insert orderRecord;
        
        Test.startTest();
        
        PandaDocDraft.createDocument(orderRecord.Id);
        
        Test.stopTest();
    }
    /*
    @isTest
    public static void testCase11(){
        Account firmRecord = new Account(Name = 'Test Firm');
        insert firmRecord;
        Order orderRecord = new Order(EffectiveDate=date.today(), AccountId= firmRecord.Id, Status='Pending', Second_Invoice_Date__c = date.today(), Contract_Type__c='Partial Payment', PandaDoc_Document_ID__c='123456789', Description='aasdsad adssad', Promoter__c=false);
        insert orderRecord;
        Test.startTest();
        PandaDocDraft.createDocument(orderRecord.Id);
        Test.stopTest();
    }
    */
    @isTest
    public static void testCase11(){
        Account firmRecord = new Account(Name = 'Test Firm');
        insert firmRecord;
        Order orderRecord = new Order(EffectiveDate=date.today(), AccountId= firmRecord.Id, Status='Pending', Invoice_Date__c= date.today(), Contract_Type__c='Partial Payment', Description='aasdsad adssad', Promoter__c=false);
        insert orderRecord;
        Test.startTest();
        PandaDocDraft.createDocument(orderRecord.Id);
        Test.stopTest();
    }
    @isTest
    public static void testCase12(){
        Account firmRecord = new Account(Name = 'Test Firm');
        insert firmRecord;
        Order orderRecord = new Order(EffectiveDate=date.today(), AccountId= firmRecord.Id, Status='Pending', Second_Invoice_Date__c = date.today(), Contract_Type__c='Partial Payment', PandaDoc_Document_ID__c='123456789', Description='aasdsad adssad', Promoter__c=false);
        insert orderRecord;
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new Mock5());
        PandaDocDraft.createDocument(orderRecord.Id);
        Test.stopTest();
    }
    @isTest
    public static void testCase13(){
        Account firmRecord = new Account(Name = 'Test Firm');
        insert firmRecord;
        Order orderRecord = new Order(EffectiveDate=date.today(), AccountId= firmRecord.Id, Status='Pending', Second_Invoice_Date__c = date.today(), Contract_Type__c='Partial Payment', Description='aasdsad adssad', Promoter__c=false);
        insert orderRecord;
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new Mock6());
        PandaDocDraft.createDocument(orderRecord.Id);
        Test.stopTest();
    }
    @isTest
    public static void testCase14(){
        Account firmRecord = new Account(Name = 'Test Firm');
        insert firmRecord;
        Order orderRecord = new Order(EffectiveDate=date.today(), AccountId=firmRecord.Id, Status='Pending', Second_Invoice_Date__c = date.today(), Contract_Type__c='Partial Payment', PandaDoc_Document_ID__c='123456789', Description='aasdsad adssad', Promoter__c=false);
        insert orderRecord;
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new Mock7());
        
        PandaDocDraft.createDocument(orderRecord.Id);
        Test.stopTest();
    }
    @isTest
    public static void testCase15(){
        Account firmRecord = new Account(Name = 'Test Firm');
        insert firmRecord;
        Order orderRecord = new Order(EffectiveDate=date.today(), AccountId=firmRecord.Id, Status='Pending', Second_Invoice_Date__c = date.today(), 
        Contract_Type__c='Partial Payment', Description='aasdsad adssad', Promoter__c=false);
        insert orderRecord;
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new Mock5());
        
        PandaDocDraft.createDocument(orderRecord.Id);
        Test.stopTest();
    }
    @isTest
    public static void testCase16(){
        Account firmRecord = new Account(Name = 'Test Firm');
        insert firmRecord;
        Order orderRecord = new Order(EffectiveDate=date.today(), AccountId=firmRecord.Id, Status='Pending', Second_Invoice_Date__c = date.today(), 
        Contract_Type__c='Partial Payment', Description='aasdsad adssad', Promoter__c=false);
        insert orderRecord;
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new Mock6());
        
        PandaDocDraft.createDocument(orderRecord.Id);
        Test.stopTest();
    }


}