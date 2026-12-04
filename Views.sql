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

--