# Go-to-market strategy for third-party risk services in India

[Project overview](../README.md) · [Workflow](../n8n/sales.json) · [Campaign and measurement plan](campaigns.md)

**Sales decision**  
 Which organisation should a sales rep research today, and what evidence makes the conversation timely?

I designed this pilot around a problem with supplier news. A headline often names the supplier, while the organisation that may need a risk assessment is its customer. The workflow looks for evidence of that relationship before asking a rep to act.

## Who to prioritise

My starting hypothesis is that a specific supplier event gives a risk or procurement team a stronger reason to respond than a generic introduction. I would test that hypothesis first with India-linked banks and NBFCs that outsource critical services, then with large enterprises managing contractors. These segments guide prospecting. The workflow can qualify other named buyers with evidence of an India connection and a service fit.

| Target account and trigger | First person to research | Question to validate | Potential offer to check against the catalogue |
| --- | --- | --- | --- |
| Bank or NBFC appointing an outsourcing partner | Head of third-party risk or vendor management | What checks remain before onboarding? | Vendor due diligence |
| Enterprise whose contractor faces a contract dispute | Procurement lead or legal counsel | Does the dispute affect a renewal or contract review? | Litigation history check |
| Organisation linked to a supplier reporting financial distress | Supplier risk or business continuity lead | Which dependencies need reassessment? | Financial risk review |

These roles are research targets. A news mention alone does not establish that someone owns a budget or intends to buy.

## How a story becomes a sales task

1. **Collect.** The pilot starts manually and reads nine RBI and Google News feeds. It stores articles by URL in Google Sheets and samples unreviewed stories for evaluation.
2. **Qualify.** Require a named buyer, an India connection, a plausible service fit and a supporting quotation. Reject generic categories such as “all banks” and stories that identify only a supplier.
3. **Research.** Check the buyer's domain and use Clay when available. If no decision maker is found, the rep's next step is contact research.
4. **Match the offer.** Retrieve passages from the service catalogue in Supabase. Use the passages and article evidence to draft a relevant message. Route unsupported recommendations for manual review.
5. **Hand off.** With an owner configured, check HubSpot for a matching company and an existing article task. Give the rep the source, rationale, suggested service and next action. The rep checks the facts and decides whether to contact anyone.

## How I would prioritise the rep's queue

The following is a proposed manual triage rule. The current workflow uses qualification checks without a numeric score.

| Priority | Evidence | Rep action |
| --- | --- | --- |
| High | Verified buyer relationship, supported offer, relevant contact and a documented upcoming decision | Check the source and approve or revise the draft |
| Research | Supported offer but contact or timing is uncertain | Identify the owner or confirm the decision date |
| Hold | Weak evidence, duplicate task or unsupported offer | Record the reason and withhold outreach |

## Example from the pilot

A highway contract dispute passed the buyer checks. The retrieval step returned four passages supporting a litigation check. The workflow prepared a draft and a research task because it could not identify a decision maker. Under the proposed triage rule, this belongs in **Research**.

An example opening for a verified procurement contact might read as follows.

> I saw the public report about the highway contract dispute. Is contractor litigation history part of your next review? I can share an example of the checks we would include if that would help.

This is an illustrative draft. The pilot did not send a campaign.

## What the pilot established

[Power BI run 425](../power-bi/run-425.webp) recorded 399 feed entries, 397 distinct URLs, nine evaluations, one qualified signal, one validated draft and one HubSpot task. The first bottleneck was sampling. Two feeds selected the same story, so only eight distinct URLs reached evaluation.

My next test would replay the same input with duplicate URLs removed before sampling. I would hold the budget at nine evaluations and compare distinct articles reviewed, rep-approved tasks and cost per approved task. The [measurement plan](campaigns.md) explains how I would test whether the workflow saves time and generates useful conversations.
