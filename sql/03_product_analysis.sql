-- =============================================================
-- 03_product_analysis.sql
-- Product performance, category revenue, margin analysis.
-- =============================================================

USE ecommerce_db;

-- ── 1. Revenue and profit by category ────────────────────
SELECT
    p.category,
    COUNT(DISTINCT oi.order_id)                        AS orders,
    SUM(oi.quantity)                                   AS units_sold,
    ROUND(SUM(oi.line_total), 2)                       AS revenue,
    ROUND(SUM(oi.quantity * p.cost_price), 2)          AS total_cost,
    ROUND(SUM(oi.line_total)
        - SUM(oi.quantity * p.cost_price), 2)          AS gross_profit,
    ROUND((SUM(oi.line_total)
        - SUM(oi.quantity * p.cost_price))
        / SUM(oi.line_total) * 100, 1)                 AS margin_pct,
    ROUND(SUM(oi.line_total) * 100.0
        / SUM(SUM(oi.line_total)) OVER(), 1)           AS revenue_share_pct
FROM order_items oi
JOIN products p    ON oi.product_id = p.product_id
JOIN orders o      ON oi.order_id   = o.order_id
WHERE o.status = 'completed'
GROUP BY p.category
ORDER BY revenue DESC;


-- ── 2. Top 10 products by revenue ────────────────────────
SELECT
    p.product_id,
    p.product_name,
    p.category,
    p.brand,
    SUM(oi.quantity)                                   AS units_sold,
    ROUND(SUM(oi.line_total), 2)                       AS revenue,
    ROUND(SUM(oi.line_total)
        - SUM(oi.quantity * p.cost_price), 2)          AS gross_profit,
    ROUND(AVG(oi.discount) * 100, 1)                   AS avg_discount_pct
FROM order_items oi
JOIN products p ON oi.product_id = p.product_id
JOIN orders   o ON oi.order_id   = o.order_id
WHERE o.status = 'completed'
GROUP BY p.product_id, p.product_name, p.category, p.brand
ORDER BY revenue DESC
LIMIT 10;


-- ── 3. Products frequently bought together ───────────────
-- (pairs appearing in same order)
SELECT
    a.product_id                           AS product_a,
    b.product_id                           AS product_b,
    pa.product_name                        AS name_a,
    pb.product_name                        AS name_b,
    COUNT(*)                               AS times_bought_together
FROM order_items a
JOIN order_items b  ON a.order_id   = b.order_id
                   AND a.product_id < b.product_id
JOIN products pa    ON a.product_id = pa.product_id
JOIN products pb    ON b.product_id = pb.product_id
GROUP BY a.product_id, b.product_id, pa.product_name, pb.product_name
ORDER BY times_bought_together DESC
LIMIT 10;


-- ── 4. Discount impact on units sold ─────────────────────
SELECT
    CASE
        WHEN discount = 0    THEN 'No Discount'
        WHEN discount <= 0.05 THEN '5%'
        WHEN discount <= 0.10 THEN '10%'
        ELSE '15%+'
    END                                    AS discount_band,
    COUNT(*)                               AS line_items,
    SUM(quantity)                          AS units_sold,
    ROUND(SUM(line_total), 2)              AS revenue,
    ROUND(AVG(quantity), 2)                AS avg_qty_per_line
FROM order_items oi
JOIN orders o ON oi.order_id = o.order_id
WHERE o.status = 'completed'
GROUP BY discount_band
ORDER BY FIELD(discount_band, 'No Discount','5%','10%','15%+');


-- ── 5. Category performance by country ───────────────────
SELECT
    c.country,
    p.category,
    ROUND(SUM(oi.line_total), 2)           AS revenue,
    COUNT(DISTINCT o.order_id)             AS orders
FROM order_items oi
JOIN orders    o  ON oi.order_id   = o.order_id
JOIN products  p  ON oi.product_id = p.product_id
JOIN customers c  ON o.customer_id = c.customer_id
WHERE o.status = 'completed'
GROUP BY c.country, p.category
ORDER BY c.country, revenue DESC;
