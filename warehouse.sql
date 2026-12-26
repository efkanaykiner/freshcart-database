-- dim_date: one row per date of a delivered order
CREATE TABLE dim_date(
date_key    INTEGER PRIMARY KEY AUTOINCREMENT,
full_date   TEXT NOT NULL UNIQUE,
month_num	INTEGER NOT NULL,
quarter		TEXT NOT NULL,
year		INTEGER NOT NULL
);

INSERT INTO dim_date(full_date, month_num, quarter, year)
SELECT DISTINCT order_date, strftime('%m', order_date) AS month_num,
CASE
    WHEN CAST(strftime('%m', order_date) AS INTEGER) <= 3 THEN 'Q1'
    WHEN CAST(strftime('%m', order_date) AS INTEGER) <= 6 THEN 'Q2'
    WHEN CAST(strftime('%m', order_date) AS INTEGER) <= 9 THEN 'Q3'
    ELSE 'Q4'
END AS quarter, strftime('%Y', order_date) AS year
FROM ORDERS
WHERE status = 'Delivered'
ORDER BY order_date;

-- dim_product: copy of products with a new surrogate key
CREATE TABLE dim_product(
product_key     INTEGER PRIMARY KEY AUTOINCREMENT,
product_id      INTEGER NOT NULL UNIQUE,
product_name    TEXT NOT NULL,
category        TEXT NOT NULL
);

INSERT INTO dim_product(product_id, product_name, category)
SELECT product_id, product_name, category
FROM PRODUCTS
ORDER BY product_id;

-- fact_sales: one row per product on one delivered order
CREATE TABLE fact_sales(
order_id 		INTEGER NOT NULL,
date_key		INTEGER NOT NULL REFERENCES dim_date(date_key),
product_key 	INTEGER NOT NULL REFERENCES dim_product(product_key),
quantity 		INTEGER NOT NULL,
revenue			REAL NOT NULL,
PRIMARY KEY(order_id, product_key)
);

INSERT INTO fact_sales(order_id, date_key, product_key, quantity, revenue)
SELECT o.order_id, d.date_key, dp.product_key, ol.quantity, ol.quantity * ol.unit_price AS revenue
FROM ORDER_LINES ol
INNER JOIN ORDERS o ON ol.order_id = o.order_id
INNER JOIN dim_date d ON d.full_date = o.order_date
INNER JOIN dim_product dp ON dp.product_id = ol.product_id
WHERE o.status = 'Delivered'
ORDER BY o.order_id;

-- check: both totals must be equal
SELECT ROUND(SUM(ol.quantity * ol.unit_price), 2) AS operational_total
FROM ORDER_LINES ol
INNER JOIN ORDERS o ON ol.order_id = o.order_id
WHERE o.status = 'Delivered';

SELECT ROUND(SUM(revenue), 2) AS fact_total
FROM fact_sales;

-- A1: total revenue for each quarter and product category
SELECT d.quarter, dp.category, ROUND(SUM(f.revenue), 2) AS total_revenue
FROM fact_sales f
INNER JOIN dim_date d ON f.date_key = d.date_key
INNER JOIN dim_product dp ON f.product_key = dp.product_key
GROUP BY d.quarter, dp.category
ORDER BY d.quarter, dp.category;

-- A2: revenue of each product category in Q2 only
SELECT dp.category, ROUND(SUM(f.revenue), 2) AS total_revenue
FROM fact_sales f
INNER JOIN dim_date d ON f.date_key = d.date_key
INNER JOIN dim_product dp ON f.product_key = dp.product_key
WHERE d.quarter = 'Q2'
GROUP BY dp.category
ORDER BY total_revenue DESC;