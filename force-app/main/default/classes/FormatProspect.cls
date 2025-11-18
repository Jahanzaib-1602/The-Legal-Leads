public class FormatProspect {
    @invocableMethod(label='Format_Prospect')
    public static void formatProspect(List<Id> prospectId)
    {
        if(System.IsBatch() == false && System.isFuture() == false)
        { 
            // make your future call here 
            formatProspectFuture(prospectId[0]);
        }
    }
    
    
    @Future(callout=true)
    public static void formatProspectFuture(Id prospectId)
    {
        try {
            Lead currentProspect = [Select When_1st_exposed_used__c,When_last_exposed_used__c, Birth_Date__c, Date_Deceased__c, Date_Diagnosed_Injury_Date__c from Lead where id=:prospectId];
            String firstExposed = formatting(currentProspect.When_1st_exposed_used__c);
            String lastExposed = formatting(currentProspect.When_last_exposed_used__c);
            String birthDate = formatting(currentProspect.Birth_Date__c); // wrong output
            String dateDeceased = formatting(currentProspect.Date_Deceased__c); // wrong output
            String dateDiagnosed = formatting(currentProspect.Date_Diagnosed_Injury_Date__c); // wrong output
            
            
            currentProspect.When_1st_exposed_used__c = firstExposed;
            currentProspect.When_last_exposed_used__c = lastExposed;
            currentProspect.Birth_Date__c = birthDate;
            currentProspect.Date_Deceased__c = dateDeceased;
            currentProspect.Date_Diagnosed_Injury_Date__c = dateDiagnosed;
            
            update currentProspect;
        }
        catch(exception e)
        {
            System.debug(e.getMessage());
        }
    	
    }
    
    public static String formatting(String input) {
        // wrong program
        if (input == null || input.length() == 0) {
            return '';
        }
        if (Pattern.compile('\\d{2}/\\d{2}/\\d{4}').matcher(input).matches()) {
            return input;
        }
        
        // if (input.length() != 8) {
        //     return 'Invalid input' + input; // return an error message for invalid input
        // }
        /*
        Pattern here: 20240202
        // Extract year, month, and day substrings from the input string
        String year = input.substring(0, 4);
        String month = input.substring(4, 6);
        String day = input.substring(6);

        // Concatenate the substrings in the desired format
        String formattedDate = month + '/' + day + '/' + year;

        return formattedDate;
        */
        // update the new one here
        // patterns here: 01/01/2020 or 01012020 or 20200101 or 2020/01/01
        // Pattern datePattern1 = Pattern.compile('^\\d{1,2}/\\d{1,2}/\\d{4}$'); // Define the pattern for the date format
        // Matcher matcher = datePattern1.matcher(input);
        if (Pattern.compile('^\\d{1,2}/\\d{1,2}/\\d{4}$').matcher(input).matches()){
            String[] dateParts = input.split('/');
            String day = (dateParts[0].length()<2) ? (Integer.valueOf(dateParts[0]) < 10) ? '0' + dateParts[0] : dateParts[0] : dateParts[0];
            String month = (dateParts[1].length()<2) ? (Integer.valueOf(dateParts[1]) < 10) ? '0' + dateParts[1] : dateParts[1] : dateParts[1];
            String year = dateParts[2];
    
            // Reconstruct the formatted date string
            String formattedDate = day + '/' + month + '/' + year;
    
            System.debug('Formatted Date: ' + formattedDate);
            return formattedDate;   
        }
        //Pattern datePattern2 = Pattern.compile('^\\d{4}-\\d{2}-\\d{2}$'); // Define the pattern for the date format
        else if(Pattern.compile('^\\d{4}-\\d{2}-\\d{2}$').matcher(input).matches()){
            String[] dateParts = input.split('-');
            String year = dateParts[0];
            String month = dateParts[1];
            String day = dateParts[2];
            // Reconstruct the formatted date string
            String formattedDate = month + '/' + day + '/' + year;
            System.debug('Formatted Date: ' + formattedDate);
            return formattedDate;
        }
        else if (Pattern.compile('^\\d{8}$').matcher(input).matches()){
            String year = input.substring(0, 4);
            String month = input.substring(4, 6);
            String day = input.substring(6);
            // Reconstruct the formatted date string
            String formattedDate = month + '/' + day + '/' + year;
            System.debug('Formatted Date: ' + formattedDate);
            return formattedDate;
        }
        else if (Pattern.compile('^\\d{4}$').matcher(input).matches()) {
            return input;
        }
        return 'Invalid input'; // return an error message for invalid input
    }
}