import { LightningElement, wire, track } from 'lwc';
import getMigrationLogs from '@salesforce/apex/CustomerController.getMigrationLogs';
import getMigrationSummary from '@salesforce/apex/CustomerController.getMigrationSummary';

const LOG_COLUMNS = [
    { label: 'Customer', fieldName: 'customerName' },
    { label: 'Status', fieldName: 'Status__c' },
    { label: 'Error', fieldName: 'Error_Message__c', wrapText: true },
    { label: 'Batch', fieldName: 'Batch_Id__c' },
    { label: 'Timestamp', fieldName: 'Timestamp__c', type: 'date',
      typeAttributes: { year: 'numeric', month: 'short', day: '2-digit', hour: '2-digit', minute: '2-digit' } }
];

export default class MigrationDashboard extends LightningElement {
    @track batchId = '';
    columns = LOG_COLUMNS;
    logs = [];
    successCount = 0;
    errorCount = 0;
    isLoading = true;

    @wire(getMigrationSummary)
    wiredSummary({ data, error }) {
        if (data) {
            this.successCount = data.Success || 0;
            this.errorCount = data.Error || 0;
        }
        if (error) {
            console.error('Failed to load summary', error);
        }
    }

    @wire(getMigrationLogs, { batchId: '$batchId' })
    wiredLogs({ data, error }) {
        this.isLoading = false;
        if (data) {
            this.logs = data.map((log) => ({
                ...log,
                customerName: log.Customer__r ? log.Customer__r.Name : '(no customer created)'
            }));
        }
        if (error) {
            console.error('Failed to load migration logs', error);
        }
    }

    handleBatchFilterChange(event) {
        this.isLoading = true;
        this.batchId = event.target.value;
    }

    get totalRuns() {
        return this.successCount + this.errorCount;
    }
}
