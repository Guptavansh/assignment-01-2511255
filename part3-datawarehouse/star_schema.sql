-- ============================================================
-- Part 3 — Star Schema for Retail Data Warehouse
-- Source: retail_transactions.csv
-- ============================================================

DROP TABLE IF EXISTS fact_sales;
DROP TABLE IF EXISTS dim_product;
DROP TABLE IF EXISTS dim_store;
DROP TABLE IF EXISTS dim_date;

-- Dimension 1: dim_date
-- Stores date information broken into useful components.
-- Eliminates the need for date parsing in every query.
-- All dates from source CSV standardized to ISO format YYYY-MM-DD.

CREATE TABLE dim_date (
    date_key    INTEGER NOT NULL,
    full_date   TEXT    NOT NULL,
    day         INTEGER NOT NULL,
    month       INTEGER NOT NULL,
    month_name  TEXT    NOT NULL,
    quarter     INTEGER NOT NULL,
    year        INTEGER NOT NULL,
    PRIMARY KEY (date_key)
);

INSERT INTO dim_date VALUES
(20230115, '2023-01-15', 15, 1,  'January',   1, 2023),
(20230205, '2023-02-05',  5, 2,  'February',  1, 2023),
(20230220, '2023-02-20', 20, 2,  'February',  1, 2023),
(20230331, '2023-03-31', 31, 3,  'March',     1, 2023),
(20230521, '2023-05-21', 21, 5,  'May',       2, 2023),
(20230604, '2023-06-04',  4, 6,  'June',      2, 2023),
(20230722, '2023-07-22', 22, 7,  'July',      3, 2023),
(20230809, '2023-08-09',  9, 8,  'August',    3, 2023),
(20230815, '2023-08-15', 15, 8,  'August',    3, 2023),
(20230829, '2023-08-29', 29, 8,  'August',    3, 2023),
(20231003, '2023-10-03',  3, 10, 'October',   4, 2023),
(20231026, '2023-10-26', 26, 10, 'October',   4, 2023),
(20231118, '2023-11-18', 18, 11, 'November',  4, 2023),
(20231208, '2023-12-08',  8, 12, 'December',  4, 2023),
(20231212, '2023-12-12', 12, 12, 'December',  4, 2023);

-- Dimension 2: dim_store
-- Stores information about each retail location.

CREATE TABLE dim_store (
    store_key  INTEGER NOT NULL,
    store_name TEXT    NOT NULL,
    store_city TEXT    NOT NULL,
    PRIMARY KEY (store_key)
);

INSERT INTO dim_store VALUES
(1, 'Chennai Anna',   'Chennai'),
(2, 'Delhi South',    'Delhi'),
(3, 'Bangalore MG',   'Bangalore'),
(4, 'Pune FC Road',   'Pune'),
(5, 'Mumbai Central', 'Mumbai');

-- Dimension 3: dim_product
-- Stores product information.
-- Category casing standardized: 'electronics' and 'Groceries'
-- corrected to 'Electronics' and 'Grocery' during ETL.

CREATE TABLE dim_product (
    product_key  INTEGER NOT NULL,
    product_name TEXT    NOT NULL,
    category     TEXT    NOT NULL,
    unit_price   REAL    NOT NULL,
    PRIMARY KEY (product_key)
);

INSERT INTO dim_product VALUES
(1,  'Speaker',     'Electronics', 49262.78),
(2,  'Tablet',      'Electronics', 23226.12),
(3,  'Phone',       'Electronics', 48703.39),
(4,  'Smartwatch',  'Electronics', 58851.01),
(5,  'Laptop',      'Electronics', 42343.15),
(6,  'Headphones',  'Electronics', 39854.96),
(7,  'Jeans',       'Clothing',     2317.47),
(8,  'Jacket',      'Clothing',    30187.24),
(9,  'Saree',       'Clothing',    35451.81),
(10, 'Atta 10kg',   'Grocery',     52464.00),
(11, 'Milk 1L',     'Grocery',     43374.39),
(12, 'Pulses 1kg',  'Grocery',     31604.47),
(13, 'Biscuits',    'Grocery',     27469.99);

-- Fact Table: fact_sales
-- One row per transaction.
-- Measures: units_sold, unit_price, total_revenue.
-- Foreign keys connect to all three dimension tables.

CREATE TABLE fact_sales (
    fact_id        INTEGER NOT NULL,
    transaction_id TEXT    NOT NULL,
    date_key       INTEGER NOT NULL,
    store_key      INTEGER NOT NULL,
    product_key    INTEGER NOT NULL,
    customer_id    TEXT    NOT NULL,
    units_sold     INTEGER NOT NULL,
    unit_price     REAL    NOT NULL,
    total_revenue  REAL    NOT NULL,
    PRIMARY KEY (fact_id),
    FOREIGN KEY (date_key)    REFERENCES dim_date(date_key),
    FOREIGN KEY (store_key)   REFERENCES dim_store(store_key),
    FOREIGN KEY (product_key) REFERENCES dim_product(product_key)
);

-- 10 cleaned fact rows loaded from retail_transactions.csv
-- Dates standardized to ISO format, categories normalized

INSERT INTO fact_sales VALUES
(1,  'TXN5000', 20230829, 1, 1,  'CUST045', 3,  49262.78, 147788.34),
(2,  'TXN5001', 20231212, 1, 2,  'CUST021', 11, 23226.12, 255487.32),
(3,  'TXN5002', 20230205, 1, 3,  'CUST019', 20, 48703.39, 974067.80),
(4,  'TXN5003', 20230220, 2, 2,  'CUST007', 14, 23226.12, 325165.68),
(5,  'TXN5004', 20230115, 1, 4,  'CUST004', 10, 58851.01, 588510.10),
(6,  'TXN5005', 20230809, 3, 10, 'CUST027', 12, 52464.00, 629568.00),
(7,  'TXN5006', 20230331, 4, 4,  'CUST025', 6,  58851.01, 353106.06),
(8,  'TXN5007', 20231026, 4, 7,  'CUST041', 16,  2317.47,  37079.52),
(9,  'TXN5008', 20231208, 3, 13, 'CUST030', 9,  27469.99, 247229.91),
(10, 'TXN5009', 20230815, 3, 4,  'CUST020', 3,  58851.01, 176553.03);