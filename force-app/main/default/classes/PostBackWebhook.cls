global class PostBackWebhook implements Schedulable {
    private String Id;
    private Integer caseId;
    private String listId;
    private String endPoinURL;
    private Map<String,Object> postbackMap;
    private Integer count;

    global PostBackWebhook(String Id, Integer caseId){
        this.Id = Id;
        this.caseId = caseId;
    }

    global PostBackWebhook(Integer caseId, Integer count){
        this.count = count;
        this.caseId = caseId;
    }
    
    global PostBackWebhook(String Id, Integer caseId, String listId){
        this.Id = Id;
        this.caseId = caseId;
        this.listId = listId;
    }

    global PostBackWebhook(Integer caseId, String endPoinURL, String listId, String Id){
        this.Id = Id;
        this.caseId = caseId;
        this.listId = listId;
        this.endPoinURL = endPoinURL;
    }

    global PostBackWebhook(Map<String,Object> postbackMap, Integer caseId){
        this.caseId = caseId;
        this.postbackMap = postbackMap;
    }

    global void execute(SchedulableContext ctx) {

        switch on (Integer)caseId {
            when 0 {
                System.debug('click Id for Client Postback: '+this.Id);
                PostbackWebHookFlowAction.post(this.Id);
                try{
                    Id jobId = ctx.getTriggerId();
                    System.abortJob(jobId);
                }
                catch(Exception e){
                }   
            }
            when 1 {
                System.debug('Client Id for Recording Notification: '+this.Id);
                ClientTriggerUtility.sendNotification(this.Id);
            }
            when 2{
                Add_Remove_in_Five9List.updateField(this.Id, this.listId);
                try{
                Id jobId = ctx.getTriggerId();
                System.abortJob(jobId);
                }
                catch(Exception e){
                }
            }
            when 3{
                Add_Remove_in_Five9List.removeField(this.Id, this.listId);
                try{
                    Id jobId = ctx.getTriggerId();
                    System.abortJob(jobId);
                }
                catch(Exception e){
                }
            }
            when 4{
                System.debug('Five9 Cleanup: '+this.Id);
                Add_Remove_in_Five9List.cleanJobs();
                try{
                    Id jobId = ctx.getTriggerId();
                    System.abortJob(jobId);
                }
                catch(Exception e){
                }
            }
            when 5{
                Add_Remove_in_Five9List.updateLeads(this.endPoinURL, this.listId, this.Id);
                try{
                    Id jobId = ctx.getTriggerId();
                    System.abortJob(jobId);
                }
                catch(Exception e){
                }
            }
            when 6{
                Add_Remove_in_Five9List.removeFive9Leads(this.Id);
                try{
                    Id jobId = ctx.getTriggerId();
                    System.abortJob(jobId);
                }
                catch(Exception e){
                }
            }
            when 7{
                String clientId = (String) postbackMap.get('clientId');
                String phone = (String) postbackMap.get('phone');
                Integer callIdStr = (Integer) postbackMap.get('callId');
                String startDate = (String) postbackMap.get('startDate');
                Balto2Sf.getTranscript(clientId, phone, callIdStr, startDate);
                try{
                    Id jobId = ctx.getTriggerId();
                    System.abortJob(jobId);
                }
                catch(Exception e){
                }
            }
            when 8{
                String clientId = (String) postbackMap.get('clientId');
                Integer callIdStr = (Integer) postbackMap.get('callId');
                Balto2Sf.downloadAudioCall(callIdStr, clientId);
                try{
                    Id jobId = ctx.getTriggerId();
                    System.abortJob(jobId);
                }
                catch(Exception e){
                }
            }
            when 9{
                String clientId = (String) postbackMap.get('leadId');
                String phone = (String) postbackMap.get('phone');
                String startDate = (String) postbackMap.get('startDate');
                Balto2Sf.getCallIds(startDate, phone, clientId);
                try{
                    Id jobId = ctx.getTriggerId();
                    System.abortJob(jobId);
                }
                catch(Exception e){
                }
            }
            when 10{
                Balto2Sf.getBaltoTranscriptAndAudio();
            }
            when 11{
                Balto2Sf.count = this.count;
                Balto2Sf.getBaltoTranscriptAndAudio();
                try {
                    Id jobId = ctx.getTriggerId();
                    System.abortJob(jobId);
                } catch (Exception e) {
                }
            }
            when else {
                System.debug('Invalid caseId');
                try{
                    Id jobId = ctx.getTriggerId();
                    System.abortJob(jobId);
                }
                catch(Exception e){
                }
            }
        }
    }
}