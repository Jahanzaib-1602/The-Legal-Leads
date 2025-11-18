public class NewCaseHandler {
    public static void HandleNewCase(List<Case> newCases) {
        String userName = Label.CustomerPortalUserName;
        if(Test.isRunningTest()){
            userName = 'Test User';
        }
        List<Case> modifiedCases = new List<Case>();
        Case newCaseObject = [SELECT Id, CaseNumber, OwnerId, Subject, Status, Priority FROM Case order by CreatedDate desc LIMIT 1];
        modifiedCases.add(newCaseObject);
        sendNotification(modifiedCases);
    }
    public static void sendNotification(List<Case> newCases) {
        if(newCases.size() == 0) {
            System.debug('[NewCaseHandler]: No new cases');
            return;
        }
        // updated to michael's email
        for(Case c : newCases) {
            Case newCaseObject = [SELECT Id, CaseNumber, OwnerId, Subject, Status, Priority FROM Case WHERE Id = :c.Id LIMIT 1];
            List<string> internalUsers = new List<String>{
                //'tiffany.g@thelegalleads.com',
                'noreply@livetransferlegal.com',
                'michael.b@thelegalleads.com'
                };
                Map<Id, User> internalUserMap = new Map<Id,User>([SELECT Id, Email, Name FROM USER WHERE Email IN :internalUsers]);        
            CustomNotificationType notificationType = [SELECT Id, DeveloperName 
                                                       FROM CustomNotificationType 
                                                       WHERE DeveloperName='CustomerPortalcaseNotification'];        
            
            String text = 'New Case #' + newCaseObject.CaseNumber + ' has been created by '+UserInfo.getName();
            Messaging.CustomNotification notification = new Messaging.CustomNotification();
            notification.setTitle('New Case Created');
            notification.setBody(text);
            notification.setNotificationTypeId(notificationType.Id);
            notification.setTargetId(newCaseObject.Id);
            Set<String> recipients = new Set<String>();
            if(internalUserMap.keySet().contains(UserInfo.getUserId())){
                for(User u: internalUserMap.values()){
                    if(u.Id!=UserInfo.getUserId()){
                        recipients.add(u.Id);
                    }
                }
            }
            recipients.add(UserInfo.getUserId());
            // tiff
            recipients.add('0058a00000Kiir2AAB');
            // dairely
            //recipients.add('005Ui000000Js7xIAC');
            // Josh
            //recipients.add('0058a00000M1lGWAAZ');
            // Eulises
            // recipients.add('0058a00000MbUNlAAN');
            // Michael
            recipients.add('0058a00000KivE9AAJ');
            notification.send(recipients);
            System.debug('[NewCaseHandler]: Notifications sent');
        }
    }
}