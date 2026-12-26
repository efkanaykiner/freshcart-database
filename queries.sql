-- Q1
SELECT product_name, category, price
FROM PRODUCTS
WHERE price > 8
ORDER BY price DESC;

-- Q2
SELECT product_name, category, price 
FROM PRODUCTS 
WHERE product_name LIKE '%Organic%'
ORDER BY product_name;

-- Q3
SELECT o.order_id, o.order_date, c.first_name || ' ' || c.last_name AS full_name
FROM ORDERS o
JOIN CUSTOMERS c ON o.customer_id = c.customer_id
WHERE o.order_date BETWEEN '2025-03-01' AND '2025-03-31'
ORDER BY o.order_date;

-- Q4
SELECT c.customer_id, c.first_name || ' ' || c.last_name AS full_name, COUNT(o.order_id) AS order_count
FROM CUSTOMERS c
LEFT JOIN ORDERS o ON c.customer_id = o.customer_id
GROUP BY c.customer_id
ORDER BY order_count DESC;

-- Q5
SELECT p.category, SUM(ol.quantity * ol.unit_price) AS total_revenue
FROM PRODUCTS p
JOIN ORDER_LINES ol ON p.product_id = ol.product_id
JOIN ORDERS o ON o.order_id = ol.order_id
WHERE o.status = 'Delivered'
GROUP BY p.category
ORDER BY total_revenue DESC;

-- Q6
SELECT c.first_name || ' ' || c.last_name AS full_name, COUNT(o.order_id) AS order_count
FROM CUSTOMERS c
JOIN ORDERS o ON c.customer_id = o.customer_id
GROUP BY c.customer_id
HAVING COUNT(o.order_id) > 5
ORDER BY order_count DESC;

-- Q7
SELECT product_id, product_name, category
FROM PRODUCTS
WHERE product_id NOT IN (SELECT product_id FROM ORDER_LINES)
ORDER BY product_id;

-- Q8
SELECT product_id, product_name, category, price
FROM PRODUCTS
WHERE category = 'Bakery'
ORDER BY product_id;

-- Q8 (UPDATE)
UPDATE PRODUCTS
SET price = (price * 1.10)
WHERE category = 'Bakery';

SELECT product_id, product_name, category, price
FROM PRODUCTS
WHERE category = 'Bakery'
ORDER BY product_id;