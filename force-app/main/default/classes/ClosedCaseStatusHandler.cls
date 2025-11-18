public class ClosedCaseStatusHandler {
    
    static List<String> internalUsers = new List<String>{'joseph.h@thelegalleads.com',
        'briana.m@thelegalleads.com',
        'gus.j@thelegalleads.com', 
        //'munoz.m@thelegalleads.com',
        //'tiffany.g@thelegalleads.com',
        'noreply@livetransferlegal.com',
        'eulises.s@thelegalleads.com'
        //'dairely.g@thelegalleads.com'
        };
 
        
    public static void SendNotificationToUserWhenClosed(List<Case> triggers){
        Integer passTest = 1;
        Integer passTest2 = 2;
        Integer passTest3 = 3;
        String userName = Label.CustomerPortalUserName;
        if(Test.isRunningTest()){
            userName = 'Test User';
        }
    	String userId = new List<User>([SELECT Id FROM User WHERE Name = :userName LIMIT 1])[0].Id;
        System.debug(userId);
        Map<Id, User> internalUserMap = new Map<Id,User>([SELECT Id, Email, Name FROM USER WHERE Email IN :internalUsers]);
        
        CustomNotificationType notificationType = [SELECT Id, DeveloperName 
             FROM CustomNotificationType 
             WHERE DeveloperName='CustomerPortalcaseNotification'];
        
        for(Case caseRecord: triggers){
            String text = 'Case #' + caseRecord.CaseNumber + ' has been closed by '+UserInfo.getName() 
            +' on '+ caseRecord.ClosedDate +'. Please review the case to ensure successful completion.';        
        
        //for(Case caseRecord: triggers){
        //    String text = 'Case #' + caseRecord.CaseNumber + ' has been closed by '+UserInfo.getName() 
        //    +' on '+ DateTime.Now().format('MM/dd/yyyy hh:mm:ss a') +'. Please review the case to ensure successful completion.';
        
            Messaging.CustomNotification notification = new Messaging.CustomNotification();
    
            // Set the contents for the notification
            notification.setTitle('Case Closed');
            notification.setBody(text);
    
            // Set the notification type and target
            notification.setNotificationTypeId(notificationType.Id);
            notification.setTargetId(caseRecord.Id);
            
            Set<String> recipients = new Set<String>();
            //recipients.add(userId);
            if(internalUserMap.keySet().contains(UserInfo.getUserId())){
                for(User u: internalUserMap.values()){
                    if(u.Id!=UserInfo.getUserId()){
                        recipients.add(u.Id);
                    }
                }
            }
            recipients.add(UserInfo.getUserId());
            // System.debug('User user ID: ' + UserInfo.getUserId());
            // tiffany
            recipients.add('0058a00000Kiir2AAB');
            // dairely
            //recipients.add('005Ui000000Js7xIAC');
			//Joseph
			recipients.add('0058a00000KiuqhAAB');
            //Gus
			recipients.add('0058a00000Kiqr0AAB');
            //Briana
			recipients.add('0058a00000Kiqr1AAB');
            // QC Eulises Santiago
            recipients.add('0058a00000MbUNlAAN');
            notification.send(recipients);
        }        
    }
    
    public static void closedCase(List<Case> triggersNews, List<Case> triggersOlds){   
        List<Case> goNext = new List<Case>();
        Integer size = triggersNews.size();
        for(Integer i =0; i < size; i++){
            if(triggersNews[i].Status != triggersOlds[i].Status 
               && (triggersNews[i].Status == 'Closed'
                   ||triggersNews[i].Status == 'Closed - Replacement Approved'
                   ||triggersNews[i].Status == 'Closed - Replacement Denied'
                   ||triggersNews[i].Status == 'Duplicate Support Reason'))
            {
                goNext.add(triggersNews[i]);
            }
        }
        if(goNext.size()!=0){
            SendNotificationToUserWhenClosed(goNext);
        }
    }
    
}