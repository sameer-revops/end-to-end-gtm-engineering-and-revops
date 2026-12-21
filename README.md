# End-to-End GTM Strategy, Engineering & Revenue Operations

I designed and implemented a go-to-market strategy for third-party risk services in India. The starting question was simple. **When a supplier makes the news, which buyer has a reason to act?**

I automated the process from news collection to sales follow-up preparation and reporting. The workflow gives a sales rep the source, a suggested service and a draft to review. I built Power BI dashboards on the SQL reporting views to track how much of the news the workflow evaluated and which signals qualified.

[![Open the first-person GTM project walkthrough](demo/video-preview.jpg)](demo/GTM-Walkthrough-First-Person.mp4)

**[▶ Project walkthrough · 3 min 21 sec](demo/GTM-Walkthrough-First-Person.mp4)** · [Download the MP4](https://github.com/sameer-revops/end-to-end-gtm-engineering-and-revops/raw/refs/heads/main/demo/GTM-Walkthrough-First-Person.mp4)

I follow a highway contract dispute from the original news article through buyer qualification, a HubSpot research task and the Power BI dashboard. The video includes captions and AI narration.

[Read the GTM strategy](gtm-strategy/README.md) · [Explore the Smartlead plan](gtm-strategy/campaigns.md) · [Open the n8n workflow](n8n/sales.json) · [Inspect the SQL](sql) · [Download all files](https://github.com/sameer-revops/end-to-end-gtm-engineering-and-revops/archive/refs/heads/main.zip)

## GTM strategy and execution

| Decision | How I implemented it |
| --- | --- |
| Which accounts should we prioritise? | Look for an India-linked buyer affected by a supplier event. A mention of the supplier alone is insufficient. |
| What makes a signal worth pursuing? | Use Gemini to extract the buyer and a supporting quote from the article. Check that the event relates to a service we offer. |
| What should the rep pitch? | Use retrieval-augmented generation (RAG) to find relevant passages in the service catalogue stored in Supabase and ground the outreach draft in those passages. |
| Who should follow up? | Use n8n, API integrations and the Model Context Protocol (MCP) to coordinate Clay research and HubSpot company matching. Route the task to the configured rep for review. |
| Where can we improve? | Compare unique articles, evaluations and qualified signals in Power BI. Investigate duplicate coverage before increasing the number of model calls. |

## Power BI results from run 425

[![Power BI dashboard showing 397 unique articles, nine evaluations, one qualified signal, one validated draft and one HubSpot task](power-bi/run-425.webp)](power-bi/run-425.webp)

**21 December 2026 · 18:28 IST**

Nine feeds returned 399 entries and 397 unique URLs. The workflow sampled one entry per feed. Two feeds selected the same article, so only eight distinct articles were evaluated. That gives **2.02% coverage**. One of nine evaluations qualified (**11.11%**). The dashboard counts evaluations for this rate, including the repeated story. Neither rate measures sales conversion or model accuracy.

The qualified story concerned a highway contract dispute. Four service passages supported a litigation-check recommendation. The workflow prepared a draft and a contact research task. No decision maker was identified. My next change would be to remove duplicate URLs before sampling and compare coverage using the same number of model calls.

## Workflow

[![n8n workflow from nine news feeds through buyer qualification, service retrieval, HubSpot and PostgreSQL](n8n/workflow.webp)](n8n/workflow.webp)

[Open the full workflow screenshot](n8n/workflow.webp) · [Inspect the node settings](n8n/sales.json)

### Architecture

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
| How many entries and distinct URLs did each feed supply? | `analytics.latest_feeds` and `analytics.feed_summary` |
| Which services did the workflow recommend? | `analytics.service_summary` |

The public repository includes the n8n workflow and SQL scripts. The Power BI report files and refresh configuration are separate. To recreate the reporting step, connect Power BI to the PostgreSQL views above and compare the latest run totals with the n8n execution.

## Business impact and next steps

The pilot produced one validated draft and one HubSpot task. I had limited resources, so I kept automated email campaigns outside the pilot. My [Smartlead and business impact plan](gtm-strategy/campaigns.md) covers how I would automate approved follow-ups, bring campaign events into PostgreSQL and use Power BI to compare positive replies, meetings and cost per approved task. I would measure time savings against a manual baseline before claiming an efficiency gain.

## Open the project

1. In a fresh PostgreSQL test database, review and run [Sales_Analytics.sql](sql/Sales_Analytics.sql). It creates the sales tables, import function and five analytics views. [Check-views.sql](sql/Check-views.sql) checks the view columns and latest totals. Fresh views start empty.
2. For service retrieval, use a Supabase test project with [Service_documents.sql](sql/Service_documents.sql). Both embedding nodes must produce the same 3,072 dimensions. Use a service document you have permission to process.
3. Import [sales.json](n8n/sales.json) into n8n. The export is inactive. Connect your own Google Sheets, Google Drive, Gemini, Supabase, PostgreSQL, Clay and HubSpot credentials in n8n. Use a test CRM. Manual runs can write records and consume API credits.
4. Replace `YOUR_SPREADSHEET_ID` and `YOUR_SERVICE_PDF_ID` in the respective nodes. Create an **Articles** tab with article_url, headline, published_at, summary, signal_type, feed_name and review_status. Create a **Signals** tab with buyer_company, india_connection, service_fit, evidence_quote and artical_url. The spelling `artical_url` matches the original mapping.
5. Load the PDF once and check retrieval before running sales collection. Leave `HUBSPOT_OWNER_ID` blank in **Prepare Signal for Rep Handoff** until you intend to enable CRM writes. Then set a test owner ID. Check the PostgreSQL import and review the latest run.
6. Run `SELECT * FROM analytics.latest_run;` and compare the counts with the workflow execution. Use `analytics.feed_summary` to check individual feeds.

The public export omits credential bindings, private file identifiers, owner IDs, account-specific endpoints and historical records. The workflow graph was checked offline. Live integration tests require a configured environment.
