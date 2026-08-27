# Customer Migration & Support Hub

An end-to-end Salesforce project that simulates migrating customer data from a legacy CRM into Salesforce. It demonstrates Apex, Lightning Web Components, Java, Node.js, REST APIs, ETL processing, validation, error tracking, automated testing, and version control in one working system.

## Problem It Solves

Organizations replacing a legacy CRM need to migrate customer information into Salesforce without losing data quality or visibility into failed records.

This project provides:

* CSV-based legacy customer-data ingestion
* Java-based validation and transformation
* REST communication through a Node.js integration service
* Salesforce record creation through an Apex REST endpoint
* Migration audit logging and failed-record tracking
* Lightning Web Components for customer search and migration monitoring
* Apex unit tests covering successful and failed operations

## Project Screenshots

### 1. Migration Dashboard

The Lightning dashboard displays successful migrations, failed migrations, total log entries, batch filtering, timestamps, and validation errors.

![Migration Dashboard](01-migration-dashboard.png)

### 2. Migrated Customer List

The customer list component allows support users to view and search successfully migrated customer records inside Salesforce.

![Migrated Customer List](02-customer-list.png)

### 3. Java ETL Execution

The Java migration utility reads legacy CRM data from CSV, validates each customer record, sends valid records to the integration API, and reports rejected rows.

![Java ETL Execution](03-java-etl-execution.png)

### 4. Apex Test Results

Apex unit tests validate the service, REST resource, controller, customer creation, and migration error-logging behavior.

![Apex Test Results](04-apex-test-results.png)

## Architecture

```text
customers.csv (Legacy CRM export)
        │
        ▼
Java ETL Utility ── validates and transforms ──▶ Node.js Integration Service
(migration-utility/)                            (integration-service/)
        │                                                  │
        │                                          Salesforce REST call
        │                                          using bearer token
        │                                                  │
        ▼                                                  ▼
errors.log                                     Salesforce Apex REST Endpoint
(invalid local rows)                           (CustomerRestResource.cls)
                                                           │
                                                           ▼
                                                CustomerService.cls
                                                           │
                                      ┌────────────────────┴──────────────────┐
                                      ▼                                       ▼
                              Customer__c records                    Migration_Log__c records
                                      │                                       │
                                      └────────────────────┬──────────────────┘
                                                           ▼
                                             Lightning Web Components
                                      (customerList and migrationDashboard)
                                                           │
                                                           ▼
                                             CustomerController.cls
```

## MVC Architecture

* **Model:** `Customer__c` and `Migration_Log__c` Salesforce custom objects
* **Controller:** `CustomerController.cls` for LWC requests and `CustomerRestResource.cls` for external REST requests
* **View:** `customerList` and `migrationDashboard` Lightning Web Components
* **Service layer:** `CustomerService.cls` contains customer creation and migration-logging logic

## Technology Stack

| Layer             | Technologies                               |
| ----------------- | ------------------------------------------ |
| CRM platform      | Salesforce Developer Edition               |
| Backend           | Apex, Node.js, Express.js                  |
| Frontend          | Lightning Web Components, JavaScript, HTML |
| ETL utility       | Java 17                                    |
| Integration       | REST APIs, JSON, HTTP/HTTPS                |
| Data source       | CSV legacy CRM export                      |
| Data storage      | Salesforce custom objects                  |
| Authentication    | Salesforce bearer access token             |
| Testing           | Apex unit tests and Salesforce CLI         |
| Development tools | VS Code, Git and GitHub                    |

## Repository Structure

```text
CustomerMigrationHub/
├── force-app/
│   └── main/default/
│       ├── classes/
│       │   ├── CustomerController.cls
│       │   ├── CustomerControllerTest.cls
│       │   ├── CustomerRestResource.cls
│       │   ├── CustomerRestResourceTest.cls
│       │   ├── CustomerService.cls
│       │   └── CustomerServiceTest.cls
│       ├── lwc/
│       │   ├── customerList/
│       │   └── migrationDashboard/
│       └── objects/
│           ├── Customer__c/
│           └── Migration_Log__c/
├── integration-service/
│   ├── server.js
│   ├── package.json
│   └── .env.example
├── migration-utility/
│   ├── Customer.java
│   ├── CustomerValidator.java
│   └── MigrationRunner.java
├── sample-data/
│   └── customers.csv
├── 01-migration-dashboard.png
├── 02-customer-list.png
├── 03-java-etl-execution.png
├── 04-apex-test-results.png
├── .gitignore
├── README.md
└── sfdx-project.json
```

## Salesforce Data Model

### Customer__c

Stores customer records migrated from the legacy CRM.

| Field                 | Purpose                       |
| --------------------- | ----------------------------- |
| `Name`                | Customer name                 |
| `Old_CRM_ID__c`       | Unique ID from the legacy CRM |
| `Email__c`            | Customer email address        |
| `Phone__c`            | Customer phone number         |
| `Source_System__c`    | Original source system        |
| `Migration_Status__c` | Current migration status      |
| `Migration_Date__c`   | Date and time of migration    |

### Migration_Log__c

Stores an audit entry for each migration attempt.

| Field              | Purpose                                                  |
| ------------------ | -------------------------------------------------------- |
| `Customer__c`      | Lookup to the migrated customer                          |
| `Batch_Id__c`      | Identifier shared by records in the same migration batch |
| `Status__c`        | Success or failure status                                |
| `Error_Message__c` | Validation or integration error information              |
| `Timestamp__c`     | Time when the migration was attempted                    |

## Prerequisites

Install the following software before running the project:

* Salesforce Developer Edition org
* Salesforce CLI (`sf`)
* Node.js 18 or later
* npm
* Java JDK 17 or later
* Git

You can create a free Salesforce Developer Edition org from the [Salesforce Developer signup page](https://developer.salesforce.com/signup).

## Setup and Installation

### 1. Clone the repository

```bash
git clone https://github.com/varun339658/customer-migration-support-hub-.git
cd customer-migration-support-hub-
```

### 2. Authenticate with Salesforce

```bash
sf org login web --alias devOrg --set-default
```

This command opens a browser window where you can sign in to your Salesforce Developer Edition org.

Verify the authenticated org:

```bash
sf org display --target-org devOrg
```

### 3. Deploy the Salesforce metadata

Run this command from the project root:

```bash
sf project deploy start --source-dir force-app --target-org devOrg
```

### 4. Run the Apex tests

```bash
sf apex run test --target-org devOrg --code-coverage --result-format human --wait 20
```

The project contains tests for:

* Customer creation
* Required-field validation
* Successful migration logging
* Failed migration logging
* Apex REST requests
* Lightning controller methods

### 5. Configure the Node.js integration service

Move into the integration-service directory:

```bash
cd integration-service
npm install
```

Create a local `.env` file using `.env.example` as the template.

For Windows PowerShell:

```powershell
Copy-Item .env.example .env
```

For macOS or Linux:

```bash
cp .env.example .env
```

Configure the following environment variables inside `.env`:

```env
PORT=3000
SF_INSTANCE_URL=https://your-instance.my.salesforce.com
SF_ACCESS_TOKEN=your-salesforce-access-token
```

You can retrieve the instance URL and a temporary access token using:

```bash
sf org display --target-org devOrg --verbose
```

> Never commit the `.env` file or expose your Salesforce access token. The project `.gitignore` excludes `.env` from version control.

If you already have a configured `.env` file, do not run the copy command again because it could replace your existing configuration.

### 6. Start the integration service

```bash
npm start
```

The service starts at:

```text
http://localhost:3000
```

Verify that it is running:

```bash
curl http://localhost:3000/health
```

Expected response:

```json
{
  "status": "up",
  "salesforceConfigured": true
}
```

### 7. Compile the Java migration utility

Open another terminal and move into the migration utility directory:

```bash
cd migration-utility
javac *.java
```

### 8. Run the customer migration

```bash
java MigrationRunner ../sample-data/customers.csv http://localhost:3000/api/migrate
```

The migration utility:

1. Reads customer records from the CSV file.
2. Converts every CSV row into a Java customer object.
3. Validates required fields and data formats.
4. Rejects invalid records locally.
5. Sends valid records to the Node.js integration service.
6. Forwards the records to the Salesforce Apex REST endpoint.
7. Creates customer and migration-log records in Salesforce.
8. Writes local failures to `errors.log`.

The sample CSV intentionally includes invalid rows to demonstrate validation and error handling.

## Configure the Lightning Application

After deploying the Salesforce metadata:

1. Sign in to the Salesforce Developer Edition org.
2. Open **Setup**.
3. Search for **Lightning App Builder**.
4. Create or edit an App Page.
5. Add the `customerList` component.
6. Add the `migrationDashboard` component.
7. Save and activate the page.
8. Open the page from the Salesforce App Launcher.

The dashboard displays migration totals, batch IDs, timestamps, statuses, and error messages.

## REST Integration Flow

The Java utility sends validated customer data to the Node.js endpoint:

```text
POST http://localhost:3000/api/migrate
```

The Node.js service forwards the request to the Salesforce Apex REST endpoint using the configured Salesforce instance URL and bearer token.

This separation demonstrates how an external ETL client can communicate with Salesforce through a dedicated integration layer.

## What the Project Demonstrates

| Skill or requirement      | Implementation                                       |
| ------------------------- | ---------------------------------------------------- |
| Salesforce development    | Apex classes, custom objects, metadata, and LWCs     |
| Apex programming          | Service, controller, REST resource, and test classes |
| Lightning Web Components  | Customer list and migration dashboard                |
| Java and OOP              | Customer model, validator, and migration runner      |
| Node.js                   | Express-based integration service                    |
| REST API integration      | Java → Node.js → Salesforce                          |
| ETL pipeline              | Extract CSV, validate, transform, and load           |
| Data validation           | Required-field and format validation                 |
| Error handling            | Local error log and Salesforce migration-log records |
| Relational data modelling | Customer-to-migration-log lookup relationship        |
| MVC architecture          | LWC view, Apex controller, and Salesforce model      |
| Testing                   | Apex tests for success and failure scenarios         |
| Source control            | Git and GitHub                                       |
| Deployment                | Salesforce CLI metadata deployment                   |

## Testing

Apex unit tests are included for the service, REST resource, and Lightning controller:

```text
CustomerServiceTest.cls
CustomerRestResourceTest.cls
CustomerControllerTest.cls
```

Run the complete test suite:

```bash
sf apex run test --target-org devOrg --code-coverage --result-format human --wait 20
```

The tests cover successful operations, validation failures, REST requests, controller behavior, and migration error logging.

## Security

The repository does not store Salesforce credentials.

The following files and directories are excluded through `.gitignore`:

```gitignore
# Salesforce
.sf/
.sfdx/
.localdevserver/

# Node
node_modules/
npm-debug.log*

# Java
*.class

# Secrets
.env

# Logs
*.log
errors.log

# OS
.DS_Store
Thumbs.db
```

For a production deployment, use a Salesforce Connected App and the OAuth 2.0 JWT Bearer flow instead of manually configuring a temporary access token.

## Production Hardening

This repository is a portfolio-scale implementation. A production version should include:

* Salesforce Named Credentials
* Connected App with OAuth 2.0 JWT Bearer authentication
* Salesforce Bulk API for high-volume migrations
* Batch Apex or Queueable Apex for asynchronous processing
* Retry logic with exponential backoff
* Request timeouts and circuit-breaker handling
* Duplicate detection and idempotency
* Structured application logging
* Role-based access control
* GitHub Actions for automated testing and deployment
* Salesforce scratch-org validation
* Monitoring and alerting
* Data encryption and retention policies

## Future Enhancements

* CSV upload from the Lightning interface
* Real-time migration progress indicator
* Salesforce Bulk API 2.0 support
* Retry option for failed records
* Migration-history export
* Email notifications after batch completion
* Scheduled migration jobs
* Advanced dashboard charts
* Duplicate-record detection
* GitHub Actions CI/CD pipeline

## Author

**Mandadi Varun Reddy**

* GitHub: [varun339658](https://github.com/varun339658)
* Project repository: [Customer Migration & Support Hub](https://github.com/varun339658/customer-migration-support-hub-)

## License

This project is licensed under the MIT License and was built as a learning and portfolio project.
