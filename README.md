# Signal Desk · From news to a sales task

**MD Sofi Sameer | Sales operations & GTM automation**

Which news stories warrant a rep's attention? I built a prototype that checks for a named buyer and supporting evidence before it suggests a service or creates a follow-up task.

[One-page results](results.pdf) · [Reproduce the metrics](metrics.sql) · [Video transcript](transcript.txt)

![Signal Desk dashboard showing nine evaluations and one qualified signal](dashboard.png)

Download and open `index.html` in a browser. It runs offline. Select a feed, filter for evaluated articles, or export the filtered records as CSV. The article IDs in this demo replace source URLs. No account is required.

## What happened in one run

On 21 December 2026, nine feeds produced **399 entries covering 397 unique URLs**. The test evaluated one item per feed. Two feeds returned the same survey, so the nine evaluations covered **eight distinct articles (2.02%)**. One evaluation qualified. That is 11.11% of evaluations, not an estimate of model accuracy, buyer conversion or sales.

A news item about NHAI and a highway contract dispute passed the evidence checks. Four passages from a due diligence service document supported a litigation-check recommendation. The system produced one draft and one HubSpot task for contact research. It did not identify a decision maker. The run does not establish purchase intent, an email send, a customer relationship or revenue.

## How the workflow works

```mermaid
flowchart TD
  A[Nine RSS feeds] --> B[n8n and Google Sheets]
  B --> C[Select one item per feed]
  C --> D[Gemini extracts buyer and evidence]
  D --> E{Buyer and evidence qualify?}
  E -->|No| F[Record rejection]
  E -->|Yes| G[Check domain and look for a contact in Clay]
  G --> H[Retrieve service passages from Supabase]
  I[Service document and embeddings] --> H
  H --> J{Draft supported by evidence?}
  J -->|No| K[Manual review]
  J -->|Yes| L[HubSpot follow-up task]
```

The test used a 60-second pause before the eighth extraction. Results were exported to PostgreSQL. The published dashboard is an offline snapshot of the payload acknowledged by the database writer. A separate Power BI DirectQuery report was prepared but live refresh was not verified. The public dashboard works independently.

## Verify the numbers

Run `metrics.sql` in a scratch PostgreSQL or SQLite query window. The read-only query contains its own anonymized inputs and needs no connection to my database. Expect 399 entries, 397 distinct IDs, nine evaluations, eight distinct IDs evaluated, one qualified and eight rejected. The two feeds sharing the survey are tenders and outsourcing. Only the survey was evaluated twice.

The next experiment would deduplicate before sampling and compare distinct review coverage at a fixed model-request budget. A human-labelled evaluation set would be required to measure precision.

## Public scope

This is a portfolio demonstration. All article IDs are local labels. Live workflows, document contents, full article feeds, customer data, contact records, private endpoints and credentials are excluded. The example refers to a public news event, without implying endorsement. The video uses synthetic narration. Dashboard typeface: DM Sans, with its open font licence embedded.
