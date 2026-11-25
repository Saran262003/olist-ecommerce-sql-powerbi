----one row per order
CREATE VIEW olist.rpt_order_facts AS
SELECT o.order_id,
       c.customer_unique_id,
       c.customer_state,
       o.order_purchase_timestamp::date AS order_date,
       o.order_delivered_customer_date::date AS delivered_date,
       o.order_estimated_delivery_date::date AS estimated_date,
       o.order_delivered_customer_date::date
         - o.order_estimated_delivery_date::date AS delay_days,
       CASE WHEN o.order_delivered_customer_date::date
                 > o.order_estimated_delivery_date::date
            THEN 1 ELSE 0 END AS is_late,
       r.review_score
FROM olist.orders o
JOIN olist.customers c ON c.customer_id = o.customer_id
LEFT JOIN (SELECT DISTINCT ON (order_id) order_id, review_score
           FROM olist.order_reviews
           ORDER BY order_id, review_answer_timestamp DESC) r
       ON r.order_id = o.order_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
  AND o.order_purchase_timestamp >= '2017-01-01'
  AND o.order_purchase_timestamp <  '2018-09-01';

------------------------------------------
---one row per order item
CREATE VIEW olist.rpt_item_facts AS
SELECT oi.order_id,
       oi.order_item_id,
       o.order_purchase_timestamp::date AS order_date,
       c.customer_state,
       oi.seller_id,
       COALESCE(t.product_category_name_english,
                p.product_category_name, 'unknown') AS category,
       oi.price,
       oi.freight_value
FROM olist.order_items oi
JOIN olist.orders o    ON o.order_id = oi.order_id
JOIN olist.customers c ON c.customer_id = o.customer_id
JOIN olist.products p  ON p.product_id = oi.product_id
LEFT JOIN olist.category_translation t
       ON t.product_category_name = p.product_category_name
WHERE o.order_status NOT IN ('canceled', 'unavailable')
  AND o.order_purchase_timestamp >= '2017-01-01'
  AND o.order_purchase_timestamp <  '2018-09-01';
---------------------------------------------------------
---payments
CREATE VIEW olist.rpt_payments AS
SELECT p.order_id,
       o.order_purchase_timestamp::date AS order_date,
       p.payment_type,
       p.payment_installments,
       p.payment_value
FROM olist.order_payments p
JOIN olist.orders o ON o.order_id = p.order_id
WHERE o.order_status NOT IN ('canceled', 'unavailable')
  AND o.order_purchase_timestamp >= '2017-01-01'
  AND o.order_purchase_timestamp <  '2018-09-01'
  AND p.payment_type <> 'not_defined



  SELECT COUNT(*) AS orders, ROUND(AVG(review_score), 2) AS avg_score,
       ROUND(100.0 * SUM(is_late) / COUNT(*), 1) AS pct_late
FROM olist.rpt_order_facts;
-- orders 95,560 expected if review rows are one per order; the late rate should be about 6.7%

SELECT ROUND(SUM(price), 0) FROM olist.rpt_item_facts;
-- should equal the sum of your monthly revenue in Q1 (about 13.5 million)
