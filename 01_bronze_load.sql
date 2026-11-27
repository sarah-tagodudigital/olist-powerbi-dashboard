-- =====================================================================
-- Projet Olist : chargement des 6 fichiers CSV avec DDL + COPY INTO
-- Version "interface web" : à lancer dans une feuille SQL de Snowflake
-- (les fichiers sont déposés dans le stage via l'interface, sans PUT)
-- =====================================================================

-- ---------------------------------------------------------------------
-- PARTIE A : à lancer EN PREMIER (sélectionne de la ligne 1 jusqu'à la fin de la partie A)
-- ---------------------------------------------------------------------

-- 1. CONTEXTE : qui je suis, quel moteur de calcul, où je range
USE ROLE ACCOUNTADMIN;
USE WAREHOUSE COMPUTE_WH;
CREATE DATABASE IF NOT EXISTS OLIST;      -- crée la base seulement si elle n'existe pas déjà
CREATE SCHEMA IF NOT EXISTS OLIST.RAW;    -- idem pour le schéma
USE DATABASE OLIST;
USE SCHEMA RAW;

-- 2. FORMAT DE FICHIER : comment Snowflake doit lire nos CSV
CREATE OR REPLACE FILE FORMAT OLIST_CSV
    TYPE = CSV
    FIELD_DELIMITER = ','                  -- les colonnes sont séparées par des virgules
    SKIP_HEADER = 1                        -- la 1re ligne = noms des colonnes, on la saute
    FIELD_OPTIONALLY_ENCLOSED_BY = '"'     -- certains textes sont entre guillemets
    EMPTY_FIELD_AS_NULL = TRUE             -- une case vide devient NULL (valeur absente)
    NULL_IF = ('')
    TIMESTAMP_FORMAT = 'YYYY-MM-DD HH24:MI:SS'
    ENCODING = 'UTF8';

-- 3. STAGE : une "salle d'attente" dans Snowflake où l'on dépose les fichiers
CREATE OR REPLACE STAGE OLIST_STAGE
    FILE_FORMAT = OLIST_CSV;

-- 4. STRUCTURE DES TABLES (DDL)
CREATE OR REPLACE TABLE ORDERS (
    order_id                       VARCHAR,
    customer_id                    VARCHAR,
    order_status                   VARCHAR,
    order_purchase_timestamp       TIMESTAMP_NTZ,
    order_approved_at              TIMESTAMP_NTZ,
    order_delivered_carrier_date   TIMESTAMP_NTZ,
    order_delivered_customer_date  TIMESTAMP_NTZ,
    order_estimated_delivery_date  TIMESTAMP_NTZ
);

CREATE OR REPLACE TABLE ORDER_ITEMS (
    order_id             VARCHAR,
    order_item_id        NUMBER,
    product_id           VARCHAR,
    seller_id            VARCHAR,
    shipping_limit_date  TIMESTAMP_NTZ,
    price                NUMBER(10,2),    -- 10 chiffres max, dont 2 après la virgule
    freight_value        NUMBER(10,2)
);

CREATE OR REPLACE TABLE PAYMENTS (
    order_id              VARCHAR,
    payment_sequential    NUMBER,
    payment_type          VARCHAR,
    payment_installments  NUMBER,
    payment_value         NUMBER(10,2)
);

CREATE OR REPLACE TABLE CUSTOMERS (
    customer_id               VARCHAR,
    customer_unique_id        VARCHAR,
    customer_zip_code_prefix  VARCHAR,    -- texte, pour garder le zéro de 09790
    customer_city             VARCHAR,
    customer_state            VARCHAR
);

CREATE OR REPLACE TABLE PRODUCTS (
    product_id                  VARCHAR,
    product_category_name       VARCHAR,
    product_name_lenght         NUMBER,   -- la faute "lenght" vient du fichier d'origine
    product_description_lenght  NUMBER,
    product_photos_qty          NUMBER,
    product_weight_g            NUMBER,
    product_length_cm           NUMBER,
    product_height_cm           NUMBER,
    product_width_cm            NUMBER
);

CREATE OR REPLACE TABLE CATEGORY_TRANSLATION (
    product_category_name          VARCHAR,
    product_category_name_english  VARCHAR
);

-- ---------------------------------------------------------------------
-- ENTRE LES DEUX : déposer les 6 fichiers CSV dans le stage OLIST_STAGE
-- via l'interface (Databases > OLIST > RAW > Stages > OLIST_STAGE > + Files)
-- ---------------------------------------------------------------------

-- ---------------------------------------------------------------------
-- PARTIE B : à lancer APRÈS avoir déposé les fichiers
-- ---------------------------------------------------------------------

USE DATABASE OLIST;
USE SCHEMA RAW;

-- Vérifier que les 6 fichiers sont bien arrivés dans le stage
LIST @OLIST_STAGE;

-- 5. COPY INTO : verser le contenu de chaque fichier dans sa table
COPY INTO ORDERS               FROM @OLIST_STAGE FILES = ('olist_orders_dataset.csv')              ON_ERROR = 'ABORT_STATEMENT';
COPY INTO ORDER_ITEMS          FROM @OLIST_STAGE FILES = ('olist_order_items_dataset.csv')         ON_ERROR = 'ABORT_STATEMENT';
COPY INTO PAYMENTS             FROM @OLIST_STAGE FILES = ('olist_order_payments_dataset.csv')      ON_ERROR = 'ABORT_STATEMENT';
COPY INTO CUSTOMERS            FROM @OLIST_STAGE FILES = ('olist_customers_dataset.csv')           ON_ERROR = 'ABORT_STATEMENT';
COPY INTO PRODUCTS             FROM @OLIST_STAGE FILES = ('olist_products_dataset.csv')            ON_ERROR = 'ABORT_STATEMENT';
COPY INTO CATEGORY_TRANSLATION FROM @OLIST_STAGE FILES = ('product_category_name_translation.csv') ON_ERROR = 'ABORT_STATEMENT';
-- ON_ERROR = 'ABORT_STATEMENT' : à la moindre erreur, on n'insère rien (comme "Do not load any data")

-- 6. CONTRÔLE : nombre de lignes par table
-- Attendu : ORDERS 99 441 | ORDER_ITEMS 112 650 | PAYMENTS 103 886
--           CUSTOMERS 99 441 | PRODUCTS 32 951 | CATEGORY_TRANSLATION 71
SELECT 'ORDERS' AS table_name, COUNT(*) AS nb_lignes FROM ORDERS
UNION ALL SELECT 'ORDER_ITEMS', COUNT(*) FROM ORDER_ITEMS
UNION ALL SELECT 'PAYMENTS', COUNT(*) FROM PAYMENTS
UNION ALL SELECT 'CUSTOMERS', COUNT(*) FROM CUSTOMERS
UNION ALL SELECT 'PRODUCTS', COUNT(*) FROM PRODUCTS
UNION ALL SELECT 'CATEGORY_TRANSLATION', COUNT(*) FROM CATEGORY_TRANSLATION;
