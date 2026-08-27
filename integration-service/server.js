/**
 * Integration microservice
 * Sits between the Java ETL utility and Salesforce.
 *  1. Receives a validated customer record over REST from Java.
 *  2. Performs a lightweight "enrichment" step (stands in for a real
 *     third-party/legacy-system lookup).
 *  3. Forwards the enriched record to the Salesforce Apex REST endpoint
 *     using a bearer token (swap for Named Credential + OAuth JWT in prod).
 */
const express = require('express');
const axios = require('axios');
require('dotenv').config();

const app = express();
app.use(express.json());

const PORT = process.env.PORT || 3000;
const SF_INSTANCE_URL = process.env.SF_INSTANCE_URL;
const SF_ACCESS_TOKEN = process.env.SF_ACCESS_TOKEN;
const SF_ENDPOINT = '/services/apexrest/customerMigration/';

function requireSalesforceConfig(req, res, next) {
    if (!SF_INSTANCE_URL || !SF_ACCESS_TOKEN) {
        return res.status(500).json({
            status: 'error',
            message: 'Missing SF_INSTANCE_URL or SF_ACCESS_TOKEN. Check your .env file.'
        });
    }
    next();
}

app.get('/health', (req, res) => {
    res.json({ status: 'up', salesforceConfigured: Boolean(SF_INSTANCE_URL && SF_ACCESS_TOKEN) });
});

app.post('/api/migrate', requireSalesforceConfig, async (req, res) => {
    const record = req.body;

    if (!record || !record.email) {
        return res.status(400).json({ status: 'error', message: 'Payload missing required field: email' });
    }

    // Simulated enrichment step — in a real integration this might call a
    // third-party address/verification API, another CRM, or a data warehouse.
    const enriched = {
        ...record,
        source: record.source || 'LegacyCRM',
        receivedAt: new Date().toISOString()
    };

    try {
        const sfResponse = await axios.post(
            `${SF_INSTANCE_URL}${SF_ENDPOINT}`,
            enriched,
            {
                headers: {
                    Authorization: `Bearer ${SF_ACCESS_TOKEN}`,
                    'Content-Type': 'application/json'
                },
                timeout: 10000
            }
        );

        console.log(`[migrate] forwarded ${enriched.email} -> Salesforce (${sfResponse.status})`);
        return res.status(sfResponse.status).json({ status: 'forwarded', salesforce: sfResponse.data });

    } catch (err) {
        const sfError = err.response?.data;
        console.error(`[migrate] failed for ${enriched.email}:`, sfError || err.message);
        return res.status(err.response?.status || 500).json({
            status: 'error',
            message: sfError?.message || err.message
        });
    }
});

app.listen(PORT, () => {
    console.log(`Integration service running on http://localhost:${PORT}`);
    console.log(`Salesforce target: ${SF_INSTANCE_URL || '(not configured — set SF_INSTANCE_URL in .env)'}`);
});
