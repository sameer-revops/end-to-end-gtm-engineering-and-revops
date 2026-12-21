# End-to-End GTM Strategy, Engineering & Revenue Operations

I designed and implemented a go-to-market strategy for third-party risk services in India. The starting question was simple. **When a supplier makes the news, which buyer has a reason to act?**

I automated the process from news collection to sales follow-up preparation and reporting. The workflow gives a sales rep the source, a suggested service and a draft to review. I built Power BI dashboards on the SQL reporting views to track how much of the news the workflow evaluated and which signals qualified.

[Open the n8n workflow](n8n/sales.json) · [Inspect the SQL](sql) · [Download all files](https://github.com/sameer-revops/end-to-end-gtm-engineering-and-revops/archive/refs/heads/main.zip)

## GTM strategy and execution

| Decision | How I implemented it |
| --- | --- |
| Which accounts should we prioritise? | Look for an India-linked buyer affected by a supplier event. A mention of the supplier alone is insufficient. |
| What makes a signal worth pursuing? | Use Gemini to extract the buyer and a supporting quote from the article. Check that the event relates to a service we offer. |
| What should the rep pitch? | Use retrieval-augmented generation (RAG) to find relevant passages in the service catalogue stored in Supabase and ground the outreach draft in those passages. |
| Who should follow up? | Use n8n, API integrations and the Model Context Protocol (MCP) to coordinate Clay research and HubSpot company matching. Route the task to the configured rep for review. |
| Where can we improve? | Compare unique articles, evaluations and qualified signals in Power BI. Investigate duplicate coverage before increasing the number of model calls. |

## What I learned from one run

Nine feeds returned 399 entries and 397 unique URLs. The workflow sampled one entry per feed. Two feeds selected the same article, so only eight distinct articles were evaluated. That gives **2.02% coverage**. One of nine evaluations qualified. That percentage describes this sample and cannot establish model accuracy or conversion.

The qualified story concerned a highway contract dispute. Four service passages supported a litigation-check recommendation. The workflow prepared a draft and a contact research task. No decision maker was identified. My next change would be to remove duplicate URLs before sampling and compare coverage using the same number of model calls.

## Workflow

```mermaid
flowchart TD
  A[Nine RSS feeds] --> B[n8n and Google Sheets]
  B --> C[Gemini extracts a buyer and quote]
  C --> D{Evidence qualifies?}
  D -->|No| E[Record rejection]
  D -->|Yes| F[Check domain and search Clay when available]
  F --> G[Retrieve service passages]
  H[Google Drive PDF] --> I[Gemini embeddings and Supabase pgvector]
  I --> G
  G --> J{Draft supported?}
  J -->|No| K[Manual review]
  J -->|Yes, owner configured| L[HubSpot task]
  B -. Run analytics .-> M[PostgreSQL]
  M --> N[SQL reporting views]
  N --> O[Power BI dashboards]
```

## Revenue operations and Power BI automation

I used SQL to write workflow results to PostgreSQL and built Power BI dashboards as part of the reporting automation. Each successful import updates the data available through the reporting views. When Power BI refreshes, the dashboards pick up those results without a separate spreadsheet export.

| Reporting question | PostgreSQL views |
| --- | --- |
| How did the latest run compare with previous runs? | `analytics.latest_run` and `analytics.run_summary` |
| Which feeds contributed signals? | `analytics.latest_feeds` and `analytics.feed_summary` |
| Which services did the workflow recommend? | `analytics.service_summary` |

The public repository includes the n8n workflow and SQL scripts. The Power BI report files and refresh configuration are separate. To recreate the reporting step, connect Power BI to the PostgreSQL views above and compare the latest run totals with the n8n execution.

## Open the project

1. In a fresh PostgreSQL test database, review and run [Sales_Analytics.sql](sql/Sales_Analytics.sql). It creates the sales tables, import function and five analytics views. [Check-views.sql](sql/Check-views.sql) checks the view columns and latest totals. Fresh views start empty.
2. For service retrieval, use a Supabase test project with [Service_documents.sql](sql/Service_documents.sql). Both embedding nodes must produce the same 3,072 dimensions. Use a service document you have permission to process.
3. Import [sales.json](n8n/sales.json) into n8n. The export is inactive. Connect your own Google Sheets, Google Drive, Gemini, Supabase, PostgreSQL, Clay and HubSpot credentials in n8n. Use a test CRM. Manual runs can write records and consume API credits.
4. Replace `YOUR_SPREADSHEET_ID` and `YOUR_SERVICE_PDF_ID` in the respective nodes. Create an **Articles** tab with article_url, headline, published_at, summary, signal_type, feed_name and review_status. Create a **Signals** tab with buyer_company, india_connection, service_fit, evidence_quote and artical_url. The spelling `artical_url` matches the original mapping.
5. Load the PDF once and check retrieval before running sales collection. Leave `HUBSPOT_OWNER_ID` blank in **Prepare Signal for Rep Handoff** until you intend to enable CRM writes. Then set a test owner ID. Check the PostgreSQL import and review the latest run.
6. Run `SELECT * FROM analytics.latest_run;` and compare the counts with the workflow execution. Use `analytics.feed_summary` to check individual feeds.

The public export omits credential bindings, private file identifiers, owner IDs, account-specific endpoints and historical records. The workflow graph was checked offline. Live integration tests require a configured environment.
