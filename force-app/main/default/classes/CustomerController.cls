/**
 * CustomerController
 * @AuraEnabled methods consumed by the customerList and migrationDashboard
 * Lightning Web Components.
 *
 * Architecture:
 * LWC (View) -> Apex (Controller) -> Custom Objects (Model)
 */
public with sharing class CustomerController {

    /**
     * Returns customers matching the supplied name/email search term.
     */
    @AuraEnabled(cacheable=true)
    public static List<Customer__c> getCustomers(String searchTerm) {

        String term = '%' + String.escapeSingleQuotes(
            String.isBlank(searchTerm) ? '' : searchTerm
        ) + '%';

        return [
            SELECT
                Id,
                Name,
                Email__c,
                Phone__c,
                Migration_Status__c,
                Migration_Date__c
            FROM Customer__c
            WHERE Name LIKE :term
               OR Email__c LIKE :term
            ORDER BY CreatedDate DESC
            LIMIT 100
        ];
    }


    /**
     * Returns migration logs.
     *
     * If no Batch ID is supplied, return all recent logs.
     * This also allows records whose Batch_Id__c is null
     * to appear in the dashboard.
     */
    @AuraEnabled(cacheable=true)
    public static List<Migration_Log__c> getMigrationLogs(String batchId) {

        // No filter entered -> return all migration logs
        if (String.isBlank(batchId)) {

            return [
                SELECT
                    Id,
                    Customer__r.Name,
                    Status__c,
                    Error_Message__c,
                    Batch_Id__c,
                    Timestamp__c
                FROM Migration_Log__c
                ORDER BY Timestamp__c DESC
                LIMIT 200
            ];
        }

        // User entered a Batch ID -> perform partial match
        String filterBatch =
            '%' + String.escapeSingleQuotes(batchId.trim()) + '%';

        return [
            SELECT
                Id,
                Customer__r.Name,
                Status__c,
                Error_Message__c,
                Batch_Id__c,
                Timestamp__c
            FROM Migration_Log__c
            WHERE Batch_Id__c LIKE :filterBatch
            ORDER BY Timestamp__c DESC
            LIMIT 200
        ];
    }


    /**
     * Returns counts used by the Migration Dashboard.
     */
    @AuraEnabled(cacheable=true)
    public static Map<String, Integer> getMigrationSummary() {

        Map<String, Integer> summary = new Map<String, Integer>{
            'Success' => 0,
            'Error'   => 0
        };

        for (AggregateResult ar : [
            SELECT Status__c status, COUNT(Id) total
            FROM Migration_Log__c
            GROUP BY Status__c
        ]) {

            String status = (String) ar.get('status');

            if (status != null) {
                summary.put(
                    status,
                    (Integer) ar.get('total')
                );
            }
        }

        return summary;
    }
}