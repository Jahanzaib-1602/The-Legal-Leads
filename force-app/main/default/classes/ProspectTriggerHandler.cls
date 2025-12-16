public class ProspectTriggerHandler
{
    public static void beforeInsertHandler(List<Lead> NewProspects)
    {
        ProspectTriggerUtility.checkDuplicates(NewProspects);
    }

}