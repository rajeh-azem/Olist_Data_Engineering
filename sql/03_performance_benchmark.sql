/*تجهيز بيانات المقارنة*/
COPY fact_sales
TO 'C:/Users/msi/OneDrive/Desktop/Olist_Data_Engineering/benchmark/fact_sales.csv'
(HEADER, DELIMITER ',');

/*Query Performance Testing*/
/*Test A — CSV*/
EXPLAIN ANALYZE
SELECT
    order_status,
    SUM(price) AS total_revenue
FROM read_csv_auto(
    'C:/Users/msi/OneDrive/Desktop/Olist_Data_Engineering/benchmark/fact_sales.csv'
)
GROUP BY order_status;
/*Test B — Parquet*/
EXPLAIN ANALYZE
SELECT
    order_status,
    SUM(price) AS total_revenue
FROM read_parquet(
    'C:/Users/msi/OneDrive/Desktop/Olist_Data_Engineering/Data/curated/fact_sales.parquet'
)
GROUP BY order_status;