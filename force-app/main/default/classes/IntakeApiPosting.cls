@RESTResource(urlMapping='/intakes')
global class IntakeApiPosting
{
    @HTTPPOST
    global static void createLeadRecord()
    {
        try
        {
            RestRequest req = RestContext.request;
            String reqBody = req.requestBody.toString();
            system.debug(reqBody);
            
            RestResponse res = RestContext.response;
            
            IntakeApiPostingParser allParse = new IntakeApiPostingParser();
            allParse.bodyParser(reqBody);
            
            String reqToken = allParse.token;
            
            List<Partner_Token__mdt> metadata = [Select Token__c from Partner_Token__mdt];
            
            boolean check=true;
            
            for(Partner_Token__mdt ld:metaData)
            {
                if(reqToken==ld.Token__c)
                {
                    check=false;
                }
            }
            if(check==true)
            {
                res.statusCode=400;
                String st = '{"title":"Invalid Token","detail":"Invalid Token"}';
                res.responseBody=blob.valueOf(st);
                return;
            }
            else
            {
                
                Lead leadRecord = allParse.currentLead;
                
                String phone = leadRecord.Phone;
                System.debug('Phone is : ' + phone);
                List<Lead> leadRecords = [Select Id from Lead where Phone=:phone];
                
                If(leadRecords.size()>0)
                {
                    res.statusCode=400;
                    String st = '{"title":"Duplicate Record","detail":"Match on phone"}';
                    res.responseBody=blob.valueOf(st);
                    return;
                }
                else if((Phone.length()!=11 && Phone.startsWith('1')) || (Phone.length()!=10 && !Phone.startsWith('1')))
                {
                    System.debug((Phone.length()!=11 && Phone.startsWith('1')) || (Phone.length()!=10 && !Phone.startsWith('1')));
                    res.statusCode=400;
                    String st = '{"title":"Improper phone Format","detail":"Format needs to be either 11 digits starting with 1 or 10 digits not starting with 1. Example: 15554447777 or 5554447777"}';
                    res.responseBody=blob.valueOf(st);
                    return;
                }
                else
                {
                    leadRecord.Phone=phone;
                }
                
                
                boolean error=false;
                
                String st = '{"title":"Required parameters are missing","detail":"';
                
                if(leadRecord.lastName.length()==0 && leadRecord.firstName.length()==0)
                {
                    st = st + 'lastName,firstName"}';
                    error=true;
                }
                else if(leadRecord.lastName.length()==0)
                {
                    st = st + 'lastName"}';
                    error=true;
                }
                else if(leadRecord.firstName.length()==0)
                {
                    st = st + 'firstName"}';
                    error=true;
                }
                
                if(error==true)
                {
                    res.statusCode=400;
                    res.responseBody=blob.valueOf(st);
                    return;
                }
                
                
                insert leadRecord;
                
                res.statusCode=200;
                boolean flag = true;
                String str = '{"success":' + flag + ',"intakeId":"'+ leadRecord.Id +'"}';
                res.responseBody=blob.valueOf(str); 
                return; 
            }
        } 
        catch(exception e)
        {
            RestResponse res = RestContext.response;
            res.statusCode=500;
            String st = '{"errorCode":"APEX_ERROR","message":"'+ e.getMessage() +'"}';
            res.responseBody=blob.valueOf(st);
        }
    }
}