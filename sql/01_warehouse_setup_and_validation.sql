/*CREATE TABLE fact_sales*/
CREATE TABLE fact_sales AS
SELECT *
FROM read_parquet(
    'C:/Users/msi/OneDrive/Desktop/Olist_Data_Engineering/Data/curated/fact_sales.parquet'
);

SELECT COUNT(*) AS total_rows
FROM fact_sales;

SELECT *
FROM fact_sales
LIMIT 10;
/*CREATE TABLE Dim Customers*/
CREATE TABLE IF NOT EXISTS dim_customers AS
SELECT *
FROM read_parquet(
    'C:/Users/msi/OneDrive/Desktop/Olist_Data_Engineering/Data/curated/dim_customers.parquet'
);
/*CREATE TABLE Dim Products*/
CREATE OR REPLACE TABLE dim_products AS
SELECT *
FROM read_parquet(
    'C:/Users/msi/OneDrive/Desktop/Olist_Data_Engineering/Data/curated/dim_products.parquet'
);
/*CREATE TABLE Dim Sellers*/
CREATE TABLE IF NOT EXISTS dim_sellers AS
SELECT *
FROM read_parquet(
    'C:/Users/msi/OneDrive/Desktop/Olist_Data_Engineering/Data/curated/dim_sellers.parquet'
);
/*CREATE TABLE Dim Date*/
CREATE TABLE IF NOT EXISTS dim_date AS
SELECT *
FROM read_parquet(
    'C:/Users/msi/OneDrive/Desktop/Olist_Data_Engineering/Data/curated/dim_date.parquet'
);

/*Data Validation*/
SELECT 'fact_sales' AS table_name, COUNT(*) AS total_rows
FROM fact_sales
UNION ALL
SELECT 'dim_customers', COUNT(*) FROM dim_customers
UNION ALL
SELECT 'dim_products', COUNT(*) FROM dim_products
UNION ALL
SELECT 'dim_sellers', COUNT(*) FROM dim_sellers
UNION ALL
SELECT 'dim_date', COUNT(*) FROM dim_date;

SELECT COUNT(*) AS total_rows
FROM read_parquet(
    'C:/Users/msi/OneDrive/Desktop/Olist_Data_Engineering/Data/curated/dim_products.parquet'
);

SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT product_id) AS unique_products
FROM dim_products;

SELECT COUNT(*) AS unmatched_products
FROM fact_sales AS f
LEFT JOIN dim_products AS p
    ON f.product_id = p.product_id
WHERE p.product_id IS NULL;
/*فحص جميع المفاتيح*/
SELECT
    'fact_sales' AS table_name,
    COUNT(*) AS total_rows,
    COUNT(DISTINCT (order_id, order_item_id)) AS unique_keys,
    COUNT(*) FILTER (
        WHERE order_id IS NULL OR order_item_id IS NULL
    ) AS null_keys
FROM fact_sales

UNION ALL

SELECT 'dim_customers', COUNT(*),
    COUNT(DISTINCT customer_id),
    COUNT(*) - COUNT(customer_id)
FROM dim_customers

UNION ALL

SELECT 'dim_products', COUNT(*),
    COUNT(DISTINCT product_id),
    COUNT(*) - COUNT(product_id)
FROM dim_products

UNION ALL

SELECT 'dim_sellers', COUNT(*),
    COUNT(DISTINCT seller_id),
    COUNT(*) - COUNT(seller_id)
FROM dim_sellers

UNION ALL

SELECT 'dim_date', COUNT(*),
    COUNT(DISTINCT date_key),
    COUNT(*) - COUNT(date_key)
FROM dim_date;
/*إضافة Primary Keys*/
/*Dim Customers*/
ALTER TABLE dim_customers
ADD PRIMARY KEY (customer_id);
/*Dim Products*/
ALTER TABLE dim_products
ADD PRIMARY KEY (product_id);
/*Dim Sellers*/
ALTER TABLE dim_sellers
ADD PRIMARY KEY (seller_id);
/*Dim Date*/
ALTER TABLE dim_date
ADD PRIMARY KEY (date_key);
/*Fact Sales*/
ALTER TABLE fact_sales
ADD PRIMARY KEY (order_id, order_item_id);

SELECT
    table_name,
    constraint_type,
    constraint_column_names
FROM duckdb_constraints()
WHERE constraint_type = 'PRIMARY KEY'
  AND schema_name = 'main';

SELECT 'Customers' AS relationship, COUNT(*) AS unmatched_rows
FROM fact_sales f
LEFT JOIN dim_customers c ON f.customer_id = c.customer_id
WHERE c.customer_id IS NULL

UNION ALL

SELECT 'Products', COUNT(*)
FROM fact_sales f
LEFT JOIN dim_products p ON f.product_id = p.product_id
WHERE p.product_id IS NULL

UNION ALL

SELECT 'Sellers', COUNT(*)
FROM fact_sales f
LEFT JOIN dim_sellers s ON f.seller_id = s.seller_id
WHERE s.seller_id IS NULL

UNION ALL

SELECT 'Date', COUNT(*)
FROM fact_sales f
LEFT JOIN dim_date d ON f.date_key = d.date_key
WHERE d.date_key IS NULL;

DESCRIBE fact_sales;

SELECT COUNT(*) AS unmatched_dates
FROM fact_sales f
LEFT JOIN dim_date d ON f.date_key = d.date_key
WHERE d.date_key IS NULL;
/*إنشاء Fact Sales مع Foreign Keys*/
CREATE TABLE fact_sales_new (
    order_id VARCHAR NOT NULL,
    order_item_id INTEGER NOT NULL,
    product_id VARCHAR,
    seller_id VARCHAR,
    price DOUBLE,
    freight_value DOUBLE,
    total_amount DOUBLE,
    customer_id VARCHAR,
    order_status VARCHAR,
    order_purchase_timestamp TIMESTAMP,
    delivery_days BIGINT,
    delivery_status VARCHAR,
    date_key VARCHAR,

    PRIMARY KEY (order_id, order_item_id),

    FOREIGN KEY (customer_id)
        REFERENCES dim_customers(customer_id),

    FOREIGN KEY (product_id)
        REFERENCES dim_products(product_id),

    FOREIGN KEY (seller_id)
        REFERENCES dim_sellers(seller_id),

    FOREIGN KEY (date_key)
        REFERENCES dim_date(date_key)
);

INSERT INTO fact_sales_new
SELECT *
FROM fact_sales;

SELECT 'Old Table' AS table_name, COUNT(*) AS total_rows
FROM fact_sales

UNION ALL

SELECT 'New Table', COUNT(*)
FROM fact_sales_new;

SELECT 'Old minus New' AS comparison, COUNT(*) AS differences
FROM (
    SELECT * FROM fact_sales
    EXCEPT ALL
    SELECT * FROM fact_sales_new
) AS diff

UNION ALL

SELECT 'New minus Old', COUNT(*)
FROM (
    SELECT * FROM fact_sales_new
    EXCEPT ALL
    SELECT * FROM fact_sales
) AS diff;

ROLLBACK;

SHOW TABLES;

SELECT
    table_name,
    constraint_type,
    constraint_column_names,
    referenced_table
FROM duckdb_constraints()
WHERE table_name = 'fact_sales'
  AND constraint_type = 'FOREIGN KEY';
SELECT COUNT(*) AS total_rows
FROM fact_sales;

SELECT *
FROM dim_customers
LIMIT 10;

SELECT
    COUNT(*) FILTER (
        WHERE customer_city IS DISTINCT FROM "new column"
    ) AS different_cities,

    COUNT(*) FILTER (
        WHERE customer_state IS DISTINCT FROM "new column (#1)"
    ) AS different_states

FROM dim_customers;