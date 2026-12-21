# Smartlead campaign and business impact plan

[Project overview](../README.md) · [GTM strategy](README.md) · [Current SQL views](../sql/Sales_Analytics.sql)

**Proposed extension.** I had limited resources for this pilot, so I stopped at draft preparation, HubSpot handoff and operational reporting. I did not implement Smartlead sending or campaign event tracking. The current Power BI dashboard measures workflow activity. Reply rates, meetings, revenue and time savings remain unmeasured.

## From an approved draft to a measurable campaign

1. **Approve the recipient.** A rep verifies the buyer, source, service, work email and relevance. Exclude suppressed addresses, unresolved contacts and accounts already in an active sequence. Run 425 would stay in research until a contact was verified.
2. **Enrol once.** Use n8n to pass approved recipients and personalised copy to Smartlead. Store the original signal URL, run ID, HubSpot company and contact IDs, campaign ID and recipient ID in PostgreSQL. Check for an existing enrolment before retrying.
3. **Automate follow-up.** Test an initial email about the specific trigger and one follow-up four business days later offering a relevant checklist. Stop on a reply, bounce or opt-out. Assign interested replies to the HubSpot owner.
4. **Record outcomes.** Import campaign events into PostgreSQL through n8n. Keep the event ID, recipient, campaign, event type and timestamp. Deduplicate retries and preserve opt-outs across campaigns. Have the rep classify replies and record meetings in HubSpot.
5. **Report in Power BI.** Join campaign events to the original signal and CRM outcomes. Compare source, segment, service and campaign. Count distinct recipients for response rates so follow-ups cannot inflate the denominator.

## Proposed dashboard

| Metric | Calculation | Decision |
| --- | --- | --- |
| Rep acceptance | Approved tasks / reviewed tasks | Which signals deserve more research time? |
| Bounce rate | Unique recipients who bounced / unique recipients sent to | Should we pause a contact source? |
| Positive reply rate | Unique positive responders / unique recipients with confirmed delivery | Which segment and offer warrant a second test? |
| Meeting rate | Unique recipients booking a meeting / unique recipients with confirmed delivery | Are replies turning into meetings? |
| Cost per approved task | Attributable tool and labour costs / approved tasks | Is automation economical at this volume? |

Use the same observation window for both cohorts. Show counts beside rates and leave rates blank when the denominator is zero or delivery data is unavailable. Track meetings held separately from bookings. Count revenue only when a linked CRM opportunity closes as won under a defined attribution rule.

## How I would measure efficiency

**Manual baseline.** Give a reviewer a fixed set of articles and a service catalogue. Time the work from reading each article through rejection or a ready-to-review CRM task.

**Assisted comparison.** Use the same articles and acceptance criteria. Alternate which reviewer uses automation first to reduce familiarity effects. Include time spent correcting drafts, resolving duplicates and researching missing contacts. Track elapsed processing time separately from hands-on work.

**Decision rule.** Compare total hands-on minutes per approved task, cost per approved task and the share of accepted tasks with unsupported claims. Expand only if effort falls without reducing evidence quality. Review rejected stories for missed buyers before increasing volume.

To test outreach separately, assign comparable eligible accounts within each segment to either a signal-specific email or a standard introduction. Keep the offer, sender and follow-up timing consistent. Compare positive replies and meetings over the same period. A single qualified signal is insufficient to judge campaign performance.
