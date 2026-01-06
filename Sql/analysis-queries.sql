-- Active: 1753961209078@@127.0.0.1@3306@db
CREATE DATABASE IF NOT EXISTS sales_analysis;
USE sales_analysis;

DROP TABLE IF EXISTS train;

CREATE TABLE train (
    `Row ID` INT,
    `Order ID` VARCHAR(20),
    `Order Date` DATE,
    `Ship Date` DATE,
    `Ship Mode` VARCHAR(20),
    `Customer ID` VARCHAR(20),
    `Customer Name` VARCHAR(100),
    `Segment` VARCHAR(20),
    `Country` VARCHAR(50),
    `City` VARCHAR(100),
    `State` VARCHAR(50),
    `Postal Code` VARCHAR(10),
    `Region` VARCHAR(20),
    `Product ID` VARCHAR(20),
    `Category` VARCHAR(30),
    `Sub-Category` VARCHAR(30),
    `Product Name` VARCHAR(255),
    `Sales` DECIMAL(10,4)
);

-- If LOAD DATA LOCAL INFILE fails, check:
-- SHOW VARIABLES LIKE 'secure_file_priv';
-- SHOW VARIABLES LIKE 'local_infile';
-- Also ensure your client/tool enables LOCAL INFILE.

LOAD DATA LOCAL INFILE 'C:/Users/Shaikh/OneDrive/Desktop/sales-performance-analysis/Dataset/train.csv'
INTO TABLE train
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(`Row ID`, `Order ID`, @order_date_str, @ship_date_str, `Ship Mode`, `Customer ID`, `Customer Name`, `Segment`, `Country`, `City`, `State`, `Postal Code`, `Region`, `Product ID`, `Category`, `Sub-Category`, `Product Name`, @sales_str)
SET
    `Order Date` = STR_TO_DATE(NULLIF(@order_date_str, ''), '%d/%m/%Y'),
    `Ship Date`  = STR_TO_DATE(NULLIF(@ship_date_str, ''),  '%d/%m/%Y'),
    `Sales`      = CAST(NULLIF(TRIM(TRAILING '\r' FROM @sales_str), '') AS DECIMAL(10,4));

SELECT COUNT(*) AS total_records FROM train;

SELECT * FROM train LIMIT 10;

SELECT
    MIN(`Order Date`) AS first_order,
    MAX(`Order Date`) AS last_order
FROM train;
SELECT
    SUM(CASE WHEN `Order ID` IS NULL THEN 1 ELSE 0 END) AS order_id_nulls,
    SUM(CASE WHEN `Order Date` IS NULL THEN 1 ELSE 0 END) AS order_date_nulls,
    SUM(CASE WHEN `Customer ID` IS NULL THEN 1 ELSE 0 END) AS customer_id_nulls,
    SUM(CASE WHEN Sales IS NULL THEN 1 ELSE 0 END) AS sales_nulls
FROM train;
SELECT COUNT(DISTINCT `Customer ID`) AS total_customers
FROM train;
SELECT COUNT(DISTINCT `Order ID`) AS total_orders
FROM train;
SELECT COUNT(DISTINCT `Product ID`) AS total_products
FROM train;
SELECT
    MIN(Sales) AS min_sales,
    MAX(Sales) AS max_sales,
    ROUND(AVG(Sales), 2) AS avg_sales
FROM train;
DESCRIBE train;



-- Sales by Category and Sub-Category
SELECT
    Category,
    `Sub-Category`,
    ROUND(SUM(Sales), 2) AS total_sales
FROM train
GROUP BY Category, `Sub-Category`
ORDER BY total_sales DESC;
-- Sales by Region
SELECT
    Region,
    ROUND(SUM(Sales), 2) AS total_sales
FROM train
GROUP BY Region
ORDER BY total_sales DESC;
-- Sales by State
SELECT
    State,
    ROUND(SUM(Sales), 2) AS total_sales
FROM train
GROUP BY State
ORDER BY total_sales DESC;
-- Top 10 Customers by Total Sales
SELECT
    `Customer ID`,
    `Customer Name`,
    ROUND(SUM(Sales), 2) AS total_sales
FROM train
GROUP BY `Customer ID`, `Customer Name`
ORDER BY total_sales DESC
LIMIT 10;
-- Customers with More Than 5 Orders
SELECT
    `Customer ID`,
    COUNT(DISTINCT `Order ID`) AS total_orders,
    ROUND(SUM(Sales), 2) AS total_sales
FROM train
GROUP BY `Customer ID`
HAVING total_orders > 5
ORDER BY total_sales DESC;
-- Monthly Sales Trend
SELECT
    DATE_FORMAT(`Order Date`, '%Y-%m') AS order_month,
    ROUND(SUM(Sales), 2) AS monthly_sales
FROM train
GROUP BY order_month
ORDER BY order_month;
-- Sales by Shipping Mode
SELECT
    `Ship Mode`,
    ROUND(SUM(Sales), 2) AS total_sales
FROM train
GROUP BY `Ship Mode`
ORDER BY total_sales DESC;
-- Average Order Value
SELECT
    ROUND(SUM(Sales) / COUNT(DISTINCT `Order ID`), 2) AS avg_order_value
FROM train;
-- Orders with Sales Above Average
SELECT
    `Order ID`,
    ROUND(Sales, 2) AS order_sales
FROM train
WHERE Sales > (SELECT AVG(Sales) FROM train)
ORDER BY order_sales DESC;
