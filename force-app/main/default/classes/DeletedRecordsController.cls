/**
* @File Name : DeletedRecordsController.cls
* @Description : Views and restores deleted records for lead and client
* @Author : Shrey Patel
* @Last Modified By : Shrey Patel
* @Last Modified On : September 10, 2024
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | September 10, 2024 |   | Initial Version
**/

public with sharing class DeletedRecordsController {
    
    @AuraEnabled(cacheable=true)
    public static List<String> getObjectFields(String objectType) {
        List<String> fieldNames = new List<String>();
        Map<String, Schema.SObjectField> fieldMap = Schema.getGlobalDescribe().get(objectType).getDescribe().fields.getMap();
        
        for (String fieldName : fieldMap.keySet()) {
            Schema.SObjectField field = fieldMap.get(fieldName);
            Schema.DescribeFieldResult fieldDescribe = field.getDescribe();
            
            // Only include fields that are creatable (e.g., no system fields like LastModifiedBy)
            if (fieldDescribe.isAccessible()) {
                fieldNames.add(fieldName);
            }
        }
        return fieldNames;
    }


	@AuraEnabled(cacheable=true)
public static List<Map<String, Object>> getDeletedRecords(String objectType, List<String> selectedFields, String searchTerm) {
    String fields = '';
		for (Integer i = 0; i < selectedFields.size(); i++) {
			if (i > 0) {
				fields += ', ';
			}
			fields += selectedFields[i];
		}

    String query;
    if(searchTerm == '' || searchTerm == null){
        query = 'SELECT ' + fields + ' FROM ' + objectType + ' WHERE IsDeleted = true ALL ROWS';
    }
    else{
        query = 'SELECT ' + fields + ' FROM ' + objectType + ' WHERE IsDeleted = true AND Name LIKE \'%' + searchTerm + '%\' ALL ROWS';
    }

    // Query the records
    List<SObject> records = Database.query(query);
    
    // Initialize the result list
    List<Map<String, Object>> recordList = new List<Map<String, Object>>();
    
    // Convert each SObject into a Map<String, Object>
    for (SObject record : records) {
        Map<String, Object> recordMap = new Map<String, Object>();
        
        // Iterate through selected fields and populate the map
        for (String field : selectedFields) {
            recordMap.put(field, record.get(field));
        }
        
        // Ensure the record has the 'Id' field with correct casing
        //recordMap.put('Id', record.get('Id'));
        
        recordList.add(recordMap);
    }

    System.debug('recordList: ' + recordList);
    
    return recordList;
}

	@AuraEnabled
    public static void restoreRecord(String recordId, String objectType) {
		System.debug('recordId: '+ recordId);
        // Use the undelete DML operation to restore the record from the Recycle Bin
        try {
            // List<Lead> sObj = [SELECT Id FROM Lead WHERE Id = :recordId ALL ROWS];
            // System.debug('sObj: '+ sObj);
            // // Undelete the record
			// if(sObj.size()>0){
			// 	Database.undelete(sObj[0], false);
			// }
			// else{
			// 	throw new AuraHandledException('No Record exists to restore');
			// }
			SObject obj;
			// Create an instance of the sObject based on the object type
			if (objectType == 'Lead') {
				obj = new Lead(Id = recordId);
			} else if (objectType == 'Client__c') {
				obj = new Client__c(Id = recordId);
			}
			else if (objectType == 'Case') {
				obj = new Case(Id = recordId);
			}
			else {
				throw new AuraHandledException('Unsupported object type');
			}
			
			// Restore the record
			// Database.undelete(obj);
            undelete obj;
        } catch (Exception e) {
            throw new AuraHandledException('Error restoring record: ' + e.getMessage());
        }
    }


}