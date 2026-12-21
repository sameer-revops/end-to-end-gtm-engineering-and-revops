-- Optional. Read-only. Execute each statement separately in Supabase.
-- Expected field counts: feed_summary 5, latest_feeds 3, latest_run 9,
-- run_summary 13 and service_summary 7.
SELECT table_name, count(*) AS fields,
       string_agg(column_name, ', ' ORDER BY ordinal_position) AS columns
FROM information_schema.columns
WHERE table_schema = 'analytics'
AND table_name IN ('feed_summary','latest_feeds','latest_run','run_summary','service_summary')
GROUP BY table_name ORDER BY table_name;

SELECT * FROM analytics.latest_run;

SELECT l.execution_id, l.feed_entries, l.unique_urls, l.evaluated, l.qualified,
       l.rejected, l.validated_drafts, l.tasks_created, r.qualification_pct,
       r.coverage_pct, (SELECT sum(feed_entries) FROM analytics.latest_feeds) AS entries_across_feeds
FROM analytics.latest_run l LEFT JOIN analytics.run_summary r USING (execution_id);
