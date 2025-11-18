/**
* @File Name : IPProximityChecker.cls
* @Description : checks the ip proximity for the client between the source and plm.
* @Author : Shrey Patel
* @Last Modified By : Shrey Patel
* @Last Modified On : September 5, 2024
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | September 5, 2024 |   | Initial Version
**/

public with sharing class IPProximityChecker {
	@InvocableMethod(label='IP Proximity Checker' description='This method is used to check the proximity of the IP address')
	public static void IPChecker(List<Id> recordIds){
		if(System.isBatch() == false && System.isFuture() == false) {
			IPProximityChecker.checkProximity(recordIds[0]);
		}
	}

	@future(callout=true)
	public static void checkProximity(Id recordId) {
		Client__c client = [SELECT Id, Name, Vendor__c, Remote_IP_Address__c, IP_ADDRESS__c, PLM_IP_Address__c FROM Client__c WHERE Id =: recordId];

		List<Api_Log__c> apilogs = new List<Api_Log__c>();

		String baseUrl = Label.Balto_Ping_Url;
		String endpoint = baseUrl + '/ipchecker';
		String token = Label.Ping_Balto_Token;

		Map<String, Object> payload = new Map<String, Object>();
        // Check if Client is a Vendor lead or not
        // Determines which IP address field to use for Source IP
        if (client.Vendor__c != null && client.Remote_IP_Address__c != null) {
            payload.put('source_ip', client.Remote_IP_Address__c);
        }
        else {
            payload.put('source_ip', client.IP_ADDRESS__c);
        }

		payload.put('plm_ip', client.PLM_IP_Address__c);

		String jsonPayload = JSON.serialize(payload);

		Map<String, String> pHeader = new Map<String, String>();
		pHeader.put('Authorization', 'Bearer ' + token);
        pHeader.put('Content-Type', 'application/json');

		try{
			ApiCaller.ApiResponse getApiCall=ApiCaller.apiCall(endpoint,'POST', jsonPayload,pHeader);
			apilogs.add(getApiCall.apiLog);

			Map<String, Object> ipInfo = (Map<String, Object>) JSON.deserializeUntyped(getApiCall.responseBody);
			System.debug('ipInfo: ' + ipInfo);

			Boolean ipSourceCity = (Boolean) ipInfo.get('proximity');

			if(ipSourceCity == false){
				String notificationSMS = 'Client IP Address is not in proximity with PLM IP Address for: ' + client.Name;
				IPProximityChecker.sendNotification(notificationSMS, client.Id);
			}
		}
		catch(Exception e){
			System.debug('Error: ' + e.getMessage());
			String notificationSMS = 'Client IP Address is not in proximity with PLM IP Address for: ' + client.Name;
			IPProximityChecker.sendNotification(notificationSMS, client.Id);
		}

		insert apilogs;
	}

	public static void sendNotification(String notificationSMS, String clientId){
        List<string> internalUsers = new List<String>{'genadmin@thelegalleads.com'};
        Map<Id, User> internalUserMap = new Map<Id,User>([SELECT Id, Email, Name FROM USER WHERE Email IN :internalUsers]);        
        CustomNotificationType notificationType = [SELECT Id, DeveloperName 
                                                    FROM CustomNotificationType 
                                                    WHERE DeveloperName='CustomerPortalcaseNotification'];        
        
        String text = notificationSMS;
        Messaging.CustomNotification notification = new Messaging.CustomNotification();
        notification.setTitle('Client IP Flagged');
        notification.setBody(text);
        notification.setNotificationTypeId(notificationType.Id);
        notification.setTargetId(clientId);
        Set<String> recipients = new Set<String>();
        if(internalUserMap.keySet().contains(UserInfo.getUserId())){
            for(User u: internalUserMap.values()){
                if(u.Id!=UserInfo.getUserId()){
                    recipients.add(u.Id);
                }
            }
        }
        // recipients.add(UserInfo.getUserId());
        // // tiff
        // recipients.add('0058a00000Kiir2AAB');
        // // dairely
        // recipients.add('005Ui000000Js7xIAC');
        // // QC matt
        // recipients.add('005Ui000000Jt0nIAC');
        // // IT
         recipients.add('0058a00000KivE9AAJ');
        // ES
        recipients.add('0058a00000MbUNlAAN');
        
        notification.send(recipients);
        System.debug('[IP checker Handler]: Notifications sent');
    }
}