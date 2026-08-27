# Customer Migration & Support Hub

A small end-to-end Salesforce project simulating a company migrating customer
data from a legacy CRM into Salesforce — built to demonstrate Apex, Lightning
Web Components, Java, Node.js, REST integration, ETL, and deployment/version
control practices together in one working system.

## Problem It Solves

A company is retiring an old CRM and needs to migrate customer records into
Salesforce, with validation, error visibility, and a UI for the support team
to search and monitor the migration.

## Architecture

```
customers.csv (legacy CRM export)
        │
        ▼
Java ETL Utility  ──validates/transforms──▶  Node.js Integration Service
(migration-utility/)                          (integration-service/)
        │                                              │
        │                                   REST callout (Bearer token)
        │                                              ▼
        │                                   Salesforce REST Endpoint
        │                                   (CustomerRestResource.cls)
        │                                              │
        └── errors.log (bad rows caught locally)       ▼
                                            CustomerService.cls (Apex)
                                                        │
                                        ┌───────────────┴───────────────┐
                                        ▼                               ▼
                                Customer__c records          Migration_Log__c records
                                        │                               │
                                        └───────────┬───────────────────┘
                                                     ▼
                                    Lightning Web Components
                                    (customerList, migrationDashboard)
                                    via CustomerController.cls
```

**Layers, mapped to standard MVC:**
- **Model** — `Customer__c` / `Migration_Log__c` custom objects
- **Controller** — `CustomerController.cls` (LWC-facing), `CustomerRestResource.cls` (external REST)
- **View** — `customerList` and `migrationDashboard` Lightning Web Components

## Repository Structure

```
CustomerMigrationHub/
├── force-app/main/default/
│   ├── classes/          Apex: services, REST resource, LWC controller, tests
│   ├── lwc/               customerList, migrationDashboard
│   └── objects/           Customer__c, Migration_Log__c
├── integration-service/   Node.js/Express microservice (Java → Salesforce)
├── migration-utility/     Java ETL: extract CSV, validate, transform, load
├── sample-data/           customers.csv (includes intentionally bad rows)
├── sfdx-project.json
└── .gitignore
```

## Prerequisites

- Salesforce Developer Edition org ([signup](https://developer.salesforce.com/signup))
- Salesforce CLI (`sf`)
- Node.js 18+ and npm
- Java JDK 17+
- Git

## Setup & Run — Step by Step

### 1. Authenticate and deploy to Salesforce

```bash
sf org login web --alias devOrg --set-default
sf project deploy start --source-dir force-app
sf apex run test --code-coverage --result-format human
```

### 2. Get an access token for the integration service

```bash
sf org display --target-org devOrg --verbose
```
Copy the `Access Token` and `Instance Url` values.

### 3. Configure and start the integration service

```bash
cd integration-service
npm install
cp .env.example .env
# edit .env: paste SF_INSTANCE_URL and SF_ACCESS_TOKEN
npm start
```
Check it's up: `curl http://localhost:3000/health`

### 4. Run the Java migration utility

```bash
cd migration-utility
javac *.java
java MigrationRunner ../sample-data/customers.csv http://localhost:3000/api/migrate
```
This reads the sample CSV (which includes two intentionally invalid rows),
validates each row, posts valid ones to the Node service, and writes any
failures to `errors.log`.

### 5. View the results in Salesforce

In Setup → Lightning App Builder, add the `customerList` and
`migrationDashboard` components to an App Page (or a Home Page), then open
the app. You should see the successfully migrated customers, plus the
dashboard showing success/error counts and the specific error messages for
the rows that failed validation.

## What Each Piece Demonstrates

| Requirement | Where |
|---|---|
| Salesforce / Apex | `force-app/main/default/classes/` |
| Lightning Web Components + JavaScript | `force-app/main/default/lwc/` |
| Java, OOP | `migration-utility/` (`Customer`, `CustomerValidator`, `MigrationRunner`) |
| Node.js | `integration-service/server.js` |
| REST APIs / integration | Java → Node → Salesforce REST resource |
| ETL / data migration | CSV extract → Java validate/transform → Apex load |
| RDBMS concepts | `Customer__c` ↔ `Migration_Log__c` lookup relationship |
| MVC architecture | LWC (View) → Apex Controller → Custom Objects (Model) |
| Networking (HTTP/HTTPS) | Every service boundary uses HTTPS REST calls |
| Debugging / failed-record handling | `Migration_Log__c`, `errors.log`, dashboard error view |
| Source control / deployment | This Git repo + `sf project deploy start` |

## Testing

Apex unit tests are included for the service, REST resource, and controller
classes (`*Test.cls`), covering both success paths and failure/error-logging
paths. Run them with:
```bash
sf apex run test --code-coverage --result-format human
```

## Production Hardening Notes

This is a portfolio-scale demo. In a real production implementation:
- Replace the hardcoded bearer token with a **Named Credential** and a
  **Connected App using the OAuth 2.0 JWT Bearer flow** for server-to-server auth.
- Use the **Bulk API** or **Batch Apex** for large data volumes instead of
  synchronous REST calls per record.
- Add **GitHub Actions** to run `sf apex run test` and deploy to a scratch
  org automatically on push (CI/CD).
- Add retry/backoff logic in the Node service for transient Salesforce
  API failures.

## License

MIT — built as a learning/portfolio project.
