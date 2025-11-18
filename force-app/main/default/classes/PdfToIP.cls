public class PdfToIP
{
    @invocableMethod(label='PDF_To_IP')
    public static void fetchIPFromFile(List<Id> clientId)
    {
        if(System.IsBatch() == false && System.isFuture() == false)
        { 
            // make your future call here 
            fetchIPFromFileFuture(clientId);
        }
        
    }
    
    @Future(callout=true)
    public static void fetchIPFromFileFuture(List<Id> clientId)
    {
        try
        {
            Id currentId=clientId[0];
            System.debug(currentId);
            String result = getIPAddress(currentId);
            
            List<String> email = new List<String>{Label.Pdp2Ip_Failure_Email};
                
                boolean queryFailure = true;
            String queryFailureReason = '';
            
            if(result==null)
            {
                System.debug('error bad response');
                queryFailure = true;
                queryFailureReason = 'Error: Bad Response.';
            }
            else if(result!='success')
            {
                System.debug('did not get success from Salesforce');
                queryFailure = true;
                queryFailureReason = 'Error: Missing Success Code.';
            }
            else if(!result.contains('success'))
            {
                System.debug('some error from our function: getIPAddress');
                queryFailure = true;
                queryFailureReason = 'Error: Call to Custom Function not sucess.';
            }
            else if(result=='success')
            {
                System.debug('successful function call');
                queryFailure = false;
                queryFailureReason = 'success';
            }
            else
            {
                System.debug('unknown failure');
                queryFailure = true;
                queryFailureReason = 'Unknown Error.';
            }
            
            if(queryFailure)
            {
                string emailBody = 'fetchIPFromFile ' + '<br>Contact Record ID:' + currentId + '<br>' + queryFailureReason;
                string subject = 'fetchIPFromFile ' + ' Failure - ' + currentId;
                Email_Logger.LogError(subject,emailBody,email);
                system.debug('sending failure email');
            }
            else
            {
                system.debug('success - end');
            }
        }
        catch(Exception e){
            List<String> errorEmails=new List<String>();
            errorEmails.add('exception@logicmount.com');
            errorEmails.add('hasan.ahmed@logicmount.com');
            Email_Logger.LogError('Error in PdfToIP - fetchIPFromFile','Message: '+e.getMessage()+'<br/>StackTrace: '+e.getStackTraceString(),errorEmails);
        }
    }
    
    public static String getIPAddress(Id currentClientId)
    {
        list<Api_Log__c> apiLogs=new List<Api_Log__c>();
        List<ContentDocumentLink> contentDocumentList= [SELECT ContentDocumentId,Id,LinkedEntityId FROM ContentDocumentLink WHERE LinkedEntityId = :currentClientId];
        System.debug(contentDocumentList);
        
        List<Id> allIds = new List<Id>();
        
        for(ContentDocumentLink cdl:contentDocumentList)
        {
            Id currentId;
            currentId = cdl.ContentDocumentId;
            allIds.add(currentId);
        }
        
        List<ContentVersion> contentVersionList = [SELECT Id,Title,FileExtension,VersionData,FileType,ContentSize,ContentModifiedDate FROM ContentVersion WHERE ContentDocumentId IN :allIds AND (Title Like '%Retainer%' OR Title Like '%retainer%') ];
        System.debug(contentVersionList);
        
        ContentVersion currentContentVersion = null;
        if(contentVersionList.size()>0){
            currentContentVersion=contentVersionList[0];
        }
        
        if(currentContentVersion!=null)
        {
            Blob retainerFileContent = currentContentVersion.VersionData;
            String retainerFileContent64 = EncodingUtil.base64Encode(retainerFileContent);
            
            Datetime dTime = currentContentVersion.ContentModifiedDate;
            
            Client__c currentClient = [Select Name,IP_ADDRESS__c from Client__c where id=:currentClientId];
            
            String docBody = '------WebKitFormBoundary7MA4YWxkTrZu0gW\r\nContent-Disposition: form-data; name=\"data\"\r\n\r\n'+retainerFileContent64+'\r\n------WebKitFormBoundary7MA4YWxkTrZu0gW\r\n';
            System.debug(docBody);
            String apiURL = 'http://api.expressmarketinginc.com/pdf2ip/';
            
            Map<String,String> pHeader = new Map<String,String>();
            pHeader.put('Authorization','TLL tll%verifier4kext');
            pHeader.put('Content-Type','multipart/form-data; boundary=----WebKitFormBoundary7MA4YWxkTrZu0gW');
            ApiCaller.ApiResponse getApiCall=ApiCaller.apiCall(apiURL,'POST',docBody,pHeader);
            apiLogs.add(getApiCall.apiLog);
            
            System.debug(getApiCall);
            
            Integer result = getApiCall.statuscode;
            String resultResponse = getApiCall.responseBody;
            String ipAddress;
            String error;
            String message;
            String typeof;
            
            JSONParser parser = JSON.createParser(resultResponse);
            while (parser.nextToken() != null)
            {
                if ((parser.getCurrentToken() == JSONToken.FIELD_NAME) && 
                    (parser.getText() == 'error'))
                {
                    parser.nextToken();
                    error = parser.gettext();
                }
                else if((parser.getCurrentToken() == JSONToken.FIELD_NAME) && 
                        (parser.getText() == 'message'))
                {
                    parser.nextToken();
                    message = parser.gettext();
                }
                else if((parser.getCurrentToken() == JSONToken.FIELD_NAME) && 
                        (parser.getText() == 'type'))
                {
                    parser.nextToken();
                    typeof = parser.gettext();
                }
                else if((parser.getCurrentToken() == JSONToken.FIELD_NAME) && 
                        (parser.getText() == 'ip'))
                {
                    parser.nextToken();
                    ipAddress = parser.gettext();
                }
            }
            
            if(getApiCall==null)
            {
                if(apiLogs.size()>0)
                {
                    insert apiLogs;
                }
                return 'Error: EMI API Error. Unknown Error. Contact Record ID: ' + currentClientId;
            }
            else if(error == 'true')
            {
                if(apiLogs.size()>0)
                {
                    insert apiLogs;
                }
                return 'Error: EMIAPI Error. ' + message;
            }
            system.debug('Type of : '+typeof);
            system.debug('IpAddress : '+ipAddress);
            if(error=='false')
            {
                currentClient.IP_ADDRESS__c = typeof + ':' + ipAddress;
                update currentClient;
            }
            if(apiLogs.size()>0)
            {
                insert apiLogs;
            }
            return 'success';
        }
        else
        {
            return 'Error: No retainer found for Contact Record ID: ' + currentClientId; 
        }
    }
}