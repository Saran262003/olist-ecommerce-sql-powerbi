----Monthly revenue and MoM growth

WITH clean_orders AS (
  SELECT o.*
  FROM olist.orders o
  WHERE o.order_status NOT IN ('canceled', 'unavailable')
    AND o.order_purchase_timestamp >= '2017-01-01'
    AND o.order_purchase_timestamp <  '2018-09-01'
    AND EXISTS (SELECT 1 FROM olist.order_items oi WHERE oi.order_id = o.order_id)
),
monthly AS (
  SELECT date_trunc('month', o.order_purchase_timestamp)::date AS month,
         SUM(oi.price) AS revenue
  FROM clean_orders o
  JOIN olist.order_items oi ON oi.order_id = o.order_id
  GROUP BY 1
) 
SELECT month,
       ROUND(revenue, 0) AS revenue,
       ROUND(LAG(revenue) OVER (ORDER BY month), 0) AS prev_revenue,
       ROUND(100.0 * (revenue - LAG(revenue) OVER (ORDER BY month))
             / NULLIF(LAG(revenue) OVER (ORDER BY month), 0), 1) AS mom_pct
FROM monthly
ORDER BY month;

----------------------------------------------

WITH people AS (
  SELECT c.customer_unique_id,
         COUNT(DISTINCT o.order_id) AS n_orders
  FROM olist.orders o
  JOIN olist.customers c   ON c.customer_id = o.customer_id
  JOIN olist.order_items oi ON oi.order_id = o.order_id
  WHERE o.order_status NOT IN ('canceled', 'unavailable')
    AND o.order_purchase_timestamp >= '2017-01-01'
    AND o.order_purchase_timestamp <  '2018-09-01'
  GROUP BY 1
)
SELECT COUNT(*) AS customers,
       SUM(CASE WHEN n_orders > 1 THEN 1 ELSE 0 END) AS repeat_customers,
       ROUND(100.0 * AVG(CASE WHEN n_orders > 1 THEN 1.0 ELSE 0 END), 2) AS repeat_rate_pct
FROM people;