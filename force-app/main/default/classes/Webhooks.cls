public class Webhooks
{
    @invocableMethod(label='Webhooks')
    public static void pushClientCreated(List<Id> clientId)
    {
        if(System.IsBatch() == false && System.isFuture() == false)
        { 
           // Update the CPA_Tracker__c field when the client is created
            updateCPATrackerField(clientId);
            // Make your future call here 
            pushClientCreatedFuture(clientId);
        }
        
    }
    
    @Future(callout=true)
    public static void pushClientCreatedFuture(List<Id> clientId)
    {
        try
        {
            list<Api_Log__c> apiLogs=new List<Api_Log__c>();
            Id currentId;
            if(clientId.size()>0)
            {
                currentId=clientId[0];
                System.debug(currentId);
            }
            
            Client__c currentClient = [Select List_ID__c, id from Client__c where id=:currentId];
            String campaignId = currentClient.List_ID__c;
            string leadId = currentClient.id;
            String apiKey = Label.Lead_Prosper_Api_Key;
            
            String docBody = '------WebKitFormBoundary7MA4YWxkTrZu0gW\r\nContent-Disposition: form-data; name=\"campaign_id\"\r\n\r\n' +campaignId+ '\r\n------WebKitFormBoundary7MA4YWxkTrZu0gW\r\nContent-Disposition: form-data; name=\"lead_id\"\r\n\r\n'+leadId+'\r\n------WebKitFormBoundary7MA4YWxkTrZu0gW\r\nContent-Disposition: form-data; name=\"api_key\"\r\n\r\n'+apiKey+'\r\n------WebKitFormBoundary7MA4YWxkTrZu0gW--';
            
            String apiURL = 'https://thelegalleads.leadprosper.tech/track/conversion';
            
            Map<String,String> pHeader = new Map<String,String>();
            pHeader.put('Content-Type','multipart/form-data; boundary=----WebKitFormBoundary7MA4YWxkTrZu0gW');
            
            ApiCaller.ApiResponse getApiCall=ApiCaller.apiCall(apiURL,'POST',docBody,pHeader);
            System.debug(getApiCall.statusCode);
            System.debug(getApiCall.responseBody);
            apiLogs.add(getApiCall.apiLog);
            
            if(apiLogs.size()>0)
            {
                insert apiLogs;
            }
                // After the callout, update the CPA_Tracker__c field
            updateCPATrackerField(clientId);
        }
        catch(Exception e)
        {
            List<String> errorEmails=new List<String>();
            //errorEmails.add('hussien.a@thelegalleads.com');
            errorEmails.add('shrey.p@thelegalleads.com');
            errorEmails.add('michael.b@thelegalleads.com');
              errorEmails.add('tao.y@thelegalleads.com');
            Email_Logger.LogError('Error in Webhooks - pushClientCreatedFuture','Message: '+e.getMessage()+'<br/>StackTrace: '+e.getStackTraceString(),errorEmails);
        }
    }
    private static void updateCPATrackerField(List<Id> clientId) {
        try {
            if (clientId != null && clientId.size() > 0) {
                Client__c currentClient = [SELECT Id FROM Client__c WHERE Id = :clientId[0]];
                currentClient.CPA_Tracker__c = true;
                update currentClient;
            }
        } catch (Exception e) {
            // Handle the exception as needed
            System.debug('Error updating CPA_Tracker__c field: ' + e.getMessage());
        }
    }
}