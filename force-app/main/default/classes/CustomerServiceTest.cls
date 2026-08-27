@isTest
private class CustomerServiceTest {

    @isTest
    static void testUpsertCustomer_success() {
        Map<String, Object> data = new Map<String, Object>{
            'oldCrmId' => 'C001',
            'name'     => 'Ravi Kumar',
            'email'    => 'ravi.kumar@example.com',
            'phone'    => '9876543210',
            'source'   => 'LegacyCRM'
        };

        Test.startTest();
        Customer__c cust = CustomerService.upsertCustomer(data);
        Test.stopTest();

        System.assertNotEquals(null, cust.Id, 'Customer should be inserted');

        Customer__c inserted = [SELECT Email__c, Migration_Status__c FROM Customer__c WHERE Id = :cust.Id];
        System.assertEquals('ravi.kumar@example.com', inserted.Email__c);
        System.assertEquals('Pending', inserted.Migration_Status__c);
    }

    @isTest
    static void testUpsertCustomer_missingEmail_throws() {
        Map<String, Object> data = new Map<String, Object>{
            'oldCrmId' => 'C002',
            'name'     => 'Anita Rao'
        };

        Boolean threw = false;
        try {
            CustomerService.upsertCustomer(data);
        } catch (CustomerService.MigrationException e) {
            threw = true;
            System.assert(e.getMessage().contains('email'));
        }
        System.assert(threw, 'Expected MigrationException for missing email');
    }

    @isTest
    static void testMarkStatus() {
        Customer__c cust = new Customer__c(Name = 'Test Cust', Email__c = 'test@example.com', Old_CRM_ID__c = 'C999');
        insert cust;

        Test.startTest();
        CustomerService.markStatus(cust.Id, 'Success');
        Test.stopTest();

        Customer__c updated = [SELECT Migration_Status__c, Migration_Date__c FROM Customer__c WHERE Id = :cust.Id];
        System.assertEquals('Success', updated.Migration_Status__c);
        System.assertNotEquals(null, updated.Migration_Date__c);
    }

    @isTest
    static void testLogMigration() {
        Customer__c cust = new Customer__c(Name = 'Test Cust 2', Email__c = 'test2@example.com', Old_CRM_ID__c = 'C998');
        insert cust;

        Test.startTest();
        CustomerService.logMigration(cust.Id, 'Success', null, 'batch-123');
        Test.stopTest();

        List<Migration_Log__c> logs = [SELECT Status__c, Batch_Id__c FROM Migration_Log__c WHERE Customer__c = :cust.Id];
        System.assertEquals(1, logs.size());
        System.assertEquals('batch-123', logs[0].Batch_Id__c);
    }
}
