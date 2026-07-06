-- ============================================================
-- DecodeLabs Data Analytics Internship — Project 3
-- SQL Data Analysis
-- Analyst: Vediti Kapale
-- Dataset: orders (1,200 rows, cleaned in Project 1)
-- ============================================================


CREATE DATABASE decodelabs_project3;
USE decodelabs_project3;

CREATE TABLE orders (
    OrderID VARCHAR(20),
    OrderDate VARCHAR(20),   -- load as text first
    CustomerID VARCHAR(20),
    Product VARCHAR(50),
    Quantity INT,
    UnitPrice DECIMAL(10,2),
    ShippingAddress VARCHAR(150),
    PaymentMethod VARCHAR(30),
    OrderStatus VARCHAR(30),
    TrackingNumber VARCHAR(30),
    ItemsInCart INT,
    CouponCode VARCHAR(20),
    ReferralSource VARCHAR(30),
    TotalPrice DECIMAL(10,2)
);

SHOW VARIABLES LIKE 'secure_file_priv';

LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/cleaned_orders_dataset.csv'
INTO TABLE orders
FIELDS TERMINATED BY ','
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

-- Q1: List delivered orders, highest value first (SELECT + WHERE + ORDER BY)
SELECT OrderID, Product, Quantity, TotalPrice, OrderStatus
FROM orders
WHERE OrderStatus = 'Delivered'
ORDER BY TotalPrice DESC
LIMIT 10;


-- Q2: Total revenue, order count, and average order value per product
-- (GROUP BY + SUM + COUNT + AVG)
SELECT Product,
       COUNT(*) AS TotalOrders,
       SUM(TotalPrice) AS TotalRevenue,
       ROUND(AVG(TotalPrice), 2) AS AvgOrderValue
FROM orders
GROUP BY Product
ORDER BY TotalRevenue DESC;


-- Q3: Order count by status (GROUP BY + COUNT)
SELECT OrderStatus, COUNT(*) AS OrderCount
FROM orders
GROUP BY OrderStatus
ORDER BY OrderCount DESC;


-- Q4: High value orders above ₹2,000 (WHERE + ORDER BY)
SELECT OrderID, Product, Quantity, UnitPrice, TotalPrice, Date
FROM orders
WHERE TotalPrice > 2000
ORDER BY TotalPrice DESC;


-- Q5: Revenue breakdown by payment method (GROUP BY + SUM + AVG)
SELECT PaymentMethod,
       COUNT(*) AS NumOrders,
       SUM(TotalPrice) AS TotalRevenue,
       ROUND(AVG(TotalPrice), 2) AS AvgOrderValue
FROM orders
GROUP BY PaymentMethod
ORDER BY TotalRevenue DESC;


-- Q6: Order count by referral source (GROUP BY + COUNT)
SELECT ReferralSource, COUNT(*) AS Orders
FROM orders
GROUP BY ReferralSource
ORDER BY Orders DESC;


-- Q7: Coupon usage frequency and its effect on order value
SELECT CouponCode,
       COUNT(*) AS TimesUsed,
       ROUND(AVG(TotalPrice), 2) AS AvgOrderValue
FROM orders
GROUP BY CouponCode
ORDER BY TimesUsed DESC;


-- Q8: Monthly revenue trend (GROUP BY on derived month)
SELECT strftime('%Y-%m', Date) AS Month,
       COUNT(*) AS Orders,
       SUM(TotalPrice) AS Revenue
FROM orders
GROUP BY Month
ORDER BY Month;


-- Q9: Products with cancellation rate above 18% (GROUP BY + HAVING)
SELECT Product,
       SUM(CASE WHEN OrderStatus = 'Cancelled' THEN 1 ELSE 0 END) AS Cancelled,
       COUNT(*) AS TotalOrders,
       ROUND(100.0 * SUM(CASE WHEN OrderStatus = 'Cancelled' THEN 1 ELSE 0 END)
             / COUNT(*), 1) AS CancelRate
FROM orders
GROUP BY Product
HAVING CancelRate > 18
ORDER BY CancelRate DESC;


-- Q10: Bulk orders — quantity at maximum (5 units) (WHERE filter)
SELECT OrderID, Product, Quantity, UnitPrice, TotalPrice, CustomerID
FROM orders
WHERE Quantity = 5
ORDER BY TotalPrice DESC
LIMIT 10;