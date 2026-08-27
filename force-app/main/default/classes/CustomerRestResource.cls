/**
 * CustomerRestResource
 * Exposes POST /services/apexrest/customerMigration/
 * Called by the Node.js integration microservice for each validated
 * customer record coming out of the Java ETL utility.
 */
@RestResource(urlMapping='/customerMigration/*')
global with sharing class CustomerRestResource {

    @HttpPost
    global static void createCustomer() {
        RestRequest req = RestContext.request;
        RestResponse res = RestContext.response;
        res.addHeader('Content-Type', 'application/json');

        String batchId;
        try {
            String body = req.requestBody.toString();
            Map<String, Object> data = (Map<String, Object>) JSON.deserializeUntyped(body);
            batchId = (String) data.get('batchId');

            Customer__c cust = CustomerService.upsertCustomer(data);
            CustomerService.markStatus(cust.Id, 'Success');
            CustomerService.logMigration(cust.Id, 'Success', null, batchId);

            res.statusCode = 200;
            res.responseBody = Blob.valueOf(JSON.serialize(new Map<String, Object>{
                'status' => 'ok',
                'id'     => cust.Id
            }));
        } catch (Exception e) {
            CustomerService.logMigration(null, 'Error', e.getMessage(), batchId);
            res.statusCode = 400;
            res.responseBody = Blob.valueOf(JSON.serialize(new Map<String, Object>{
                'status'  => 'error',
                'message' => e.getMessage()
            }));
        }
    }
}
