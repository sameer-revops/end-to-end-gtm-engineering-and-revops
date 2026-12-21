# Signal Desk | Sales signal automation

I built Signal Desk to answer a question I kept running into in sales research. When a supplier makes the news, which buyer has a reason to act?

The workflow looks for a named buyer and a supporting quote. It checks the service catalogue before drafting a follow-up and can assign a HubSpot task for a rep to review.

[Open the n8n workflow](n8n/sales.json) · [Explore the Power BI source](power-bi/SalesDirect) · [Inspect the SQL](sql) · [Download all files](https://github.com/sameer-revops/signal-desk-gtm-automation/archive/refs/heads/main.zip)

![Signal Desk Power BI layout with illustrative values from a recorded run](power-bi/Layouts/Preview.png)

*Illustrative Power BI preview using a prior test run. The DirectQuery projects contain no saved sales records.*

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
  M --> N[Power BI]
```

## Open the project

Download and extract the complete repository. Keep each `Sales.pbip` together with its own `Sales.Report` and `Sales.SemanticModel` folders.

| Power BI project | Pages | Use |
| --- | ---: | --- |
| [Sales Direct](power-bi/SalesDirect) | 4 | Start here for latest run, news sources, service matching and run history |
| [Signal Desk](power-bi/Layouts/SignalDesk) | 3 | Alternative layout for signals, run performance and service matching |
| [Overview](power-bi/Layouts/Overview) | 1 | Latest run and latest feeds only |
| [Sales Visuals](power-bi/SalesVisuals) | 3 | Reusable visuals with empty local tables |

1. In a fresh PostgreSQL test database, review and run [Sales_Analytics.sql](sql/Sales_Analytics.sql). It creates the sales tables, import function and five analytics views. [Check-views.sql](power-bi/SalesDirect/Check-views.sql) checks the view columns and latest totals. Fresh views start empty.
2. For service retrieval, use a Supabase test project with [Service_documents.sql](sql/Service_documents.sql). Both embedding nodes must produce the same 3,072 dimensions. Use a service document you have permission to process.
3. Import [sales.json](n8n/sales.json) into n8n. The export is inactive. Connect your own Google Sheets, Google Drive, Gemini, Supabase, PostgreSQL, Clay and HubSpot credentials in n8n. Use a test CRM. Manual runs can write records and consume API credits.
4. Replace `YOUR_SPREADSHEET_ID` and `YOUR_SERVICE_PDF_ID` in the respective nodes. Create an **Articles** tab with article_url, headline, published_at, summary, signal_type, feed_name and review_status. Create a **Signals** tab with buyer_company, india_connection, service_fit, evidence_quote and artical_url. The spelling `artical_url` matches the original mapping.
5. Load the PDF once and check retrieval before running sales collection. Leave `HUBSPOT_OWNER_ID` blank in **Prepare Signal for Rep Handoff** until you intend to enable CRM writes. Then set a test owner ID. Check the PostgreSQL import and review the latest run.
6. In the selected DirectQuery project's `Sales.SemanticModel/model.bim`, replace every `reporting.example.invalid:5432` with your host and port. Adjust the database name if necessary. Open the PBIP in Power BI Desktop and authenticate with a read-only reporting account. Refresh and compare with `analytics.latest_run`.

The export omits credential bindings, private file identifiers, owner IDs, live endpoints specific to my accounts and historical records. The workflow graph and Power BI file references were checked offline. Live integration tests and Windows rendering require a configured environment.
