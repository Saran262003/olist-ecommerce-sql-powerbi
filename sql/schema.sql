-- schema.sql : Olist Brazilian E-Commerce, PostgreSQL
-- Load the 9 CSVs (header row ON) after running this file.
-- Foreign keys are intentionally NOT added, so the quality checks can document orphan rows.

CREATE SCHEMA IF NOT EXISTS olist;
SET search_path = olist;

CREATE TABLE customers (
  customer_id              TEXT PRIMARY KEY,
  customer_unique_id       TEXT NOT NULL,
  customer_zip_code_prefix TEXT,
  customer_city            TEXT,
  customer_state           CHAR(2)
);

CREATE TABLE sellers (
  seller_id              TEXT PRIMARY KEY,
  seller_zip_code_prefix TEXT,
  seller_city            TEXT,
  seller_state           CHAR(2)
);

CREATE TABLE products (
  product_id                 TEXT PRIMARY KEY,
  product_category_name      TEXT,
  product_name_lenght        INT,   -- spelling matches the source CSV
  product_description_lenght INT,
  product_photos_qty         INT,
  product_weight_g           INT,
  product_length_cm          INT,
  product_height_cm          INT,
  product_width_cm           INT
);

CREATE TABLE category_translation (
  product_category_name         TEXT PRIMARY KEY,
  product_category_name_english TEXT
);

CREATE TABLE orders (
  order_id                      TEXT PRIMARY KEY,
  customer_id                   TEXT,
  order_status                  TEXT,
  order_purchase_timestamp      TIMESTAMP,
  order_approved_at             TIMESTAMP,
  order_delivered_carrier_date  TIMESTAMP,
  order_delivered_customer_date TIMESTAMP,
  order_estimated_delivery_date TIMESTAMP
);

CREATE TABLE order_items (
  order_id            TEXT,
  order_item_id       INT,
  product_id          TEXT,
  seller_id           TEXT,
  shipping_limit_date TIMESTAMP,
  price               NUMERIC(10,2),
  freight_value       NUMERIC(10,2),
  PRIMARY KEY (order_id, order_item_id)
);

CREATE TABLE order_payments (
  order_id             TEXT,
  payment_sequential   INT,
  payment_type         TEXT,
  payment_installments INT,
  payment_value        NUMERIC(10,2),
  PRIMARY KEY (order_id, payment_sequential)
);

-- review_id is NOT unique in the raw data, so there is no primary key here
CREATE TABLE order_reviews (
  review_id               TEXT,
  order_id                TEXT,
  review_score            INT,
  review_comment_title    TEXT,
  review_comment_message  TEXT,
  review_creation_date    TIMESTAMP,
  review_answer_timestamp TIMESTAMP
);
