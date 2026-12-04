
SELECT 'customers' AS tbl, COUNT(*) AS n FROM olist.customers UNION ALL
SELECT 'sellers', COUNT(*) FROM olist.sellers UNION ALL
SELECT 'products', COUNT(*) FROM olist.products UNION ALL
SELECT 'category_translation', COUNT(*) FROM olist.category_translation UNION ALL
SELECT 'orders', COUNT(*) FROM olist.orders UNION ALL
SELECT 'order_items', COUNT(*) FROM olist.order_items UNION ALL
SELECT 'order_payments', COUNT(*) FROM olist.order_payments UNION ALL
SELECT 'order_reviews', COUNT(*) FROM olist.order_reviews;


select customer_city, count(Customer_id)as customers from customers group by customer_city order by customers desc


select * from orders limit 1

select seller_id , count(*) as order_items from order_items group by seller_id order by order_items desc limit 10 