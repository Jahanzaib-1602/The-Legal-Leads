public class FetchingCallRecording {    
    public static List<String> fetchmostrecentfile(List<String> files, String dispo){

    		   List<String> file_names = new List<String>();
               
        		for (String file : files){
                    if (file.contains(dispo)){
                        file_names.add(file);
                    }
                }

        System.debug('Sorted File name being returned from the function is' + file_names);
        return file_names;
    }
    
    public static List<String> fetchpublicfilename(List<String> files, String phno){
        
        String url = 'https://voice.expressmarketinginc.com/autopull/move/';
        Map<String, String> headers = new Map<String, String>();
        List<String> public_filename = new List<String>();
        
        String requestBody = JSON.serialize(new Map<String, Object>{
            'ID' => phno,
            'files' => files
        });
        
        headers.put('Authorization','spqRdg598483//sequentialA9RH19024');
        ApiCaller.ApiResponse response = ApiCaller.apiCall(url, 'POST', requestBody, headers);
        
        if (response.statusCode == 200) 
        {
            System.debug('Actual response body is' + response.responseBody);
            JSONParser parser = JSON.createParser(response.responseBody);
            
            while (parser.nextToken() != null) {
                if ((parser.getText() == 'public_filename')) {
					parser.nextToken();
                    public_filename.add(parser.getText());
                    }
                }
            System.debug('public file name is' + public_filename);
        } 
        else 
        {
            System.debug('Error: ' + response.statusCode + ' - ' + response.responseBody);
         }
        return public_filename;
    }

    public static List<String> sorteddate(List<String> file_arr){
        Map<String, String> file_arr_map = new Map<String, String>();
        Map<DateTime, String> file_arr_datetime = new Map<DateTime, String>();
        List<DateTime> dates = new List<DateTime>();
        List<String> file_names = new List<String>();
        
        System.debug('File arr' + file_arr);

        for (String file : file_arr){
                        Pattern pattern = Pattern.compile('@ (\\d+_\\d+_\\d+_\\d+_\\d+_\\d+ [APM]{2})');
            			//Pattern pattern = Pattern.compile('@ (\\d+_\\d+_\\d+\\d+_\\d+_\\d+ [APM]{2})');
                        Matcher matcher = pattern.matcher(file);

                        if (matcher.find()){
                            System.debug('In matcher' + file_arr_map);
                            String dateTimeValue = matcher.group(1);
                            file_arr_map.put(file, dateTimeValue);
                        }
                }

                for (String key : file_arr_map.keySet()) {
                    String dateTimeString = file_arr_map.get(key);

                    String formattedDateTimeString = dateTimeString.replace('_', ' ');
                    List<String> dateTimeParts = formattedDateTimeString.split(' ');
                    String month = dateTimeParts[0];
                    String day= dateTimeParts[1];
                    String year = dateTimeParts[2];
                    String hour = dateTimeParts[3];
                    String minute = dateTimeParts[4];
                    String second = dateTimeParts[5];
                    String zone = dateTimeParts[6];
                    
                    //List<String> dateTimeParts = formattedDateTimeString.split(' ');
                    //String month = dateTimeParts[0];
                    //String day= dateTimeParts[1];
                    //String year = dateTimeParts[2].substring(0,4);
                    //String hour = dateTimeParts[2].substring(4);
                    //String minute = dateTimeParts[3];
                    //String second = dateTimeParts[4];
                    //String zone = dateTimeParts[5];

                    Integer hourInt = Integer.valueOf(hour);
                    if (zone == 'PM' && hourInt < 12) {
    					hourInt += 12; } 
                    else if (zone == 'AM' && hourInt == 12) {
                        hourInt = 0;
						}
					
                    String hour24 = String.valueOf(hourInt).leftPad(2, '0');
                    
                    DateTime myDateTime = DateTime.newInstanceGmt(Integer.valueOf(year), Integer.valueOf(month), Integer.valueOf(day), Integer.valueOf(hour24), Integer.valueOf(minute), Integer.valueOf(second));
                    System.debug(myDateTime);

                    file_arr_datetime.put(myDateTime,key);
                }

            for (DateTime d : file_arr_datetime.keySet()){
                dates.add(d);
            }
        
        	System.debug('dates are' + dates);

            // sort the dates
            dates.sort();

            for (DateTime d: dates){
                file_names.add(file_arr_datetime.get(d));
            }

            return file_names;

    }
    
    @Future(callout=true)
    public static void makeGetRequest(List<Id> clientId) {
        try {
            Id currentId = clientId[0];
            System.debug('current id is' + currentId);
            Client__c currentClient = [Select Phone__c from Client__c where id=:currentId];
			System.debug(currentClient);
            String phno = String.valueOf(currentClient.Phone__c);
            
            System.debug('Phone number is'+phno);
            String url = 'https://voice.expressmarketinginc.com/autopull/query/?ID=' + phno;
            
            Map<String, String> headers = new Map<String, String>();
            List<String> files = new List<String>();
            List<List<String>> files_list = new List<List<String>>();
            List<String> file_arr = new List<String>();
            List<String> dispo = new List<String>();
            List<String> public_files = new List<String>();
            List<String> file_names = new List<String>();
            
            dispo.add('Closed Callback');
            dispo.add('Closed Live Transfer');
            dispo.add('IH Lead Closed');
            dispo.add('Park Call Complete');
            dispo.add('PI Closed');
            dispo.add('Caller Disconnected');
            dispo.add('Full Intake Complete');
            dispo.add('In-House Call Back');
            dispo.add('Call Disconnected');            
            
            headers.put('Authorization','spqRdg598483//sequentialA9RH19024');

            ApiCaller.ApiResponse response = ApiCaller.apiCall(url, 'GET', null, headers);
            if (response.statusCode == 200) {
                System.debug('Actual response body is' + response.responseBody);
                JSONParser parser = JSON.createParser(response.responseBody);
				
                while (parser.nextToken() != null) {
				if ((parser.getText() == 'filename')) {
					parser.nextToken();
                    files.add(parser.getText());
                    }
                }
                
                for (String dispovalue : dispo){
                 files_list.add(fetchmostrecentfile(files,dispovalue));
                }  
                System.debug('final file list is' + files_list);
                
                for (List<String> file: files_list){
                    for (String individual_file : file){
                        file_arr.add(individual_file);
                    }
                }

                file_names = sorteddate(file_arr);
        	    System.debug('Sorted File name being returned from the function is' + file_names);
                
                // calling public file name function
                public_files = fetchpublicfilename(file_names, phno);
                
                // base64 encoding
               	String finalfilename = String.join(public_files,','); 
                System.debug('Final File name is' + finalfilename);
                
                Blob stringBlob = Blob.valueOf(finalfilename);
                String base64Encodedfilename = EncodingUtil.base64Encode(stringBlob);
                System.debug('Encoded File name is' + base64Encodedfilename);
                
                String finalurl = 'https://recordings.livetransferlegal.com/files/ui/?files=' + base64Encodedfilename;
                System.debug('Final URL is' + finalurl);
                
                if (finalurl.length() <= 255){
                    if (String.isNotBlank(base64Encodedfilename)){
                     System.debug('Updating the qualifier');
                     currentClient.Qualifier_Recording__c = finalurl;   
                    }
                    System.debug('Not updating the qualifier');
                }
                
                currentClient.Full_Call_Recording__c = finalurl;
                update currentClient;
            
                } 
            else 
                {
                    System.debug('Error: ' + response.statusCode + ' - ' + response.responseBody);
                }
        } catch (Exception e) {
            System.debug('Exception occurred: ' + e.getMessage());
        }
    }
    
     @invocableMethod(label='Fetch_Call_Recording')
     public static void FetchingCallRecordings(List<Id> clientId)
     {
         if (System.IsBatch() == false && System.isFuture() == false)
        {  
            makeGetRequest(clientId);
         }
     }   
}