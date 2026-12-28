/*Business Questions & SQL Queries*/
/*Question 1: Monthly Sales Revenue*/
SELECT
    d.year,
    d.month,
    d.month_name,
    COUNT(DISTINCT f.order_id) AS total_orders,
    ROUND(SUM(f.price), 2) AS total_revenue
FROM fact_sales f
JOIN dim_date d
    ON f.date_key = d.date_key
WHERE f.order_status = 'delivered'
GROUP BY
    d.year,
    d.month,
    d.month_name
ORDER BY
    d.year,
    d.month;
/*Question 2:Top 10 Product Categories by Revenue*/
SELECT
    p.product_category_name AS category,
    COUNT(*) AS total_items_sold,
    ROUND(SUM(f.price), 2) AS total_revenue
FROM fact_sales f
JOIN dim_products p
    ON f.product_id = p.product_id
WHERE f.order_status = 'delivered'
GROUP BY p.product_category_name
ORDER BY total_revenue DESC
LIMIT 10;
/*Question 3: Which Brazilian regions generate the highest revenue?*/
SELECT
    c.region_name,
    COUNT(DISTINCT f.order_id) AS total_orders,
    COUNT(DISTINCT c.customer_unique_id) AS total_customers,
    ROUND(SUM(f.price), 2) AS total_revenue
FROM fact_sales f
JOIN dim_customers c
    ON f.customer_id = c.customer_id
WHERE f.order_status = 'delivered'
GROUP BY c.region_name
ORDER BY total_revenue DESC;
/*Question 4: Who are the top 10 sellers by revenue?*/
SELECT
    s.seller_id,
    s.seller_city,
    s.seller_state,
    s.region_name,
    COUNT(*) AS total_items_sold,
    COUNT(DISTINCT f.order_id) AS total_orders,
    ROUND(SUM(f.price), 2) AS total_revenue
FROM fact_sales f
JOIN dim_sellers s
    ON f.seller_id = s.seller_id
WHERE f.order_status = 'delivered'
GROUP BY
    s.seller_id,
    s.seller_city,
    s.seller_state,
    s.region_name
ORDER BY total_revenue DESC
LIMIT 10;
/*Question 5: What is the average delivery time and late delivery rate?*/
WITH delivered_orders AS (
    SELECT DISTINCT
        order_id,
        delivery_days,
        delivery_status
    FROM fact_sales
    WHERE order_status = 'delivered'
      AND delivery_days IS NOT NULL
)

SELECT
    COUNT(*) AS total_delivered_orders,

    ROUND(AVG(delivery_days), 2)
        AS avg_delivery_days,

    COUNT(*) FILTER (
        WHERE delivery_status = 'On Time'
    ) AS on_time_orders,

    COUNT(*) FILTER (
        WHERE delivery_status = 'Late'
    ) AS late_orders,

    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE delivery_status = 'Late'
        ) / NULLIF(COUNT(*), 0),
        2
    ) AS late_delivery_rate

FROM delivered_orders;