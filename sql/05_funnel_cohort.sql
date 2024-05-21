-- =============================================================
-- 05_funnel_cohort.sql
-- Conversion funnel analysis and monthly cohort retention.
-- =============================================================

USE ecommerce_db;

-- ── 1. Overall conversion funnel ─────────────────────────
SELECT
    'Sessions'              AS funnel_stage,
    COUNT(*)                AS count,
    100.0                   AS conversion_pct
FROM sessions

UNION ALL

SELECT
    'Converted Sessions'    AS funnel_stage,
    COUNT(*)                AS count,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM sessions), 1)
FROM sessions WHERE converted = 1

UNION ALL

SELECT
    'Completed Orders'      AS funnel_stage,
    COUNT(*)                AS count,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM sessions), 1)
FROM orders WHERE status = 'completed';


-- ── 2. Conversion rate by traffic source ─────────────────
SELECT
    source,
    COUNT(*)                                           AS sessions,
    SUM(converted)                                     AS conversions,
    ROUND(SUM(converted) * 100.0 / COUNT(*), 1)        AS conversion_rate_pct,
    ROUND(AVG(session_duration_sec) / 60, 1)           AS avg_duration_min,
    ROUND(AVG(pages_viewed), 1)                        AS avg_pages
FROM sessions
GROUP BY source
ORDER BY conversion_rate_pct DESC;


-- ── 3. Conversion rate by device ─────────────────────────
SELECT
    device,
    COUNT(*)                                           AS sessions,
    SUM(converted)                                     AS conversions,
    ROUND(SUM(converted) * 100.0 / COUNT(*), 1)        AS conversion_rate_pct
FROM sessions
GROUP BY device
ORDER BY conversion_rate_pct DESC;


-- ── 4. Monthly acquisition cohorts ───────────────────────
-- Which month customers first ordered, and how many re-ordered
WITH first_orders AS (
    SELECT
        customer_id,
        MIN(order_date)                                AS first_order_date,
        DATE_FORMAT(MIN(order_date), '%Y-%m')          AS cohort_month
    FROM orders
    WHERE status = 'completed'
    GROUP BY customer_id
),
all_orders AS (
    SELECT
        o.customer_id,
        fo.cohort_month,
        DATE_FORMAT(o.order_date, '%Y-%m')             AS order_month,
        PERIOD_DIFF(
            DATE_FORMAT(o.order_date,'%Y%m'),
            DATE_FORMAT(fo.first_order_date,'%Y%m')
        )                                              AS months_since_first
    FROM orders o
    JOIN first_orders fo ON o.customer_id = fo.customer_id
    WHERE o.status = 'completed'
)
SELECT
    cohort_month,
    months_since_first                                 AS month_number,
    COUNT(DISTINCT customer_id)                        AS customers
FROM all_orders
WHERE months_since_first BETWEEN 0 AND 5
GROUP BY cohort_month, months_since_first
ORDER BY cohort_month, months_since_first;


-- ── 5. Repeat purchase rate by segment ───────────────────
WITH order_counts AS (
    SELECT
        o.customer_id,
        c.segment,
        COUNT(DISTINCT o.order_id)                     AS total_orders
    FROM orders o
    JOIN customers c ON o.customer_id = c.customer_id
    WHERE o.status = 'completed'
    GROUP BY o.customer_id, c.segment
)
SELECT
    segment,
    COUNT(*)                                           AS customers,
    SUM(CASE WHEN total_orders > 1 THEN 1 ELSE 0 END) AS repeat_buyers,
    ROUND(SUM(CASE WHEN total_orders > 1 THEN 1 ELSE 0 END) * 100.0
        / COUNT(*), 1)                                 AS repeat_rate_pct,
    ROUND(AVG(total_orders), 2)                        AS avg_orders_per_customer
FROM order_counts
GROUP BY segment
ORDER BY repeat_rate_pct DESC;


-- ── 6. High-value customers (top 10%) ────────────────────
WITH customer_spend AS (
    SELECT
        o.customer_id,
        c.first_name,
        c.last_name,
        c.country,
        c.segment,
        COUNT(DISTINCT o.order_id)                     AS total_orders,
        ROUND(SUM(o.total_amount), 2)                  AS total_spend,
        ROUND(AVG(o.total_amount), 2)                  AS avg_order_value,
        MAX(o.order_date)                              AS last_order_date,
        NTILE(10) OVER (ORDER BY SUM(o.total_amount))  AS spend_decile
    FROM orders o
    JOIN customers c ON o.customer_id = c.customer_id
    WHERE o.status = 'completed'
    GROUP BY o.customer_id, c.first_name, c.last_name, c.country, c.segment
)
SELECT * FROM customer_spend
WHERE spend_decile = 10
ORDER BY total_spend DESC;
