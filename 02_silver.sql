-- =====================================================================
-- SILVER layer: cleaned and enriched data
-- Business rules:
--   * only delivered orders
--   * period: 2017-01-01 to 2018-08-31 (2016 and Sep-Oct 2018 are incomplete)
--   * product categories translated from Portuguese to English
-- =====================================================================

CREATE SCHEMA IF NOT EXISTS OLIST.SILVER;

-- Delivered orders within the analysis period
CREATE OR REPLACE TABLE OLIST.SILVER.ORDERS AS
SELECT
    order_id,
    customer_id,
    order_purchase_timestamp,
    DATE(order_purchase_timestamp)                AS order_date,
    DATE_TRUNC('month', order_purchase_timestamp) AS order_month
FROM OLIST.RAW.ORDERS
WHERE order_status = 'delivered'
  AND order_purchase_timestamp >= '2017-01-01'
  AND order_purchase_timestamp <  '2018-09-01';

-- Products with an English category
-- (untranslated categories keep their Portuguese name, missing ones become 'unknown')
CREATE OR REPLACE TABLE OLIST.SILVER.PRODUCTS AS
SELECT
    p.product_id,
    COALESCE(t.product_category_name_english,
             p.product_category_name,
             'unknown') AS category
FROM OLIST.RAW.PRODUCTS p
LEFT JOIN OLIST.RAW.CATEGORY_TRANSLATION t
    ON p.product_category_name = t.product_category_name;

-- Customers (zip code kept as text to preserve leading zeros)
CREATE OR REPLACE TABLE OLIST.SILVER.CUSTOMERS AS
SELECT customer_id, customer_unique_id, customer_city, customer_state
FROM OLIST.RAW.CUSTOMERS;

-- Order items belonging to the orders kept above
CREATE OR REPLACE TABLE OLIST.SILVER.ORDER_ITEMS AS
SELECT i.order_id, i.order_item_id, i.product_id, i.price, i.freight_value
FROM OLIST.RAW.ORDER_ITEMS i
INNER JOIN OLIST.SILVER.ORDERS o
    ON i.order_id = o.order_id;

-- Checks
SELECT 'ORDERS' AS table_name, COUNT(*) AS nb_rows FROM OLIST.SILVER.ORDERS          -- 96 211
UNION ALL SELECT 'PRODUCTS', COUNT(*) FROM OLIST.SILVER.PRODUCTS                      -- 32 951
UNION ALL SELECT 'CUSTOMERS', COUNT(*) FROM OLIST.SILVER.CUSTOMERS                    -- 99 441
UNION ALL SELECT 'ORDER_ITEMS', COUNT(*) FROM OLIST.SILVER.ORDER_ITEMS;               -- 109 880
