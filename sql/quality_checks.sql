--Orphan keys

-- order_items with no matching order
SELECT COUNT(*) AS items_without_order
FROM olist.order_items oi
LEFT JOIN olist.orders o ON o.order_id = oi.order_id
WHERE o.order_id IS NULL;
--0
-- orders with no items, by status
SELECT o.order_status, COUNT(*) AS orders
FROM olist.orders o
LEFT JOIN olist.order_items oi ON oi.order_id = o.order_id
WHERE oi.order_id IS NULL
GROUP BY 1 ORDER BY 2 DESC;
"unavailable"	603
"canceled"	164
"created"	5
"invoiced"	2
"shipped"	1

-- orders whose customer is missing
SELECT COUNT(*) AS orders_without_customer
FROM olist.orders o
LEFT JOIN olist.customers c ON c.customer_id = o.customer_id
WHERE c.customer_id IS NULL;

--0
----------------------------------------------------
--nulls
SELECT
  COUNT(*) FILTER (WHERE order_approved_at IS NULL) AS null_approved,
  COUNT(*) FILTER (WHERE order_delivered_customer_date IS NULL) AS null_delivered,
  COUNT(*) FILTER (WHERE order_status = 'delivered'
                   AND order_delivered_customer_date IS NULL) AS delivered_but_no_date
FROM olist.orders;
"null_approved"	"null_delivered"	"delivered_but_no_date"
  160	               2965                	8

SELECT COUNT(*) AS products_no_category
FROM olist.products WHERE product_category_name IS NULL;