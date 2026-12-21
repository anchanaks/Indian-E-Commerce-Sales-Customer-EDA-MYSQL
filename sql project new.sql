CREATE DATABASE ECOMMERSE;
USE ECOMMERSE;
show tables;
CREATE TABLE customers(customer_id varchar(50) primary key,customer_signup_date date,gender varchar(20),age int,age_group varchar(30),
state varchar(100),city varchar(100),pincode varchar(20),customer_segment varchar(50),preferred_acquisition_chanel varchar(100),total_orders int,last_order_average decimal(10,2),total_revenue decimal(12,2),loyality_tier varchar(50));
select*from customers;
select count(*) from customers;
USE ecommerse;
CREATE TABLE PRODUCTS (PRODUCT_ID VARCHAR(50) PRIMARY KEY,PRODUCT_NAME varchar(255)NOT NULL,
CATEGORY VARCHAR(100),SUBCATEGORY VARCHAR (100),BRAND varchar(100),PRICE DECIMAL(10,2) NOT NULL,COST DECIMAL(10,2),
discount_range VARCHAR(30),rating_average DECIMAL(3,2),rating_count INT,
    stock_quantity INT,
    product_launch_date DATE,
    product_type VARCHAR(50),
    return_rate_baseline DECIMAL(6,4)
);
USE ecommerse;

DESCRIBE products;

SELECT COUNT(*) AS total_records
FROM products;
select * from products;

CREATE TABLE orders (
    order_id VARCHAR(50) PRIMARY KEY,
    customer_id VARCHAR(50) NOT NULL,
    order_date DATE NOT NULL,
    order_time TIME NOT NULL,
    order_status VARCHAR(50),
    shipping_method VARCHAR(100),
    delivery_city VARCHAR(100),
    delivery_state VARCHAR(100),
    coupon_code VARCHAR(50),
    discount_percentage DECIMAL(5,2),
    marketing_channel VARCHAR(100),
    subtotal DECIMAL(12,2),
    shipping_fee DECIMAL(10,2),
    tax_amount DECIMAL(10,2),
    final_amount DECIMAL(12,2),
    campaign_id VARCHAR(50)
);
select * from orders;
SELECT COUNT(*) AS imported_orders
FROM orders;
select * from orders;

USE ecommerce;

CREATE TABLE order_items (
    order_item_id VARCHAR(50) PRIMARY KEY,
    order_id VARCHAR(50) NOT NULL,
    product_id VARCHAR(50) NOT NULL,
    quantity decimal(10,2),
    unit_price DECIMAL(10,2),
    discount_percentage DECIMAL(5,2),
    item_revenue DECIMAL(12,2),
    item_cost DECIMAL(12,2),
    profit DECIMAL(12,2)
);
select * from order_items;

USE ecommerce;

CREATE TABLE payments (
    payment_id VARCHAR(50) PRIMARY KEY,
    order_id VARCHAR(50) NOT NULL,
    payment_date DATE,
    payment_method VARCHAR(100),
    payment_status VARCHAR(50),
    amount_paid DECIMAL(12,2),
    transaction_fee DECIMAL(10,2),
    refund_amount DECIMAL(12,2)
);
select * from payments;
truncate payments;
USE ecommerce;


-- : How many orders have missing customer IDs?

SELECT COUNT(*)
FROM orders
WHERE customer_id IS NULL;


-- : Are there any missing customer IDs in orders?

SELECT COUNT(*) AS missing_customer_ids
FROM orders
WHERE customer_id IS NULL;

-- 1 How many total orders have been placed?

SELECT COUNT(*) AS total_orders
FROM orders;

-- 2  What is the total revenue generated from all orders?
                                                                #Overall sales performance can be evaluated using total orders and total revenue.
SELECT SUM(final_amount) AS total_revenue
FROM orders;

-- 3 What is the average order value?

SELECT ROUND(AVG(final_amount), 2) AS average_order_value
FROM orders;

-- 4  Which are the top 10 most expensive products?

SELECT
    product_id,
    product_name,
    category,
    price
FROM products
ORDER BY price DESC
LIMIT 10;

-- 5: How many orders are there under each order status?

SELECT
    order_status,
    COUNT(*) AS total_orders
FROM orders
GROUP BY order_status
ORDER BY total_orders DESC;

-- 6  Which customers have placed orders?

SELECT
    c.customer_id,
    c.city,
    c.state,
    c.customer_segment,
    o.order_id,
    o.order_date,
    o.final_amount
FROM customers c
INNER JOIN orders o
ON c.customer_id = o.customer_id;
describe customers;

#7 --  Which product categories generate the highest revenue?

SELECT
    p.category,
    ROUND(SUM(oi.item_revenue), 2) AS total_revenue
FROM products p
INNER JOIN order_items oi
ON p.product_id = oi.product_id
GROUP BY p.category
ORDER BY total_revenue DESC;
                               #Category-wise revenue analysis identifies the best-performing product categories.
#8 -- How many payment records are available?

SELECT COUNT(*) AS total_payments
FROM payments;

-- 9 What payment methods are available?

SELECT DISTINCT payment_method
FROM payments;

desc payments_correct;

#9  How can orders be classified by their amount?

SELECT
    order_id,
    final_amount,
    CASE
        WHEN final_amount < 1000 THEN 'Low Value'
        WHEN final_amount BETWEEN 1000 AND 5000 THEN 'Medium Value'
        ELSE 'High Value'
    END AS order_category
FROM orders;

#10  Who are the top 10 customers by total spending?

SELECT
    customer_id,
    ROUND(SUM(final_amount), 2) AS total_spending
FROM orders
GROUP BY customer_id
ORDER BY total_spending DESC
LIMIT 10;

# 11Who are the top 5 customers generating the highest revenue?
-- 
																	#Customer spending analysis highlights the highest revenue-generating customers.
WITH CustomerRevenue AS (
    SELECT
        customer_id,
        SUM(final_amount) AS total_revenue
    FROM orders
    GROUP BY customer_id)SELECT customer_id,
    ROUND(total_revenue, 2) AS total_revenue
FROM CustomerRevenue
ORDER BY total_revenue DESC
LIMIT 5;

#12 Which products have a price higher than the average price of all products?
-- 
SELECT
    product_id,
    product_name,
    category,
    price
FROM products
WHERE price > (SELECT AVG(price)FROM products)
ORDER BY price DESC;

#13 Which products generate the highest revenue, and what is their ranking?

SELECT
    p.product_id,
    p.product_name,
    ROUND(SUM(oi.item_revenue), 2) AS total_revenue,
    RANK() OVER (
        ORDER BY SUM(oi.item_revenue) DESC
    ) AS revenue_rank
FROM products p
INNER JOIN order_items oi
    ON p.product_id = oi.product_id
GROUP BY
    p.product_id,
    p.product_name
ORDER BY revenue_rank;

#14 How does revenue change from month to month (monthly revenue trend)?

WITH MonthlyRevenue AS (
    SELECT
        DATE_FORMAT(order_date, '%Y-%m') AS sales_month,
        SUM(final_amount) AS total_revenue
    FROM orders
    GROUP BY DATE_FORMAT(order_date, '%Y-%m')
)
SELECT
    sales_month,
    ROUND(total_revenue, 2) AS total_revenue
FROM MonthlyRevenue
ORDER BY sales_month;
      #Monthly revenue trends help identify sales fluctuations and business growth opportunities.
#15-- How are customers ranked based on total spending?

SELECT
    customer_id,
    ROUND(SUM(final_amount), 2) AS total_spending,
    RANK() OVER (
        ORDER BY SUM(final_amount) DESC
    ) AS customer_rank
FROM orders
GROUP BY customer_id
ORDER BY customer_rank;

## Key Business Insights

-- 1. Overall sales performance can be evaluated using total orders and total revenue.
-- 2. Average Order Value helps understand customer purchasing behaviour.
-- 3. Category-wise revenue analysis identifies the best-performing product categories.--
-- 4. Customer spending analysis highlights the highest revenue-generating customers.
-- 5. Order status analysis provides an overview of order completion and cancellation patterns.
-- 6. Monthly revenue trends help identify sales fluctuations and business growth opportunities.