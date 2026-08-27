/**
 * CustomerService
 * Handles the business logic for creating/updating Customer__c records
 * and writing Migration_Log__c entries. Kept separate from the REST
 * resource and the LWC controller so each class has a single responsibility.
 */
public with sharing class CustomerService {

    public class MigrationException extends Exception {}

    /**
     * Upserts a Customer__c record based on the external Old_CRM_ID__c.
     * Expects a Map deserialized from the incoming JSON payload.
     */
    public static Customer__c upsertCustomer(Map<String, Object> data) {
        if (data == null || !data.containsKey('email') || String.isBlank((String) data.get('email'))) {
            throw new MigrationException('Missing required field: email');
        }

        Customer__c cust = new Customer__c();
        cust.Old_CRM_ID__c        = (String) data.get('oldCrmId');
        cust.Name                 = (String) data.get('name');
        cust.Email__c             = (String) data.get('email');
        cust.Phone__c             = (String) data.get('phone');
        cust.Source_System__c     = (String) data.get('source');
        cust.Migration_Status__c  = 'Pending';

        Database.UpsertResult result = Database.upsert(
            cust, Customer__c.Old_CRM_ID__c, true
        );

        if (!result.isSuccess()) {
            List<String> msgs = new List<String>();
            for (Database.Error e : result.getErrors()) {
                msgs.add(e.getMessage());
            }
            throw new MigrationException(String.join(msgs, '; '));
        }

        cust.Id = result.getId();
        return cust;
    }

    /** Marks a customer's migration status and timestamps it. */
    public static void markStatus(Id customerId, String status) {
        update new Customer__c(
            Id = customerId,
            Migration_Status__c = status,
            Migration_Date__c = System.now()
        );
    }

    /** Writes a Migration_Log__c row so failures/successes are queryable from the UI. */
    public static void logMigration(Id customerId, String status, String errorMsg, String batchId) {
        insert new Migration_Log__c(
            Customer__c        = customerId,
            Status__c           = status,
            Error_Message__c    = errorMsg,
            Batch_Id__c         = batchId,
            Timestamp__c        = System.now()
        );
    }
}
