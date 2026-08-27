@isTest
private class CustomerControllerTest {

    @testSetup
    static void setup() {
        Customer__c cust = new Customer__c(
            Name = 'Ravi Kumar',
            Email__c = 'ravi.kumar@example.com',
            Old_CRM_ID__c = 'C001',
            Migration_Status__c = 'Success'
        );
        insert cust;

        insert new Migration_Log__c(
            Customer__c = cust.Id,
            Status__c = 'Success',
            Batch_Id__c = 'batch-1',
            Timestamp__c = System.now()
        );

        insert new Migration_Log__c(
            Status__c = 'Error',
            Error_Message__c = 'Missing required field: email',
            Batch_Id__c = 'batch-1',
            Timestamp__c = System.now()
        );
    }

    @isTest
    static void testGetCustomers() {
        Test.startTest();
        List<Customer__c> results = CustomerController.getCustomers('Ravi');
        Test.stopTest();

        System.assertEquals(1, results.size());
        System.assertEquals('Ravi Kumar', results[0].Name);
    }

    @isTest
    static void testGetCustomers_blankTerm() {
        Test.startTest();
        List<Customer__c> results = CustomerController.getCustomers('');
        Test.stopTest();

        System.assertEquals(1, results.size());
    }

    @isTest
    static void testGetMigrationLogs() {
        Test.startTest();
        List<Migration_Log__c> logs = CustomerController.getMigrationLogs('batch-1');
        Test.stopTest();

        System.assertEquals(2, logs.size());
    }

    @isTest
    static void testGetMigrationSummary() {
        Test.startTest();
        Map<String, Integer> summary = CustomerController.getMigrationSummary();
        Test.stopTest();

        System.assertEquals(1, summary.get('Success'));
        System.assertEquals(1, summary.get('Error'));
    }
}
