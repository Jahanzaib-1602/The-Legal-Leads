public class PandaDocDraft
{
    public class ApiResponse{
        @AuraEnabled
        public Integer statusCode{get;set;}
        @AuraEnabled
        public String responseBody{get;set;}
    }
    
    @AuraEnabled
    public static ApiResponse createDocument(String orderId){
        
        try
        {
            List<Api_Log__c> allLogs=new List<Api_Log__c>();
            PandaDoc_Draft_ApiKey_and_TempId__mdt authKey=[Select Id,Api_Key__c,Template_Id__c,Promoter_Template_Id__c from PandaDoc_Draft_ApiKey_and_TempId__mdt limit 1];
            System.debug(authKey.Api_Key__c);
            // System.debug('Template ID ' + authKey.Template_Id__c);
            // System.debug('Tag : ' + authKey.Tag__c);
            Map<String,String> apiHeaders=new Map<String,String>();
            apiHeaders.put('Authorization',authKey.Api_Key__c);
            apiHeaders.put('Content-Type','application/json');
            
            Order leadOrder = [Select Id, Account.Id, Account.Name,Billing_Code__c, Account.Email__c, Second_Invoice_Date__c,
                               Account.POC_First_Name__c, Account.POC_Last_Name__c,Price_Per_Lead__c,Promoter__c, Contract_Type__c,
                               Invoice_Amount__c,Account.Billing_Address__c,Account.Billing_State__c,Account.Billing_City__c,Description,
                               Billing_Email__c,Account.Phone,Invoice_Date__c,Account_Name__c, Order_Amount_Text__c, Account.Billing_Zip__c,
                               Campaign_Type__c,Qualifiers__c,PandaDoc_Document_ID__c from Order where id=:orderId];
             

            if(leadOrder.PandaDoc_Document_ID__c!=null && leadOrder.PandaDoc_Document_ID__c!='')
            {
                ApiResponse existingDocument=new ApiResponse();
                existingDocument.statusCode=200;
                existingDocument.responseBody=leadOrder.PandaDoc_Document_ID__c;
                return existingDocument;
            }

            // billings
            String email = leadOrder.Account.Email__c;
            String fName = leadOrder.Account.POC_First_Name__c;
            String lName = leadOrder.Account.POC_Last_Name__c;
            String phone = leadOrder.Account.Phone;
			String billingCity = leadOrder.Account.Billing_City__c;
            String billingCode = leadOrder.Account.Billing_Zip__c;
			String billingState = leadOrder.Account.Billing_State__c;
            String billingStreet = leadOrder.Account.Billing_Address__c;
			String billingEmail = leadOrder.Account.Email__c;
            

            String orderAmount = leadOrder.Order_Amount_Text__c;
            String accountName = leadOrder.Account_Name__c;
            String campaignType = leadOrder.Campaign_Type__c;
            String invoiceAmount = leadOrder.Invoice_Amount__c;
            String invoiceDate = '';
            String pricePerLead = leadOrder.Price_Per_Lead__c;
            String qualifier = leadOrder.Description.escapeJava();
           	String fixedDate = '';
            if (leadOrder.Contract_Type__c == 'Partial Payment') {
                if (leadOrder.Second_Invoice_Date__c == null) {
                    system.debug('Second Invoice Date is Null for Partial Payment');
                    invoiceDate += String.valueOf(leadOrder.Invoice_Date__c);
                    fixedDate +=  leadOrder.Invoice_Date__c.month() + '/' + leadOrder.Invoice_Date__c.day() + '/' + leadOrder.Invoice_Date__c.year();
                } else {
                    fixedDate += leadOrder.Second_Invoice_Date__c.month() + '/' + leadOrder.Second_Invoice_Date__c.day() + '/' + leadOrder.Second_Invoice_Date__c.year();
                    invoiceDate += String.valueOf(leadOrder.Second_Invoice_Date__c);
                }
            } else {
                fixedDate +=  leadOrder.Invoice_Date__c.month() + '/' + leadOrder.Invoice_Date__c.day() + '/' + leadOrder.Invoice_Date__c.year();
            	invoiceDate += String.valueOf(leadOrder.Invoice_Date__c);
            }
            // String fixedDate = leadOrder.Invoice_Date__c.month() + '/' + leadOrder.Invoice_Date__c.day() + '/' + leadOrder.Invoice_Date__c.year();
            String pandaDocName = leadOrder.Account_Name__c + ' - ' + leadOrder.Order_Amount_Text__c + ' - ' + leadOrder.Campaign_Type__c + ' - ' + fixedDate;
            
            String accountId = leadOrder.Account.Id;
            
            Account accountrec = [Select Id, Name from Account where Id=:accountId];
            
            String tempName = leadOrder.Contract_Type__c.replace(' ', '+');
            // String tempName = 'Partial+Payment';
            // tempName=EncodingUtil.urlEncode(tempName,'UTF-8');
            
            // tempName=EncodingUtil.urlEncode(tempName,'UTF-8');
            // String pandaDocTemplateID;
            /*
            if(leadOrder.Promoter__c==true)
            {
                pandaDocTemplateID = authKey.Promoter_Template_Id__c;
            }
            else
            {
                pandaDocTemplateID = authKey.Template_Id__c;
            }
            */
            
            //ApiCaller.ApiResponse getTemplateApiCall=ApiCaller.apiCall('https://api.pandadoc.com/public/v1/templates/'+pandaDocTemplateID+'/details','GET',null,apiHeaders);
			ApiCaller.ApiResponse getTemplateApiCall=ApiCaller.apiCall('https://api.pandadoc.com/public/v1/templates?tag='+tempName,'GET',null,apiHeaders); //response body returns 'id', document created from api call
            allLogs.add(getTemplateApiCall.apiLog);
            System.debug(getTemplateApiCall);
            if (getTemplateApiCall.responseBody==null || getTemplateApiCall.statusCode!=200) 
            {
                ApiResponse errorRes=new ApiResponse();
                errorRes.statusCode=400;
                errorRes.responseBody = 'Error: PandaDoc API Error. Template Details: Empty Response. Lead Order Record ID: ' + orderId;
                if(allLogs.size()>0)
                {
                    insert allLogs;
                }
                System.debug('Return 1');
                return errorRes;
            }
            PandaDocDraftParser getRoles = PandaDocDraftParser.parse(getTemplateApiCall.responseBody);
			/// PandaDocIdParser docId=PandaDocIdParser.parse(getTemplateApiCall.responseBody); 
			//Parse the JSON string
            Map<String, Object> parsedResponse = (Map<String, Object>) JSON.deserializeUntyped(getTemplateApiCall.responseBody);
            
            // Access the 'results' array
            List<Object> results = (List<Object>) parsedResponse.get('results');
            
            // Access the first element of the 'results' array
            Map<String, Object> firstResult = (Map<String, Object>) results[0];
            
            // Get the value of the 'id' key
            String docID = (String) firstResult.get('id');
           
            
            system.debug('Template ID is: ' + docID);
            
            String documentBody='{"name":"'+pandaDocName+'","template_uuid":"'+docID+'","recipients":[{"email":"'+email+'","first_name":"'+fName+'","last_name":"'+lName+'","role":"Client"}';
            
            if (getRoles != null && getRoles.roles != null && !getRoles.roles.isEmpty()) {            
            	for(PandaDocDraftParser.Roles role:getRoles.roles)
                {
                    if(role.preassigned_person!=Null)
                    {
                        documentBody+=',{"email":"'+role.preassigned_person.email+'"}';
                    }
                }
            }
            
            documentBody+='],"tokens":[{"name":"LeadOrder.OrderAmount","value":"'+orderAmount+'"},{"name":"Firms.POCFirstName","value":"'+fName+'"},{"name":"Firms.POCLastName","value":"'+lName+
                '"},{"name":"Firms.Phone","value":"'+phone+'"},{"name":"LeadOrder.AccountName","value":"'+accountName+'"},{"name":"LeadOrder.BillingCity","value":"'+billingCity+
                '"},{"name":"LeadOrder.BillingCode","value":"'+billingCode+'"},{"name":"LeadOrder.BillingEmail","value":"'+billingEmail+'"},{"name":"LeadOrder.BillingState","value":"'+billingState+
                '"},{"name":"LeadOrder.BillingStreet","value":"'+billingStreet+'"},{"name":"LeadOrder.CampaignType","value":"'+campaignType+'"},{"name":"LeadOrder.InvoiceAmount","value":"'+invoiceAmount+
                '"},{"name":"LeadOrder.InvoiceDate","value":"'+invoiceDate+'"},{"name":"LeadOrder.PricePerLead","value":"'+pricePerLead+
                '"},{"name":"LeadOrder.Qualifiers","value":"'+qualifier+'"}]}';
            
            System.debug('Document Body : ' + documentBody);
            
            
            
            ApiCaller.ApiResponse finalResponse=ApiCaller.apiCall('https://api.pandadoc.com/public/v1/documents','POST',documentBody,apiHeaders);
            allLogs.add(finalResponse.apiLog);
            System.debug('finalResponse StatusCode ' + finalResponse.statusCode);
            System.debug('Final Call Response : ' + finalResponse.responseBody);
            if(finalResponse.statusCode == 200 || finalResponse.statusCode == 201)
            {
                PandaDocIdParser docIdRes=PandaDocIdParser.parse(finalResponse.responseBody);
                if(docIdRes.id==null || String.valueOf(docIdRes.id)=='')
                {
                    ApiResponse errorRes=new ApiResponse();
                    errorRes.statusCode=400;
                    errorRes.responseBody = 'Error: PandaDoc API Error. Create Document: Did not get a document ID. Lead Order Record ID: ' + orderId
                        + '    Create PandaDoc Response: ' + finalResponse.responseBody;
                    if(allLogs.size()>0)
                    {
                        insert allLogs;
                    }
                    System.debug('Create Document: Did not get a document ID');
                    return errorRes;
                }
                
                leadOrder.PandaDoc_Document_ID__c = String.valueOf(docIdRes.id);
                update leadOrder;
                ApiResponse errorRes=new ApiResponse();
                errorRes.statusCode=200;
                errorRes.responseBody = String.valueOf(docIdRes.id);
                if(allLogs.size()>0)
                {
                    insert allLogs;
                }
                System.debug('Success');
                return errorRes;
                
            }
            else
            {
                System.debug('Create Document: Empty Response.');
                ApiResponse errorRes=new ApiResponse();
                errorRes.statusCode=400;
                errorRes.responseBody = 'Error: PandaDoc API Error. Create Document: Empty Response. Lead Order Record ID: ' + orderId;
                if(allLogs.size()>0)
                {
                    insert allLogs;
                }
                return errorRes;
            }
            
            /*
            if(getTemplateApiCall.responseBody==null || getTemplateApiCall.statusCode!=200)
            {
                ApiResponse errorRes=new ApiResponse();
                errorRes.statusCode=400;
                errorRes.responseBody = 'Error: PandaDoc API Error. Template Details: Empty Response. Lead Order Record ID: ' + orderId;
                if(allLogs.size()>0)
                {
                    insert allLogs;
                }
                System.debug('Return 1');
                return errorRes;
            }
            PandaDocDraftParser getRoles = PandaDocDraftParser.parse(getTemplateApiCall.responseBody);
			PandaDocIdParser docId=PandaDocIdParser.parse(getTemplateApiCall.responseBody);          
            
            String documentBody='{"name":"'+pandaDocName+'","document_id":"'+docId+'","recipients":[{"email":"'+email+'","first_name":"'+fName+'","last_name":"'+lName+'","role":"Client"}';
            
            // Need to pull id into this document body to pull existing document
            //String documentBody='{"name":"'+pandaDocName+'","document_","recipients":[{"email":"'+email+'","first_name":"'+fName+'","last_name":"'+lName+'","role":"Client"}';
                        
			if (getRoles != null && getRoles.roles != null && !getRoles.roles.isEmpty()) {            
            	for(PandaDocDraftParser.Roles role:getRoles.roles)
                {
                    if(role.preassigned_person!=Null)
                    {
                        documentBody+=',{"email":"'+role.preassigned_person.email+'"}';
                    }
                }
            }
            
            documentBody+='],"tokens":[{"name":"LeadOrder.OrderAmount","value":"'+orderAmount+'"},{"name":"Firms.POCFirstName","value":"'+fName+'"},{"name":"Firms.POCLastName","value":"'+lName+
                '"},{"name":"Firms.Phone","value":"'+phone+'"},{"name":"LeadOrder.AccountName","value":"'+accountName+'"},{"name":"LeadOrder.BillingCity","value":"'+billingCity+
                '"},{"name":"LeadOrder.BillingCode","value":"'+billingCode+'"},{"name":"LeadOrder.BillingEmail","value":"'+billingEmail+'"},{"name":"LeadOrder.BillingState","value":"'+billingState+
                '"},{"name":"LeadOrder.BillingStreet","value":"'+billingStreet+'"},{"name":"LeadOrder.CampaignType","value":"'+campaignType+'"},{"name":"LeadOrder.InvoiceAmount","value":"'+invoiceAmount+
                '"},{"name":"LeadOrder.InvoiceDate","value":"'+invoiceDate+'"},{"name":"LeadOrder.PricePerLead","value":"'+pricePerLead+
                '"},{"name":"LeadOrder.Qualifiers","value":"'+qualifier+'"}]}';
            
            System.debug('Document Body : ' + documentBody);
            
            
            ApiCaller.ApiResponse finalResponse=ApiCaller.apiCall('https://api.pandadoc.com/public/v1/documents','POST',documentBody,apiHeaders);
            allLogs.add(finalResponse.apiLog);
            System.debug('finalResponse StatusCode ' + finalResponse.statusCode);
            System.debug('Final Call Response : ' + finalResponse.responseBody);
            if(finalResponse.statusCode == 200 || finalResponse.statusCode == 201)
            {
                PandaDocIdParser docIdRes=PandaDocIdParser.parse(finalResponse.responseBody);
                if(docIdRes.id==null || String.valueOf(docIdRes.id)=='')
                {
                    ApiResponse errorRes=new ApiResponse();
                    errorRes.statusCode=400;
                    errorRes.responseBody = 'Error: PandaDoc API Error. Create Document: Did not get a document ID. Lead Order Record ID: ' + orderId
                        + '    Create PandaDoc Response: ' + finalResponse.responseBody;
                    if(allLogs.size()>0)
                    {
                        insert allLogs;
                    }
                    System.debug('Create Document: Did not get a document ID');
                    return errorRes;
                }
                
                leadOrder.PandaDoc_Document_ID__c = String.valueOf(docIdRes.id);
                update leadOrder;
                ApiResponse errorRes=new ApiResponse();
                errorRes.statusCode=200;
                errorRes.responseBody = String.valueOf(docIdRes.id);
                if(allLogs.size()>0)
                {
                    insert allLogs;
                }
                System.debug('Success');
                return errorRes;
                
            }
            else
            {
                System.debug('Create Document: Empty Response.');
                ApiResponse errorRes=new ApiResponse();
                errorRes.statusCode=400;
                errorRes.responseBody = 'Error: PandaDoc API Error. Create Document: Empty Response. Lead Order Record ID: ' + orderId;
                if(allLogs.size()>0)
                {
                    insert allLogs;
                }
                return errorRes;
            }
			*/
        }
        catch(Exception e)
        {
            List<String> errorEmails=new List<String>();
            errorEmails.add('michael.b@thelegalleads.com');
            Email_Logger.LogError('Error in PandaDocDraft - createDocument','Message: '+e.getMessage()+'<br/>StackTrace: '+e.getStackTraceString(),errorEmails);
            ApiResponse errorRes=new ApiResponse();
            errorRes.statusCode=400;
            errorRes.responseBody='Error in Apex function trying to create Document in PandaDoc';
            return errorRes;
        }
    }
}