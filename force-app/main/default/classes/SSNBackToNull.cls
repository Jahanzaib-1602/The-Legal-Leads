public class SSNBackToNull {
	@invocableMethod(label='SSN_Back_Zero')
    public static void backToZero(List<Id> clientId)
    {
        if(System.IsBatch() == false && System.isFuture() == false)
        { 
            backToZeroFuture(clientId);
        }
    }
    @future(callout = true)
    public static void backToZeroFuture(List<Id> clientId) {
        Lead currentLead = [Select Social_Security__c from Lead where id=:clientId]; 
        if (currentLead.Social_Security__c == '0') {
            currentLead.Social_Security__c = '';
            System.debug('SSN changed back to null');
            update currentLead;
        } else {
            System.debug('Failed to roll back SSN');
        }
    }
}