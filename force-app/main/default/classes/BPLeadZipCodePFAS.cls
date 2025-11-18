public class BPLeadZipCodePFAS {
    @invocableMethod(label='BPLeadZipCodePFAS')
    public static void leadZipCodePFAS(List<Id> clientId)
    {
        if(System.IsBatch() == false && System.isFuture() == false)
        { 
            // make your future call here 
            leadZipCodePFASFuture(clientId[0]);
        }
        
    }
    @Future(callout=true)
    public static void leadZipCodePFASFuture(Id prospectId) {
        List<Api_Log__c> apiLogs=new List<Api_Log__c>();
        Id currentId=prospectId;
        System.debug(currentId);
        Lead currentClient = [Select Id, Zip_Code__c, Status, Disqualified_Status__c, Where_was_the_injured_party_exposed__c, PFAS_Zip_Code_Check__c from Lead where id=:currentId LIMIT 1];
        String pingUrl = 'https://balto2sf.expressmarketinginc.com/bp/pfas_zipcode';
        Map<String,String> pingHeaders = new Map<String,String>();
        pingHeaders.put('Authorization', 'Bearer NkZLZmpla1FjTEJUVkpyYWozMDY6Y1lXdFlCbWk2b251ekNyb00wUnRNZTFTeE04Z0xS');
        pingHeaders.put('Content-Type', 'application/json');
        Map<String, Object> pingBody = new Map<String, Object>();
        pingBody.put('zipcode', currentClient.Where_was_the_injured_party_exposed__c);
        String pingBodyString = JSON.serialize(pingBody);
        try{
            ApiCaller.ApiResponse pingApiCall=ApiCaller.apiCall(pingUrl,'POST', pingBodyString, pingHeaders);
            apiLogs.add(pingApiCall.apiLog);
            System.debug('Response body: ' + pingApiCall.responseBody);
            Map<String, Object> resultMap = (Map<String, Object>)JSON.deserializeUntyped(pingApiCall.responseBody);
            // Success:
            if (pingApiCall.statusCode == 200) {
                if (resultMap.get('is_pfas_zipcode') == false) {
                    currentClient.PFAS_Zip_Code_Check__c = 'Not Qualified';
                    System.debug('Disqualified');
                }
                else{
                    currentClient.PFAS_Zip_Code_Check__c = 'Qualified';
                    System.debug('Qualified');
                }
                update currentClient;
            }
        }
        catch(exception e) {
        }
        insert apiLogs;
    }
}