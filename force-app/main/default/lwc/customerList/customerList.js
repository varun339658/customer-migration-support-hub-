import { LightningElement, wire, track } from 'lwc';
import getCustomers from '@salesforce/apex/CustomerController.getCustomers';

const COLUMNS = [
    { label: 'Name', fieldName: 'Name' },
    { label: 'Email', fieldName: 'Email__c', type: 'email' },
    { label: 'Phone', fieldName: 'Phone__c', type: 'phone' },
    { label: 'Status', fieldName: 'Migration_Status__c' },
    { label: 'Migrated On', fieldName: 'Migration_Date__c', type: 'date' }
];

export default class CustomerList extends LightningElement {
    @track searchTerm = '';
    columns = COLUMNS;
    customers = [];
    isLoading = true;
    errorMessage;

    wiredResult;

    @wire(getCustomers, { searchTerm: '$searchTerm' })
    wiredCustomers(result) {
        this.wiredResult = result;
        this.isLoading = false;
        if (result.data) {
            this.customers = result.data;
            this.errorMessage = undefined;
        } else if (result.error) {
            this.errorMessage = result.error?.body?.message || 'Failed to load customers.';
            this.customers = [];
        }
    }

    handleSearchChange(event) {
        this.isLoading = true;
        this.searchTerm = event.target.value;
    }

    get hasCustomers() {
        return this.customers && this.customers.length > 0;
    }
}
