-- =============================================================
-- 04_rfm_segmentation.sql
-- RFM (Recency, Frequency, Monetary) customer segmentation.
-- Classifies customers into actionable segments.
-- =============================================================

USE ecommerce_db;

-- ── Step 1: Raw RFM scores per customer ──────────────────
-- Reference date: 2024-01-01 (day after dataset ends)
WITH rfm_base AS (
    SELECT
        o.customer_id,
        DATEDIFF('2024-01-01', MAX(o.order_date))  AS recency_days,
        COUNT(DISTINCT o.order_id)                  AS frequency,
        ROUND(SUM(o.total_amount), 2)               AS monetary
    FROM orders o
    WHERE o.status = 'completed'
    GROUP BY o.customer_id
),

-- ── Step 2: Score each dimension 1–4 using NTILE ─────────
rfm_scores AS (
    SELECT
        customer_id,
        recency_days,
        frequency,
        monetary,
        -- Recency: lower days = better = higher score
        NTILE(4) OVER (ORDER BY recency_days DESC)  AS r_score,
        NTILE(4) OVER (ORDER BY frequency ASC)      AS f_score,
        NTILE(4) OVER (ORDER BY monetary ASC)       AS m_score
    FROM rfm_base
),

-- ── Step 3: Combine into segment label ───────────────────
rfm_labelled AS (
    SELECT
        customer_id,
        recency_days,
        frequency,
        monetary,
        r_score,
        f_score,
        m_score,
        CONCAT(r_score, f_score, m_score)           AS rfm_code,
        ROUND((r_score + f_score + m_score) / 3, 1) AS rfm_avg,
        CASE
            WHEN r_score = 4 AND f_score = 4            THEN 'Champions'
            WHEN r_score = 4 AND f_score >= 3           THEN 'Loyal Customers'
            WHEN r_score = 4 AND f_score <= 2           THEN 'Recent Customers'
            WHEN r_score = 3 AND f_score >= 3           THEN 'Potential Loyalists'
            WHEN r_score = 3 AND f_score <= 2           THEN 'Promising'
            WHEN r_score = 2 AND f_score >= 3           THEN 'At Risk'
            WHEN r_score = 2 AND f_score <= 2           THEN 'Needs Attention'
            WHEN r_score = 1 AND f_score >= 3           THEN 'Cannot Lose Them'
            ELSE 'Lost'
        END                                         AS segment
    FROM rfm_scores
)

SELECT * FROM rfm_labelled
ORDER BY rfm_avg DESC;


-- ── Segment summary ───────────────────────────────────────
WITH rfm_base AS (
    SELECT customer_id,
        DATEDIFF('2024-01-01', MAX(order_date))  AS recency_days,
        COUNT(DISTINCT order_id)                  AS frequency,
        ROUND(SUM(total_amount), 2)               AS monetary
    FROM orders WHERE status = 'completed'
    GROUP BY customer_id
),
rfm_scores AS (
    SELECT customer_id, recency_days, frequency, monetary,
        NTILE(4) OVER (ORDER BY recency_days DESC) AS r_score,
        NTILE(4) OVER (ORDER BY frequency ASC)     AS f_score,
        NTILE(4) OVER (ORDER BY monetary ASC)      AS m_score
    FROM rfm_base
),
rfm_labelled AS (
    SELECT customer_id, recency_days, frequency, monetary,
        CASE
            WHEN r_score = 4 AND f_score = 4  THEN 'Champions'
            WHEN r_score = 4 AND f_score >= 3 THEN 'Loyal Customers'
            WHEN r_score = 4 AND f_score <= 2 THEN 'Recent Customers'
            WHEN r_score = 3 AND f_score >= 3 THEN 'Potential Loyalists'
            WHEN r_score = 3 AND f_score <= 2 THEN 'Promising'
            WHEN r_score = 2 AND f_score >= 3 THEN 'At Risk'
            WHEN r_score = 2 AND f_score <= 2 THEN 'Needs Attention'
            WHEN r_score = 1 AND f_score >= 3 THEN 'Cannot Lose Them'
            ELSE 'Lost'
        END AS segment
    FROM rfm_scores
)
SELECT
    segment,
    COUNT(*)                               AS customers,
    ROUND(COUNT(*) * 100.0
        / SUM(COUNT(*)) OVER(), 1)         AS pct_of_base,
    ROUND(AVG(recency_days), 0)            AS avg_recency_days,
    ROUND(AVG(frequency), 1)               AS avg_orders,
    ROUND(AVG(monetary), 2)                AS avg_spend,
    ROUND(SUM(monetary), 2)                AS total_revenue
FROM rfm_labelled
GROUP BY segment
ORDER BY total_revenue DESC;
