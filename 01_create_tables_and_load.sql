-- =====================================================================
-- Maven Fuzzy Factory | Week 2 | Track 1 (Data Analytics)
-- Script 01: create tables and load the cleaned CSV files
-- Dialect  : PostgreSQL (MySQL/SQL Server notes at the bottom)
-- Source   : files in ../01_Cleaned_Data
-- =====================================================================

DROP TABLE IF EXISTS order_item_refunds;
DROP TABLE IF EXISTS order_items;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS website_sessions;
DROP TABLE IF EXISTS products;

CREATE TABLE products (
    product_id     INT PRIMARY KEY,
    launched_at    TIMESTAMP NOT NULL,
    product_name   VARCHAR(100) NOT NULL
);

CREATE TABLE website_sessions (
    website_session_id  INT PRIMARY KEY,
    created_at          TIMESTAMP NOT NULL,
    user_id             INT NOT NULL,
    is_repeat_session   SMALLINT NOT NULL,
    utm_source          VARCHAR(50),
    utm_campaign        VARCHAR(50),
    utm_content         VARCHAR(50),
    device_type         VARCHAR(20) NOT NULL,
    http_referer        VARCHAR(100),
    traffic_channel     VARCHAR(50) NOT NULL,   -- derived during cleaning
    utm_source_clean    VARCHAR(50) NOT NULL,   -- utm_source with NULL -> '(none)'
    session_type        VARCHAR(10) NOT NULL,   -- New / Repeat
    session_date        DATE NOT NULL
);

CREATE TABLE orders (
    order_id            INT PRIMARY KEY,
    created_at          TIMESTAMP NOT NULL,
    website_session_id  INT NOT NULL REFERENCES website_sessions(website_session_id),
    user_id             INT NOT NULL,
    primary_product_id  INT NOT NULL REFERENCES products(product_id),
    items_purchased     INT NOT NULL,
    price_usd           NUMERIC(10,2) NOT NULL,
    cogs_usd            NUMERIC(10,2) NOT NULL,
    refunded_amount_usd NUMERIC(10,2) NOT NULL,
    gross_margin_usd    NUMERIC(10,2) NOT NULL,
    net_revenue_usd     NUMERIC(10,2) NOT NULL,
    order_month         DATE NOT NULL
);

CREATE TABLE order_items (
    order_item_id      INT PRIMARY KEY,
    created_at         TIMESTAMP NOT NULL,
    order_id           INT NOT NULL REFERENCES orders(order_id),
    product_id         INT NOT NULL REFERENCES products(product_id),
    product_name       VARCHAR(100) NOT NULL,
    is_primary_item    SMALLINT NOT NULL,
    price_usd          NUMERIC(10,2) NOT NULL,
    cogs_usd           NUMERIC(10,2) NOT NULL,
    is_refunded        SMALLINT NOT NULL,
    refund_amount_usd  NUMERIC(10,2) NOT NULL,
    refunded_at        TIMESTAMP
);

CREATE TABLE order_item_refunds (
    order_item_refund_id  INT PRIMARY KEY,
    refunded_at           TIMESTAMP NOT NULL,
    order_item_id         INT NOT NULL REFERENCES order_items(order_item_id),
    order_id              INT NOT NULL REFERENCES orders(order_id),
    refund_amount_usd     NUMERIC(10,2) NOT NULL,
    product_id            INT NOT NULL,
    product_name          VARCHAR(100) NOT NULL
);

-- Load order matters because of the foreign keys.
-- Run these from psql (adjust the folder path to where you saved the files):
\copy products           FROM '../01_Cleaned_Data/products_clean.csv'           CSV HEADER
\copy website_sessions   FROM '../01_Cleaned_Data/website_sessions_clean.csv'   CSV HEADER
\copy orders             FROM '../01_Cleaned_Data/orders_clean.csv'             CSV HEADER
\copy order_items        FROM '../01_Cleaned_Data/order_items_clean.csv'        CSV HEADER
\copy order_item_refunds FROM '../01_Cleaned_Data/order_item_refunds_clean.csv' CSV HEADER

-- Row counts expected after loading:
--   products 4 | website_sessions 472,871 | orders 32,313
--   order_items 40,025 | order_item_refunds 1,731

-- ---------------------------------------------------------------------
-- Notes for other engines
-- MySQL      : replace \copy with LOAD DATA LOCAL INFILE ... IGNORE 1 LINES;
--              DATE_TRUNC(month, x) -> DATE_FORMAT(x,'%Y-%m-01');
--              TO_CHAR(x,'YYYY-MM') -> DATE_FORMAT(x,'%Y-%m');
--              x::numeric -> CAST(x AS DECIMAL(12,2)).
-- SQL Server : use BULK INSERT or the Import Wizard;
--              DATE_TRUNC -> DATEFROMPARTS(YEAR(x),MONTH(x),1);
--              LIMIT n -> SELECT TOP n.
-- ---------------------------------------------------------------------
