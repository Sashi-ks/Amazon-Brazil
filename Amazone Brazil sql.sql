-- Amazon Brazil SQL Milestone Project (MySQL 8.0+)
-- Prepared by Sashi Kumar Singh
-- Select your project database before running.

-- Q1. Find the total number of orders fulfilled by each seller state.
select * from sellers;
select * from order_items;

select sellers.seller_state,count(distinct order_items.order_id) as total_orders from
sellers join order_items
using(seller_id)
group by sellers.seller_state
order by total_orders desc;

-- Q2. For each product category, calculate the cumulative revenue generated as orders come in over time.
SELECT
    p.product_category_name AS category,
    ROUND(SUM(oi.price), 2) AS total_revenue
FROM order_items oi
JOIN orders o
    ON oi.order_id = o.order_id
JOIN products p
    ON oi.product_id = p.product_id
GROUP BY
    p.product_category_name
ORDER BY
    total_revenue DESC;
    
    
-- Q3. Which payment method do customers use the most, and what is the average order value for each payment type?
SELECT
    payment_type,
    COUNT(*) AS num_payments,
    ROUND(AVG(payment_value), 2) AS avg_order_value
FROM order_payments
GROUP BY payment_type
ORDER BY num_payments DESC;

-- Q4. Find the customer who has spent the most money across all their orders.
SELECT 
    customers.customer_unique_id,
    customers.customer_state,
    SUM(order_payments.payment_value) AS total_spent
FROM order_payments
JOIN orders
    ON order_payments.order_id = orders.order_id
JOIN customers
    ON orders.customer_id = customers.customer_id
GROUP BY customers.customer_unique_id, customers.customer_state
ORDER BY total_spent DESC
LIMIT 1;


-- Q5. Find the average review score for each product category.
SELECT products.product_category_name AS category,ROUND(AVG(order_reviews.review_score), 2) AS avg_review_score
FROM order_reviews
JOIN order_items
    ON order_reviews.order_id = order_items.order_id
JOIN products
    ON order_items.product_id = products.product_id
GROUP BY products.product_category_name
HAVING COUNT(*) >= 30
ORDER BY avg_review_score DESC;

-- Q6. Find the total number of orders placed by each customer, broken down by the state they live in.
SELECT customers.customer_state,COUNT(DISTINCT orders.order_id) AS total_orders,
COUNT(DISTINCT customers.customer_unique_id) AS distinct_customers,
ROUND(COUNT(DISTINCT orders.order_id) / COUNT(DISTINCT customers.customer_unique_id), 3) AS orders_per_customer
FROM orders
JOIN customers
    ON orders.customer_id = customers.customer_id
GROUP BY customers.customer_state
ORDER BY total_orders DESC;

-- Q7. Identify sellers who registered on the platform but have never fulfilled a single order.
SELECT sellers.seller_id
FROM sellers LEFT JOIN order_items
ON sellers.seller_id = order_items.seller_id
WHERE order_items.order_id IS NULL;

-- Q8. Find the top 5 product categories by total revenue.
SELECT products.product_category_name AS category,SUM(order_items.price) AS total_revenue
FROM order_items JOIN products
ON order_items.product_id = products.product_id
GROUP BY products.product_category_name
ORDER BY total_revenue DESC
LIMIT 5;

-- Q9. Find the median delivery time (in days) between order placement and actual delivery.
WITH delivery AS (
    SELECT DATEDIFF(orders.order_delivered_customer_date, orders.order_purchase_timestamp) AS delivery_days,
        ROW_NUMBER() OVER (ORDER BY DATEDIFF(orders.order_delivered_customer_date, orders.order_purchase_timestamp)) AS row_num,
        COUNT(*) OVER () AS total_count
    FROM orders
    WHERE orders.order_delivered_customer_date IS NOT NULL
)
SELECT AVG(delivery_days) AS median_delivery_days
FROM delivery
WHERE row_num IN (FLOOR((total_count + 1) / 2), CEIL((total_count + 1) / 2));

-- Q10. Find all products that have never been ordered.
SELECT products.product_id
FROM products LEFT JOIN order_items
ON products.product_id = order_items.product_id
WHERE order_items.order_id IS NULL;

-- Q11. Find sellers who have fulfilled more orders than the average seller on the platform.
WITH seller_orders AS (
    SELECT seller_id,COUNT(DISTINCT order_id) AS total_orders
    FROM order_items
    GROUP BY seller_id
)
SELECT seller_id, total_orders
FROM seller_orders
WHERE total_orders > (SELECT AVG(total_orders) FROM seller_orders)
ORDER BY total_orders DESC;

-- Q12. Find which Brazilian states have the highest average customer review score for orders delivered there.
SELECT customers.customer_state,ROUND(AVG(order_reviews.review_score), 2) AS avg_review_score
FROM order_reviews JOIN orders
ON order_reviews.order_id = orders.order_id
JOIN customers
ON orders.customer_id = customers.customer_id
GROUP BY customers.customer_state
HAVING COUNT(*) >= 30
ORDER BY avg_review_score DESC;

-- Q13. Identify customers who have placed orders but never left a review.
SELECT DISTINCT customers.customer_unique_id
FROM orders JOIN customers
ON orders.customer_id = customers.customer_id
LEFT JOIN order_reviews
ON orders.order_id = order_reviews.order_id
WHERE order_reviews.review_id IS NULL;

-- Q14. Find the month with the highest number of orders placed across the entire platform.
SELECT DATE_FORMAT(order_purchase_timestamp, '%Y-%m') AS order_month,COUNT(*) AS total_orders
FROM orders
GROUP BY order_month
ORDER BY total_orders DESC
LIMIT 1;
