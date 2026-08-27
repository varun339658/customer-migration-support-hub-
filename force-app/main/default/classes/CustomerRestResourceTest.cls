@isTest
private class CustomerRestResourceTest {

    @isTest
    static void testCreateCustomer_success() {
        RestRequest req = new RestRequest();
        req.requestURI = '/services/apexrest/customerMigration/';
        req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf(
            '{"oldCrmId":"C010","name":"Suresh Reddy","email":"suresh.reddy@example.com","phone":"9876511111","source":"LegacyCRM","batchId":"batch-abc"}'
        );
        RestContext.request = req;
        RestContext.response = new RestResponse();

        Test.startTest();
        CustomerRestResource.createCustomer();
        Test.stopTest();

        System.assertEquals(200, RestContext.response.statusCode);

        List<Customer__c> customers = [SELECT Id, Migration_Status__c FROM Customer__c WHERE Old_CRM_ID__c = 'C010'];
        System.assertEquals(1, customers.size());
        System.assertEquals('Success', customers[0].Migration_Status__c);
    }

    @isTest
    static void testCreateCustomer_invalidPayload_logsError() {
        RestRequest req = new RestRequest();
        req.requestURI = '/services/apexrest/customerMigration/';
        req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf('{"oldCrmId":"C011","name":"Missing Email","batchId":"batch-err"}');
        RestContext.request = req;
        RestContext.response = new RestResponse();

        Test.startTest();
        CustomerRestResource.createCustomer();
        Test.stopTest();

        System.assertEquals(400, RestContext.response.statusCode);

        List<Migration_Log__c> logs = [SELECT Status__c, Batch_Id__c FROM Migration_Log__c WHERE Batch_Id__c = 'batch-err'];
        System.assertEquals(1, logs.size());
        System.assertEquals('Error', logs[0].Status__c);
    }
}
