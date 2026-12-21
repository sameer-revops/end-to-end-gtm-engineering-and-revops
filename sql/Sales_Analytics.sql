-- Supabase setup for new n8n executions. No historical rows included.
-- Each execution is an immutable snapshot. Replaying the same ID is a no-op.
BEGIN;
CREATE SCHEMA IF NOT EXISTS sales;
CREATE SCHEMA IF NOT EXISTS analytics;
CREATE TABLE IF NOT EXISTS sales.automation_logs (
    execution_id text PRIMARY KEY, captured_at timestamptz NOT NULL,
    loaded_at timestamptz NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS sales.articles (
    row_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    execution_id text NOT NULL REFERENCES sales.automation_logs(execution_id),
    article_url text,
    headline text,
    published_at timestamptz,
    summary text,
    signal_type text,
    feed_name text
);
CREATE INDEX IF NOT EXISTS articles_run_idx ON sales.articles(execution_id);
CREATE TABLE IF NOT EXISTS sales.signal_qualification (
    row_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    execution_id text NOT NULL REFERENCES sales.automation_logs(execution_id),
    article_url text,
    buyer_company text,
    india_connection text,
    service_fit text,
    evidence_quote text,
    is_qualified boolean,
    buyer_identity_status text
);
CREATE INDEX IF NOT EXISTS signal_qualification_run_idx ON sales.signal_qualification(execution_id);
CREATE TABLE IF NOT EXISTS sales.companies (
    row_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    execution_id text NOT NULL REFERENCES sales.automation_logs(execution_id),
    article_url text,
    company_name text,
    domain text,
    industry text,
    company_size text,
    location text,
    linkedin_url text,
    company_type text,
    contact_status text,
    hubspot_company_id text
);
CREATE INDEX IF NOT EXISTS companies_run_idx ON sales.companies(execution_id);
CREATE TABLE IF NOT EXISTS sales.contacts (
    row_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    execution_id text NOT NULL REFERENCES sales.automation_logs(execution_id),
    article_url text,
    domain text,
    full_name text,
    job_title text,
    linkedin_url text
);
CREATE INDEX IF NOT EXISTS contacts_run_idx ON sales.contacts(execution_id);
CREATE TABLE IF NOT EXISTS sales.rag_results (
    row_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    execution_id text NOT NULL REFERENCES sales.automation_logs(execution_id),
    article_url text,
    retrieved_chunks integer,
    highest_similarity double precision,
    service_match boolean,
    recommended_service text,
    reason_to_pitch text,
    supporting_excerpt text,
    draft text,
    review_reason text
);
CREATE INDEX IF NOT EXISTS rag_results_run_idx ON sales.rag_results(execution_id);
CREATE TABLE IF NOT EXISTS sales.crm_tasks (
    row_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    execution_id text NOT NULL REFERENCES sales.automation_logs(execution_id),
    article_url text,
    hubspot_task_id text,
    owner_id text,
    task_status text,
    contact_status text,
    next_action text,
    created_at timestamptz,
    due_at timestamptz
);
CREATE INDEX IF NOT EXISTS crm_tasks_run_idx ON sales.crm_tasks(execution_id);
CREATE OR REPLACE FUNCTION sales.import_run(payload jsonb)
RETURNS text LANGUAGE plpgsql SECURITY INVOKER SET search_path=pg_catalog AS $fn$
DECLARE run_key text := nullif(payload->>'execution_id','');
BEGIN
    IF run_key IS NULL OR coalesce(jsonb_array_length(payload->'articles'),0)=0 THEN
        RAISE EXCEPTION 'Missing execution ID or article data';
    END IF;
    INSERT INTO sales.automation_logs(execution_id,captured_at)
    VALUES(run_key,(payload->>'captured_at')::timestamptz)
    ON CONFLICT (execution_id) DO NOTHING;
    IF NOT FOUND THEN RETURN 'Already imported ' || run_key; END IF;
    INSERT INTO sales.articles (execution_id, article_url, headline, published_at, summary, signal_type, feed_name)
    SELECT run_key, x.* FROM jsonb_to_recordset(payload->'articles') AS x(
    article_url text,
    headline text,
    published_at timestamptz,
    summary text,
    signal_type text,
    feed_name text);
    INSERT INTO sales.signal_qualification (execution_id, article_url, buyer_company, india_connection, service_fit, evidence_quote, is_qualified, buyer_identity_status)
    SELECT run_key, x.* FROM jsonb_to_recordset(payload->'signal_qualification') AS x(
    article_url text,
    buyer_company text,
    india_connection text,
    service_fit text,
    evidence_quote text,
    is_qualified boolean,
    buyer_identity_status text);
    INSERT INTO sales.companies (execution_id, article_url, company_name, domain, industry, company_size, location, linkedin_url, company_type, contact_status, hubspot_company_id)
    SELECT run_key, x.* FROM jsonb_to_recordset(payload->'companies') AS x(
    article_url text,
    company_name text,
    domain text,
    industry text,
    company_size text,
    location text,
    linkedin_url text,
    company_type text,
    contact_status text,
    hubspot_company_id text);
    INSERT INTO sales.contacts (execution_id, article_url, domain, full_name, job_title, linkedin_url)
    SELECT run_key, x.* FROM jsonb_to_recordset(payload->'contacts') AS x(
    article_url text,
    domain text,
    full_name text,
    job_title text,
    linkedin_url text);
    INSERT INTO sales.rag_results (execution_id, article_url, retrieved_chunks, highest_similarity, service_match, recommended_service, reason_to_pitch, supporting_excerpt, draft, review_reason)
    SELECT run_key, x.* FROM jsonb_to_recordset(payload->'rag_results') AS x(
    article_url text,
    retrieved_chunks integer,
    highest_similarity double precision,
    service_match boolean,
    recommended_service text,
    reason_to_pitch text,
    supporting_excerpt text,
    draft text,
    review_reason text);
    INSERT INTO sales.crm_tasks (execution_id, article_url, hubspot_task_id, owner_id, task_status, contact_status, next_action, created_at, due_at)
    SELECT run_key, x.* FROM jsonb_to_recordset(payload->'crm_tasks') AS x(
    article_url text,
    hubspot_task_id text,
    owner_id text,
    task_status text,
    contact_status text,
    next_action text,
    created_at timestamptz,
    due_at timestamptz);
    RETURN run_key;
END;
$fn$;
REVOKE ALL ON FUNCTION sales.import_run(jsonb) FROM PUBLIC;
CREATE OR REPLACE VIEW analytics.run_summary AS
SELECT l.execution_id,l.captured_at,a.feed_entries,a.unique_urls,
 q.evaluated,q.qualified,q.evaluated-q.qualified AS rejected,
 round(100.0*q.qualified/nullif(q.evaluated,0),2) AS qualification_pct,
 round(100.0*q.reviewed_urls/nullif(a.unique_urls,0),2) AS coverage_pct,
 (SELECT count(*) FROM sales.companies c WHERE c.execution_id=l.execution_id) AS company_observations,
 (SELECT count(*) FROM sales.contacts c WHERE c.execution_id=l.execution_id) AS contacts_selected,
 (SELECT count(*) FROM sales.rag_results r WHERE r.execution_id=l.execution_id AND r.service_match AND r.draft IS NOT NULL) AS validated_drafts,
 (SELECT count(DISTINCT hubspot_task_id) FROM sales.crm_tasks t WHERE t.execution_id=l.execution_id) AS tasks_created
FROM sales.automation_logs l
CROSS JOIN LATERAL (SELECT count(*) feed_entries,count(DISTINCT article_url) unique_urls FROM sales.articles WHERE execution_id=l.execution_id) a
CROSS JOIN LATERAL (SELECT count(*) evaluated,count(*) FILTER(WHERE is_qualified) qualified,count(DISTINCT article_url) reviewed_urls FROM sales.signal_qualification WHERE execution_id=l.execution_id) q;
CREATE OR REPLACE VIEW analytics.feed_summary AS
SELECT l.execution_id,l.captured_at,a.feed_name,count(*) AS feed_entries,count(DISTINCT a.article_url) AS unique_urls
FROM sales.articles a JOIN sales.automation_logs l USING(execution_id)
GROUP BY l.execution_id,l.captured_at,a.feed_name;
CREATE OR REPLACE VIEW analytics.service_summary AS
SELECT l.execution_id,l.captured_at,r.recommended_service,r.service_match,r.review_reason,
 count(*) AS signals,avg(r.retrieved_chunks) AS avg_passages
FROM sales.rag_results r JOIN sales.automation_logs l USING(execution_id)
GROUP BY l.execution_id,l.captured_at,r.recommended_service,r.service_match,r.review_reason;
CREATE OR REPLACE VIEW analytics.latest_run AS
SELECT execution_id, captured_at AT TIME ZONE 'Asia/Kolkata' AS captured_ist,
feed_entries, unique_urls, evaluated, qualified, rejected, validated_drafts, tasks_created
FROM analytics.run_summary
ORDER BY captured_at DESC,execution_id DESC LIMIT 1;
CREATE OR REPLACE VIEW analytics.latest_feeds AS
SELECT f.feed_name, f.unique_urls, f.feed_entries
FROM analytics.feed_summary f JOIN analytics.latest_run l USING (execution_id);
COMMIT;
SELECT * FROM analytics.latest_run;
-- No rows on a fresh installation. This query should return the new execution after n8n writes.
