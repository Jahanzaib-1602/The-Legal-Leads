/**
* @File Name : BrazeTrackingClient.cls
* @Description : For Client deal tracking for Braze event "SF Deal Closed".
* @Author : Shrey Patel
* @Last Modified By : Shrey Patel
* @Last Modified On : September 9, 2024
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | September 9, 2024 |   | Initial Version
**/

public with sharing class BrazeTrackingClient {
	@InvocableMethod(label='Braze_Tracking_Client' description='This method is used to track the client deal for Braze event "SF Deal Closed"')
	public static void BrazeTrackingClient(List<Id> recordIds) {
		if(System.isBatch() == false && System.isFuture() == false) {
			BrazeTrackingClient.trackClientDeal(recordIds[0]);
		}
	}

	@future(callout=true)
	@AuraEnabled
	public static void trackClientDeal(Id recordId) {
		Client__c client = [SELECT Id, Email__c, Deal_Closed_Time__c, List_Name__c FROM Client__c WHERE Id =: recordId LIMIT 1];

		if(client == null){
			return;
		}

		if(client.Email__c == null || client.Deal_Closed_Time__c == null){
			return;
		}

		// if list name does not contain '%OCA%' then return 
		if(client.List_Name__c == null || !client.List_Name__c.contains('OCA')){
			return;
		}

		List<Api_Log__c> apilogs = new List<Api_Log__c>();

		String endpoint = Label.Braze_Tracking_Client_Url;
		String token = Label.Braze_Tracking_Client_Token;

		Map<String, Object> payload = new Map<String, Object>();
		
		// Braze Merge Attributes array
		// List<Map<String, Object>> merge_updates = new List<Map<String, Object>>();
		// Map<String, Object> merge_update = new Map<String, Object>();
		// Map<String, Object> identifier_to_merge = new Map<String, Object>();
		// identifier_to_merge.put('email', client.Email__c);
		// Map<String, Object> identifier_to_keep = new Map<String, Object>();
		// identifier_to_keep.put('external_id', client.Email__c);

		// merge_update.put('identifier_to_merge', identifier_to_merge);
		// merge_update.put('identifier_to_keep', identifier_to_keep);

		// merge_updates.add(merge_update);
		
		// payload.put('merge_updates', merge_updates);


		// Braze Events array
		List<Map<String, Object>> events = new List<Map<String, Object>>();
		Map<String, Object> event = new Map<String, Object>();
		event.put('external_id', client.Email__c);
		event.put('name', 'SF Deal Closed');
		event.put('time', client.Deal_Closed_Time__c);

		events.add(event);

		payload.put('events', events);
		// payload.put('merge_updates', merge_updates);
		


		String jsonPayload = JSON.serialize(payload);

		System.debug('jsonPayload: ' + jsonPayload);
		Map<String, String> pHeader = new Map<String, String>();
		pHeader.put('Authorization', 'Bearer ' + token);
		pHeader.put('Content-Type', 'application/json');

		try{
			ApiCaller.ApiResponse getApiCall=ApiCaller.apiCall(endpoint,'POST', jsonPayload,pHeader);
			apilogs.add(getApiCall.apiLog);

			Map<String, Object> response = (Map<String, Object>) JSON.deserializeUntyped(getApiCall.responseBody);
			System.debug('response: ' + response);

			String message = (String) response.get('message');
			System.debug('result: ' + message);

			if(message != null){
				if(message == 'success'){
					System.debug('Braze event "SF Deal Closed" tracked successfully for client: ' + client.Id);

					List<Map<String, Object>> merge_updates = new List<Map<String, Object>>();
					Map<String, Object> merge_update = new Map<String, Object>();
					Map<String, Object> identifier_to_merge = new Map<String, Object>();
					identifier_to_merge.put('email', client.Email__c);
					// prioritization list
					List<String> prioritization = new List<String>();
					prioritization.add('identified');
					identifier_to_merge.put('prioritization', prioritization);
					Map<String, Object> identifier_to_keep = new Map<String, Object>();
					identifier_to_keep.put('external_id', client.Email__c);

					merge_update.put('identifier_to_merge', identifier_to_merge);
					merge_update.put('identifier_to_keep', identifier_to_keep);

					merge_updates.add(merge_update);

					if(merge_updates != null && merge_updates.size() > 0){
						String mergeEndpoint = 'https://rest.iad-05.braze.com/users/merge';
						Map<String, Object> mergePayload = new Map<String, Object>();
						mergePayload.put('merge_updates', merge_updates);

						String mergeJsonPayload = JSON.serialize(mergePayload);

						System.debug('mergeJsonPayload: '+ mergeJsonPayload);

						ApiCaller.ApiResponse mergeApiCall=ApiCaller.apiCall(mergeEndpoint,'POST', mergeJsonPayload,pHeader);
						apilogs.add(mergeApiCall.apiLog);

						Map<String, Object> mergeResponse = (Map<String, Object>) JSON.deserializeUntyped(mergeApiCall.responseBody);
						System.debug('mergeResponse: ' + mergeResponse);
						String mergeStatus = (String) mergeResponse.get('message');
						System.debug('mergeStatus: ' + mergeStatus);

						if(mergeStatus != null && mergeStatus == 'success'){
							System.debug('Braze user merged successfully for client: ' + client.Id);
						}
					}
				}
			}

			insert apilogs;

		}
		catch(Exception e){
			System.debug('Error: ' + e.getMessage());
		}
	}
}