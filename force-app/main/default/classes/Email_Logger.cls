public class Email_Logger {
    public static void LogError(String subject, String message, List<String> to) {
        // Avoid sending email if the 'to' list is null or empty
        if (to == null || to.isEmpty()) {
            System.debug('Email_Logger: No recipient addresses provided. Skipping email.');
            return;
        }

        try {
            Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
            mail.setSubject(subject);
            mail.setHtmlBody(message);
            mail.setToAddresses(to);
            
            Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });

        } catch (Exception ex) {
            System.debug('Email_Logger failed to send email: ' + ex.getMessage());
        }
    }
}