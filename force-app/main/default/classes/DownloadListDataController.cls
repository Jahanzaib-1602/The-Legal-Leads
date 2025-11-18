public with sharing class DownloadListDataController {
    @RemoteAction
     @AuraEnabled(cacheable=true)
    public static List<ListViewInfo> getListViews() {
        List<ListViewInfo> listViewInfos = new List<ListViewInfo>();
        List<ListView> listViews = [SELECT Id, Name, SObjectType FROM ListView WHERE SObjectType = 'Lead' or SObjectType = 'Client__c' or SObjectType = 'Account' or 
                                 SObjectType = 'Order' or SObjectType = 'Case' or SObjectType = 'Contact'];

        for (ListView lv : listViews) {
            listViewInfos.add(new ListViewInfo(lv.Id, lv.Name, lv.SObjectType));
        }

        return listViewInfos;
    }
    @AuraEnabled(cacheable=true)
    public static String getSessionId() {
        return UserInfo.getSessionId();
    }
	/*
    @AuraEnabled
    public static List<SObject> getRecords(String objectName, String listViewId, Integer limitSize, Integer offset) {
        // String query = 'SELECT ' + getListViewFields(objectName, listViewId) + ' FROM ' + objectName + ' LIMIT :limitSize OFFSET :offset';
        //String query = 'SELECT ' + getListViewFields(objectName, listViewId) + ' FROM ' + objectName + ' LIMIT 50';
        //String query = getListViewFields(objectName, listViewId);
        String baseUrl = URL.getOrgDomainUrl().toExternalForm();
        String endPoinURL = baseUrl+'/services/data/v59.0/sobjects/'+ objectName +'/listviews/'+ '00BVD000001CvwP2AS' +'/describe';
        HttpRequest req = new HttpRequest();
            req.setEndpoint(endPoinURL);
            req.setMethod('GET');
            req.setHeader('Authorization', 'Bearer ' + UserInfo.getSessionId());
        Http http = new Http();
            HttpResponse response = http.send(req);
        if( response.getStatusCode() == 200 ) {
            Map<String, Object> tokenResponse = (Map<String, Object>) JSON.deserializeUntyped(response.getBody());
                String query = (String) tokenResponse.get('query');
            return Database.query(query);
        }
        return Database.query('');
    }
    */
/*
    @RemoteAction
    @AuraEnabled(cacheable=true)
    public static String getListViewFields(String objectName, String id) {
        String baseUrl = URL.getOrgDomainUrl().toExternalForm();
        String endPoinURL = baseUrl+'/services/data/v50.0/sobjects/'+ objectName +'/listviews/'+ id +'/describe';
    HttpRequest req = new HttpRequest();
            req.setEndpoint(endPoinURL);
            req.setMethod('GET');
            req.setHeader('Authorization', 'Bearer ' + UserInfo.getSessionId());
     Http http = new Http();
            HttpResponse response = http.send(req);
        
            if( response.getStatusCode() == 200 ) {
                Map<String, Object> tokenResponse = (Map<String, Object>) JSON.deserializeUntyped(response.getBody());
                String query = (String) tokenResponse.get('query');
                System.debug(query);
                 
            }
        return '';
        // Implement logic to retrieve fields based on list view Id
        //return 'Id, Name'; // Example fields
    }
    */

@AuraEnabled(cacheable=false)
public static String getListViewFields(String objectName, String id) {
    String baseUrl = URL.getOrgDomainUrl().toExternalForm();
    String endPoinURL = baseUrl + '/services/data/v50.0/sobjects/' + objectName + '/listviews/' + id + '/describe';
    
    
    // Call the helper method to make the HTTP request
    // full sandbox: a0EVD000000otu92AA
    // prod: a0EUi000000keSHMAY
    makeHttpRequest(endPoinURL, 'a0EUi000000keSHMAY');

    return 'a0EUi000000keSHMAY';
}

// Helper method to make the HTTP request
@future(callout=true)
public static void makeHttpRequest(String endPoinURL, String apiId) {
    HttpRequest req = new HttpRequest();
    req.setEndpoint(endPoinURL);
    req.setMethod('GET');
    req.setHeader('Authorization', 'Bearer ' + UserInfo.getSessionId());

    Http http = new Http();
    HttpResponse response = http.send(req);

    if (response.getStatusCode() == 200) {
        Map<String, Object> tokenResponse = (Map<String, Object>) JSON.deserializeUntyped(response.getBody());
        String q = (String) tokenResponse.get('query');
        System.debug('q: '+ q);
        Api_Log__c apilog = [Select Id, Body__c from Api_Log__c where Id =: apiId];
        apilog.Body__c = q;
        update apilog;
    } else {
        System.debug('HTTP request failed with status: ' + response.getStatusCode());
        
    }
}

    @RemoteAction
    @AuraEnabled
    public static List<SObject> getRecords(String id) {
        Api_Log__c apilog = [select id, Body__c from Api_Log__c where id =: id];
        String query = apilog.Body__c;
        return Database.query(query);
    }

    public class ListViewInfo {
        @AuraEnabled public String id;
        @AuraEnabled public String name;
        @AuraEnabled public String sObjectType;

        public ListViewInfo(String id, String name, String sObjectType) {
            this.id = id;
            this.name = name;
            this.sObjectType = sObjectType;
        }
    }
}