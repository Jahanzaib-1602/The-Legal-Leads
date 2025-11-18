public class QBInvoice
{
    public class InvoiceResult
    {
        @AuraEnabled
        public boolean queryFailure{get;set;}
        @AuraEnabled
        public String errorMessage{get;set;}
    }
    
    @AuraEnabled
    public static InvoiceResult QBIntegration(Id leadOrderIds)
    {
        try
        {
            Id currentleadOrder=leadOrderIds;
            System.debug(currentleadOrder);
            String result = createQBInvoice(currentleadOrder);
            
            List<String> email = new List<String>{Label.QB_Failure_Email};
                
                InvoiceResult invoiceRes = new InvoiceResult();
            invoiceRes.queryFailure = true;
            String queryFailureReason = '';
            
            if(result==null)
            {
                System.debug('error bad response');
                invoiceRes.queryFailure = true;
                queryFailureReason = 'Error: Bad Response.';
            }
            else if(result!='success')
            {
                System.debug('did not get success from Salesforce');
                invoiceRes.queryFailure = true;
                queryFailureReason = 'Error: Missing Success Code.';
            }
            else if(!result.contains('success'))
            {
                System.debug('some error from our function: getIPAddress');
                invoiceRes.queryFailure = true;
                queryFailureReason = 'Error: Call to Custom Function not sucess.';
            }
            else if(result=='success')
            {
                System.debug('successful function call');
                invoiceRes.queryFailure = false;
                invoiceRes.errorMessage = 'Invoice Created on QuickBooks.';
                queryFailureReason = 'success';
            }
            else
            {
                System.debug('unknown failure');
                invoiceRes.queryFailure = true;
                queryFailureReason = 'Unknown Error.';
            }
            
            if(invoiceRes.queryFailure)
            {
                string emailBody = 'QBIntegration ' + '<br>Contact Record ID:' + currentleadOrder + '<br>' + queryFailureReason;
                string subject = 'QBInvoice ' + ' Failure - ' + currentleadOrder;
                Email_Logger.LogError(subject,emailBody,email);
                system.debug('sending failure email');
                invoiceRes.errorMessage = result;
                
            }
            return invoiceRes;
            
        }
        catch(Exception e){
            List<String> errorEmails=new List<String>();
            errorEmails.add('exception@logicmount.com');
            errorEmails.add('hasan.ahmed@logicmount.com');
            system.debug('Message: '+e.getMessage()+'<br/>StackTrace: '+e.getStackTraceString());
            Email_Logger.LogError('Error in QBInvoice - InvoiceResult','Message: '+e.getMessage()+'<br/>StackTrace: '+e.getStackTraceString(),errorEmails);
            InvoiceResult invoiceRes = new InvoiceResult();
            invoiceRes.queryFailure=True;
            invoiceRes.errorMessage='Something went wrong. Please try again.';
            return invoiceRes;
        }
    }
    
    public static String createQBInvoice(Id currentleadOrderId)
    {
        list<Api_Log__c> apiLogs=new List<Api_Log__c>();
        Order leadOrderRecord = [Select Id,Account.Name,Account.Id,Account_Name__c,Price_Per_Lead__c,
                                 TotalAmount,Invoice_Amount__c from Order where Order.Id = :currentleadOrderId];
        
        String firmName = leadOrderRecord.Account.Name;
        String firmId = leadOrderRecord.Account.Id;
        String accountName = leadOrderRecord.Account_Name__c==Null?'':leadOrderRecord.Account_Name__c;
        String pricePerHead = leadOrderRecord.Price_Per_Lead__c;
        Decimal orderAmount = leadOrderRecord.TotalAmount;
        String orderTotal = leadOrderRecord.Invoice_Amount__c;
        
        
        Account firmRecord = [Select Email__c,Billing_Address__c,Billing_City__c,Billing_Zip__c,
                              Billing_State__c,POC_First_Name__c,POC_Last_Name__c from Account where Account.Id = :firmId];
        
        String billingEmail = firmRecord.Email__c==Null?'':firmRecord.Email__c;
        String billingAddress = firmRecord.Billing_Address__c;
        String billingCity = firmRecord.Billing_City__c;
        String billingZip = firmRecord.Billing_Zip__c;
        String billingState = firmRecord.Billing_State__c;
        String pocFirstName = firmRecord.POC_First_Name__c;
        String pocLastName = firmRecord.POC_Last_Name__c;
        
        
        String nameCombined = firmName + ' - ' + accountName;
        
        String selectStatement = 'Select * from Customer where DisplayName = \'' + firmName + '\'';
        String query = EncodingUtil.urlEncode(selectStatement, 'UTF-8');
        
        QBCallout QbCall = new QBCallout();
        apiLogs.add(QbCall.apiLog);
        Boolean updateRefreshToken=QbCall.updateRefreshToken;
        String refreshToken=QbCall.refreshToken;
        String token = QbCall.accessToken;
        //     System.debug('access Token : ' + token);
        
        Map<String,String> pHeader1 = new Map<String,String>();
        
        pHeader1.put('Authorization','Bearer ' + token);
        pHeader1.put('Accept','application/json');
        
        //Initialze url endpoint
        QBO_Metadata__mdt QBData = [SELECT ID,
                                    base_url__c,
                                    Company_Id__c,
                                    minorversion__c
                                    FROM QBO_Metadata__mdt];
        
        String url = QBData.base_url__c + '/v3/company/' + QBData.Company_Id__c + '/query?query=' + query + '&minorversion=' + QBData.minorversion__c;
        
        //  This Callout will check if there is any customer already present in the Quickbook with the samne Firm name.
        //  then it will get the ID of that customer from the Response.
        
        ApiCaller.ApiResponse getApiCall1=ApiCaller.apiCall(url,'GET',null,pHeader1);
        //        System.debug(getApiCall1);
        
        Integer resultApi1 = getApiCall1.statuscode;
        String resultResponseApi1 = getApiCall1.responseBody;
        apiLogs.add(getApiCall1.apiLog);
        System.debug('This is Api Response 1: ' + resultResponseApi1);
        
        if(resultResponseApi1 == null || resultResponseApi1=='null')
        {
            if(updateRefreshToken){
                updateRefreshToken(refreshToken);
            }
            if(apiLogs.size()>0){
                insert apiLogs;
            }
            return 'Error: Customer Check - null response from Intuit/Quickbooks: ' + currentleadOrderId;
        }
        
        String body1 = '';
        String customerId;
        
        
        QBCustomerParse responseParse = QBCustomerParse.parse(resultResponseApi1);
        //     system.debug('Parser Body : '+responseParse);
        system.debug(responseParse);
        if(responseParse.QueryResponse.Customer==null)
        {
            body1 = '{"DisplayName":"' + firmName + '","GivenName":"' + pocFirstName + '","FamilyName":"' + pocLastName + '","CompanyName":"' + accountName + 
                '","PrimaryEmailAddr":{"Address":"' + billingEmail + '"},"BillAddr":{"CountrySubDivisionCode":"' + billingState + '","City":"' + billingCity + 
                '","PostalCode":"' + billingZip + '","Line1":"' + billingAddress + '","Country":"USA"}}';	
            
            //        System.debug(body1);
            
            
            String url2 = QBData.base_url__c + '/v3/company/' + QBData.Company_Id__c + '/customer?minorversion=63';
            
            Map<String,String> pHeader2 = new Map<String,String>();
            
            pHeader2.put('Authorization','Bearer ' + token);
            pHeader2.put('Accept','application/json');
            pHeader2.put('content-type','application/json');
            
            //  If there is no customer present with the same Firm Name then It will create a new customer in Quickbook
            //  in this callout with the given parameters.
            
            ApiCaller.ApiResponse getApiCall2=ApiCaller.apiCall(url2,'POST',body1,pHeader2);
            System.debug(getApiCall2);
            
            Integer resultApi2 = getApiCall2.statuscode;
            String resultResponseApi2 = getApiCall2.responseBody;
            apiLogs.add(getApiCall2.apiLog);
            
            //      System.debug('This is Api Response 2: ' + resultResponseApi2);
            
            if(resultResponseApi2 == null || resultResponseApi2=='null')
            {
                if(updateRefreshToken){
                    updateRefreshToken(refreshToken);
                }
                return 'Error: Customer Add - null response from Intuit/Quickbooks: ' + currentleadOrderId;
            }
            
            QBNewCustomerParse responseParse1 = QBNewCustomerParse.parse(resultResponseApi2);
            //      system.debug('Parser Body 2 : '+responseParse1);
            customerId = responseParse1.Customer.Id;
            //       System.debug('Customer ID for API 2 : '+customerId);
        }
        else
        {
            customerId = responseParse.QueryResponse.Customer[0].Id;
            System.debug('Customer ID for API 1 : '+customerId);
        }
        
        if(customerId==null  || customerId=='null')
        {
            if(updateRefreshToken){
                updateRefreshToken(refreshToken);
            }
            if(apiLogs.size()>0){
                insert apiLogs;
            }
            return 'Error: Customer - Error acquiring customer: ' + currentleadOrderId;
        }
        
        String body2 = '{"CustomerRef":{"value":"' + customerId + '"},"Line":[{"LineNum":1,"Amount":"' + orderTotal + '","Description":"Lead Order: ' + accountName
            + '","DetailType":"SalesItemLineDetail","SalesItemLineDetail":{"ItemRef":{"name":"Leads"},"UnitPrice":"' + orderAmount + '","Qty":"' + pricePerHead
            + '"}}],"BillEmail":{"Address":"' + billingEmail + '"},"SalesTermRef":{"value":1}}' ;
        
        //    System.debug('This is the body : ' + body2);
        
        
        String url3 = QBData.base_url__c + '/v3/company/' + QBData.Company_Id__c + '/invoice?minorversion=63';
        
        Map<String,String> pHeader3 = new Map<String,String>();
        
        pHeader3.put('Authorization','Bearer ' + token);
        pHeader3.put('Accept','application/json');
        pHeader3.put('content-type','application/json');
        
        //  In both of the above cases if there is any Order Product associated with Lead Order in Salesforce
        //  then this callout will create a invoice on that customer according to the Order product on Lead Order.
        
        ApiCaller.ApiResponse getApiCall3=ApiCaller.apiCall(url3,'POST',body2,pHeader3);
        System.debug(getApiCall3);
        
        Integer resultApi3 = getApiCall3.statuscode;
        String resultResponseApi3 = getApiCall3.responseBody;
        apiLogs.add(getApiCall3.apiLog);
        //     System.debug('This is Api Response 3: ' + resultResponseApi3);
        
        if(resultResponseApi3 == null || resultResponseApi3=='null')
        {
            if(updateRefreshToken){
                updateRefreshToken(refreshToken);
            }
            if(apiLogs.size()>0){
                insert apiLogs;
            }
            return 'Error: Create Invoice - null response from Intuit/Quickbooks: ' + currentleadOrderId;
        }
        
        QBInvoiceParse invoiceParse = QBInvoiceParse.parse(resultResponseApi3);
        //     system.debug('Parser Body 3 : '+invoiceParse);
        
        if(resultResponseApi3.contains('Fault'))
        {
            if(updateRefreshToken){
                updateRefreshToken(refreshToken);
            }
            if(apiLogs.size()>0){
                insert apiLogs;
            }
            return 'Error: Create Invoice - fault response from Intuit/Quickbooks: ' + currentleadOrderId;
        }
        
        String qbInvoiceId = invoiceParse.Invoice.Id;
        Order leadOrder = [Select Id, QuickBooks_Invoice_ID__c from Order where Id = :currentleadOrderId];
        leadOrder.QuickBooks_Invoice_ID__c = qbInvoiceId;
        update leadOrder;
        if(updateRefreshToken){
            updateRefreshToken(refreshToken);
        }
        if(apiLogs.size()>0){
            insert apiLogs;
        }
        system.debug('Update Refresh Token: '+QbCall.updateRefreshToken);
        return 'success';
        
    }
    @Future
    public static void updateRefreshToken(String newRefreshToken){
        QBData__c QBData = [SELECT ID,Refresh_token__c,Last_Updated__c FROM QBData__c];
        QBData.Refresh_Token__c=newRefreshToken;
        QBData.Last_Updated__c=Datetime.now();
        update QBData;
    } 
}