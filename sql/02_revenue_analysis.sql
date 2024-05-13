-- =============================================================
-- 02_revenue_analysis.sql
-- Revenue trends, order metrics, and quarterly performance.
-- =============================================================

USE ecommerce_db;

-- ── 1. Total revenue and order summary ────────────────────
SELECT
    COUNT(DISTINCT order_id)               AS total_orders,
    COUNT(DISTINCT customer_id)            AS customers_who_ordered,
    ROUND(SUM(total_amount), 2)            AS total_revenue,
    ROUND(AVG(total_amount), 2)            AS avg_order_value,
    ROUND(MIN(total_amount), 2)            AS min_order,
    ROUND(MAX(total_amount), 2)            AS max_order
FROM orders
WHERE status = 'completed';


-- ── 2. Monthly revenue trend ──────────────────────────────
SELECT
    DATE_FORMAT(order_date, '%Y-%m')       AS month,
    COUNT(order_id)                        AS orders,
    ROUND(SUM(total_amount), 2)            AS revenue,
    ROUND(AVG(total_amount), 2)            AS avg_order_value
FROM orders
WHERE status = 'completed'
GROUP BY DATE_FORMAT(order_date, '%Y-%m')
ORDER BY month;


-- ── 3. Quarter-over-quarter revenue ───────────────────────
SELECT
    YEAR(order_date)                       AS year,
    QUARTER(order_date)                    AS quarter,
    COUNT(order_id)                        AS orders,
    ROUND(SUM(total_amount), 2)            AS revenue,
    ROUND(AVG(total_amount), 2)            AS avg_order_value
FROM orders
WHERE status = 'completed'
GROUP BY YEAR(order_date), QUARTER(order_date)
ORDER BY year, quarter;


-- ── 4. Revenue by country ─────────────────────────────────
SELECT
    c.country,
    COUNT(DISTINCT o.order_id)             AS orders,
    COUNT(DISTINCT o.customer_id)          AS customers,
    ROUND(SUM(o.total_amount), 2)          AS total_revenue,
    ROUND(AVG(o.total_amount), 2)          AS avg_order_value,
    ROUND(SUM(o.total_amount) * 100.0
        / SUM(SUM(o.total_amount)) OVER(), 1) AS revenue_share_pct
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
WHERE o.status = 'completed'
GROUP BY c.country
ORDER BY total_revenue DESC;


-- ── 5. Revenue by customer segment ───────────────────────
SELECT
    c.segment,
    COUNT(DISTINCT o.order_id)             AS orders,
    COUNT(DISTINCT o.customer_id)          AS customers,
    ROUND(SUM(o.total_amount), 2)          AS total_revenue,
    ROUND(AVG(o.total_amount), 2)          AS avg_order_value
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
WHERE o.status = 'completed'
GROUP BY c.segment
ORDER BY total_revenue DESC;


-- ── 6. Day-of-week order patterns ────────────────────────
SELECT
    DAYNAME(order_date)                    AS day_name,
    DAYOFWEEK(order_date)                  AS day_num,
    COUNT(order_id)                        AS orders,
    ROUND(SUM(total_amount), 2)            AS revenue
FROM orders
WHERE status = 'completed'
GROUP BY DAYNAME(order_date), DAYOFWEEK(order_date)
ORDER BY day_num;


-- ── 7. Order status breakdown ────────────────────────────
SELECT
    status,
    COUNT(order_id)                        AS orders,
    ROUND(SUM(total_amount), 2)            AS total_value,
    ROUND(COUNT(order_id) * 100.0
        / SUM(COUNT(order_id)) OVER(), 1)  AS pct_of_orders
FROM orders
GROUP BY status
ORDER BY orders DESC;

-- NOTE: Added WHERE status='completed' filter — was including cancelled orders
