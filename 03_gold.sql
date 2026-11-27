-- =====================================================================
-- GOLD layer: star schema consumed by Power BI
--   FACT_SALES  : one row = one item sold (revenue = product price, freight excluded)
--   DIM_PRODUCT : one row = one product and its category
-- =====================================================================

CREATE SCHEMA IF NOT EXISTS OLIST.GOLD;

CREATE OR REPLACE TABLE OLIST.GOLD.FACT_SALES AS
SELECT
    i.order_id,
    i.order_item_id,
    o.order_date,
    o.order_month,
    i.product_id,
    c.customer_unique_id,
    c.customer_state,
    i.price         AS revenue,
    i.freight_value
FROM OLIST.SILVER.ORDER_ITEMS i
INNER JOIN OLIST.SILVER.ORDERS o    ON i.order_id = o.order_id
INNER JOIN OLIST.SILVER.CUSTOMERS c ON o.customer_id = c.customer_id;

CREATE OR REPLACE TABLE OLIST.GOLD.DIM_PRODUCT AS
SELECT product_id, category
FROM OLIST.SILVER.PRODUCTS;

-- Control values (used to validate the Power BI DAX measures)
--   revenue          : 13 181 027.13 R$
--   orders           : 96 211
--   average basket   : 137.00 R$
--   unique customers : 93 104
SELECT
    SUM(revenue)                              AS revenue,
    COUNT(DISTINCT order_id)                  AS nb_orders,
    SUM(revenue) / COUNT(DISTINCT order_id)   AS average_basket,
    COUNT(DISTINCT customer_unique_id)        AS unique_customers
FROM OLIST.GOLD.FACT_SALES;
