public class ChatterUpdateNotifier {
    // Method to send email notification
    public static void sendEmailNotification(Case caseObject, string caseLink) {
        try {
            List<String> recipientEmails = new List<String>{'munoz.m@thelegalleads.com','tiffany.g@thelegalleads.com', 'dairely.g@thelegalleads.com'};
            Case newCaseObject = [SELECT Id, CaseNumber, OwnerId, Subject, Status, Priority FROM Case WHERE Id = :caseObject.Id];
            String updateSubject = 'Case ' + newCaseObject.CaseNumber + ' has been updated';
            String updateMessage = 'Case ' + newCaseObject.CaseNumber + ' has been updated. Please review the case details. ' + caseLink;
            System.debug('[changeNotChatterUpdateNotifierifier] newCaseObject: ' + newCaseObject);
            System.debug('recipientEmails: ' + recipientEmails);
            System.debug('updateSubject: ' + updateSubject);
            System.debug('updateMessage: ' + updateMessage);
            
            List<string> internalUsers = new List<String>{'munoz.m@thelegalleads.com','tiffany.g@thelegalleads.com', 'dairely.g@thelegalleads.com', 'joshua.r@thelegalleads.com'};
            Map<Id, User> internalUserMap = new Map<Id,User>([SELECT Id, Email, Name FROM USER WHERE Email IN :internalUsers]);
            
            CustomNotificationType notificationType = [SELECT Id, DeveloperName 
                 FROM CustomNotificationType 
                 WHERE DeveloperName='CustomerPortalcaseNotification'];        

            String text = 'Case #' + newCaseObject.CaseNumber + ' has a chatter update by '+UserInfo.getName();
            Messaging.CustomNotification notification = new Messaging.CustomNotification();
            notification.setTitle('Chatter Update');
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
            recipients.add('005Ui000000Js7xIAC');
            // ES
            recipients.add('0058a00000MbUNlAAN');
            // josh
            recipients.add('0058a00000M1lGWAAZ');
            notification.send(recipients);
            System.debug('[ChatterUpdateNotifier] Notifications sent successfully.');
        } catch(Exception e) {
            System.debug('[ChatterUpdateNotifier] Error occurred: ' + e.getMessage());
        }
    }
}