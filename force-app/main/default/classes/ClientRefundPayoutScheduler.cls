global class ClientRefundPayoutScheduler {
    @InvocableMethod(label='Run Client Refund Batch')
    public static void run(List<String> dummy) {
        Date today = Date.today();

        // Calculate payout Friday
        DateTime dtToday = DateTime.newInstance(today.year(), today.month(), today.day());
        Integer isoDayOfWeek = Integer.valueOf(dtToday.format('u')); // ISO Monday=1, Sunday=7

        Integer apexDayOfWeekToday;
        if (isoDayOfWeek == 7) { // ISO Sunday maps to Apex Sunday (1)
            apexDayOfWeekToday = 1;
        } else {
            apexDayOfWeekToday = isoDayOfWeek + 1;
        }

        Integer targetDayOfWeek = 6; // Friday (Apex convention)
        Integer daysToAdd = Math.mod((targetDayOfWeek - apexDayOfWeekToday + 7), 7);
        Date currentPayoutFriday = today.addDays(daysToAdd);

        System.debug('DEBUG: ClientRefundBatchInvoker: Calculated current payout Friday: ' + currentPayoutFriday);

        // Launch batch with smaller batch size, in case of Salesforce Governor Limits
        Database.executeBatch(new ClientRefundPayoutBatch(currentPayoutFriday), 25);
    }
}