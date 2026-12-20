-- IT Asset Management Analytics: KPI queries
-- Q1. Headline KPIs by phase (Before vs After)
SELECT phase,
       COUNT(*)                                                    AS requests,
       ROUND(AVG(tat_days), 2)                                     AS avg_tat_days,
       ROUND(100.0 * SUM(sla_met) / COUNT(*), 1)                   AS sla_adherence_pct,
       ROUND(100.0 * SUM(CASE WHEN fulfilment_source = 'Reuse' THEN 1 ELSE 0 END) / COUNT(*), 1) AS reuse_ratio_pct,
       ROUND(100.0 * SUM(CASE WHEN csat_score >= 4 THEN 1 ELSE 0 END)
             / NULLIF(SUM(CASE WHEN csat_score IS NOT NULL THEN 1 ELSE 0 END), 0), 1) AS csat_pct
FROM service_requests
GROUP BY phase;

-- Q2. TAT and SLA by location and phase
SELECT l.location_name, r.phase,
       ROUND(AVG(r.tat_days), 2) AS avg_tat_days,
       ROUND(100.0 * SUM(r.sla_met) / COUNT(*), 1) AS sla_adherence_pct
FROM service_requests r JOIN locations l ON l.location_id = r.location_id
WHERE r.phase IN ('Before', 'After')
GROUP BY l.location_name, r.phase
ORDER BY l.location_name, r.phase DESC;

-- Q3. Where does the time go? Average days per lifecycle stage
SELECT phase,
       ROUND(AVG(validation_days), 2)  AS validation,
       ROUND(AVG(approval_days), 2)    AS approval,
       ROUND(AVG(procurement_days), 2) AS procurement,
       ROUND(AVG(fulfilment_days), 2)  AS fulfilment,
       ROUND(100.0 * (AVG(validation_days) + AVG(approval_days)) / AVG(tat_days), 1) AS pct_time_in_validation_approval
FROM service_requests
WHERE phase IN ('Before', 'After')
GROUP BY phase;

-- Q4. SLA breaches by location (current "After" state)
SELECT l.location_name, COUNT(*) - SUM(r.sla_met) AS sla_breaches
FROM service_requests r JOIN locations l ON l.location_id = r.location_id
WHERE r.phase = 'After'
GROUP BY l.location_name
ORDER BY sla_breaches DESC;

-- Q5. Monthly TAT and SLA trend (improvement journey)
SELECT request_month,
       ROUND(AVG(tat_days), 2) AS avg_tat_days,
       ROUND(100.0 * SUM(sla_met) / COUNT(*), 1) AS sla_adherence_pct
FROM service_requests
GROUP BY request_month
ORDER BY request_month;

-- Q6. Idle inventory % by month and by location
SELECT snapshot_month,
       ROUND(100.0 * SUM(idle_assets) / SUM(total_assets), 1) AS idle_pct
FROM inventory_snapshots
GROUP BY snapshot_month
ORDER BY snapshot_month;

SELECT l.location_name,
       ROUND(100.0 * SUM(s.idle_assets) / SUM(s.total_assets), 1) AS idle_pct
FROM inventory_snapshots s JOIN locations l ON l.location_id = s.location_id
WHERE s.snapshot_month = '2025-12'
GROUP BY l.location_name;

-- Q7. Cost avoidance through reuse (by phase and asset type)
SELECT phase, asset_type,
       SUM(CASE WHEN fulfilment_source = 'Reuse' THEN 1 ELSE 0 END) AS reused_devices,
       ROUND(SUM(cost_avoided_usd), 0) AS cost_avoided_usd
FROM service_requests
GROUP BY phase, asset_type
ORDER BY phase, cost_avoided_usd DESC;

-- Q8. CSAT vs delivery time
SELECT CASE WHEN tat_days <= 2 THEN '1. 0-2 days'
            WHEN tat_days <= 3 THEN '2. 2-3 days'
            WHEN tat_days <= 5 THEN '3. 3-5 days'
            ELSE '4. 5+ days' END AS tat_bucket,
       COUNT(csat_score) AS responses,
       ROUND(100.0 * SUM(CASE WHEN csat_score >= 4 THEN 1 ELSE 0 END) / COUNT(csat_score), 1) AS csat_pct
FROM service_requests
WHERE csat_score IS NOT NULL
GROUP BY 1
ORDER BY 1;

-- Q9. Incidents by asset age band (supports the 3-year refresh cycle)
SELECT CASE WHEN age_years < 1 THEN '1. <1 yr'
            WHEN age_years < 2 THEN '2. 1-2 yrs'
            WHEN age_years < 3 THEN '3. 2-3 yrs'
            WHEN age_years < 4 THEN '4. 3-4 yrs'
            ELSE '5. 4+ yrs' END AS age_band,
       COUNT(*) AS assets,
       ROUND(100.0 * SUM(incidents_12m) / COUNT(*), 1) AS incidents_per_100_assets
FROM assets
WHERE status <> 'Disposed'
GROUP BY 1
ORDER BY 1;

-- Q10. Idle assets that could be reused (top 20 longest idle)
SELECT a.asset_id, a.asset_type, l.location_name, a.age_years, a.idle_days
FROM assets a JOIN locations l ON l.location_id = a.location_id
WHERE a.status = 'Idle' AND a.age_years < 3
ORDER BY a.idle_days DESC
LIMIT 20;
