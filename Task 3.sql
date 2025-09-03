-- Create Database (if using MySQL, database creation syntax is compatible)
CREATE DATABASE OnlineStore;

-- Use the database
USE OnlineStore;

-- Create Customers Table
CREATE TABLE Customers (
    CUSTOMER_ID INT PRIMARY KEY,
    NAME VARCHAR(100) NOT NULL,
    EMAIL VARCHAR(100) UNIQUE NOT NULL,
    PHONE VARCHAR(15),
    ADDRESS TEXT NOT NULL
);

-- Create Products Table
CREATE TABLE Products (
    PRODUCT_ID INT PRIMARY KEY,
    PRODUCT_NAME VARCHAR(100) NOT NULL,
    CATEGORY VARCHAR(50) NOT NULL,
    PRICE DECIMAL(10,2) NOT NULL,
    STOCK INT NOT NULL CHECK (STOCK >= 0)
);

-- Create Orders Table
CREATE TABLE Orders (
    ORDER_ID INT PRIMARY KEY,
    CUSTOMER_ID INT,
    PRODUCT_ID INT,
    QUANTITY INT NOT NULL CHECK (QUANTITY > 0),
    ORDER_DATE DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (CUSTOMER_ID) REFERENCES Customers(CUSTOMER_ID),
    FOREIGN KEY (PRODUCT_ID) REFERENCES Products(PRODUCT_ID)
);


-- Insert sample data into Customers
INSERT INTO Customers (CUSTOMER_ID, NAME, EMAIL, PHONE, ADDRESS) VALUES
(1, 'John Smith', 'john.smith@email.com', '123-456-7890', '123 Main St, City, State 12345'),
(2, 'Emma Wilson', 'emma.wilson@email.com', '234-567-8901', '456 Oak Ave, City, State 23456'),
(3, 'Michael Brown', 'michael.b@email.com', '345-678-9012', '789 Pine Rd, City, State 34567'),
(4, 'Sarah Davis', 'sarah.davis@email.com', '456-789-0123', '321 Elm St, City, State 45678'),
(5, 'James Johnson', 'james.j@email.com', '567-890-1234', '654 Maple Dr, City, State 56789');

-- Insert sample data into Products
INSERT INTO Products (PRODUCT_ID, PRODUCT_NAME, CATEGORY, PRICE, STOCK) VALUES
(1, 'Laptop Pro', 'Electronics', 999.99, 50),
(2, 'Smartphone X', 'Electronics', 699.99, 100),
(3, 'Running Shoes', 'Sports', 79.99, 200),
(4, 'Coffee Maker', 'Home Appliances', 49.99, 75),
(5, 'Wireless Headphones', 'Electronics', 129.99, 150),
(6, 'Fitness Tracker', 'Electronics', 89.99, 100),
(7, 'Gaming Console', 'Electronics', 499.99, 30),
(8, 'Yoga Mat', 'Sports', 29.99, 300),
(9, 'Blender', 'Home Appliances', 69.99, 80),
(10, 'Smart Watch', 'Electronics', 199.99, 90);

-- Insert sample data into Orders
INSERT INTO Orders (ORDER_ID, CUSTOMER_ID, PRODUCT_ID, QUANTITY, ORDER_DATE) VALUES
(1, 1, 1, 1, '2024-03-01 10:00:00'),
(2, 2, 3, 2, '2024-03-02 11:30:00'),
(3, 3, 5, 1, '2024-03-02 14:15:00'),
(4, 4, 2, 1, '2024-03-03 09:45:00'),
(5, 5, 4, 2, '2024-03-03 16:20:00'),
(6, 1, 6, 1, '2024-03-04 13:10:00'),
(7, 2, 7, 1, '2024-03-04 15:30:00'),
(8, 3, 8, 3, '2024-03-05 10:20:00'),
(9, 4, 9, 1, '2024-03-05 12:45:00'),
(10, 5, 10, 1, '2024-03-06 14:00:00');







-- Order Management Queries
-- a) Retrieve all orders placed by a specific customer
SELECT 
    o.ORDER_ID,
    c.NAME AS CUSTOMER_NAME,
    p.PRODUCT_NAME,
    p.CATEGORY,
    o.QUANTITY,
    p.PRICE AS UNIT_PRICE,
    (o.QUANTITY * p.PRICE) AS TOTAL_AMOUNT,
    o.ORDER_DATE
FROM Orders o
JOIN Customers c ON o.CUSTOMER_ID = c.CUSTOMER_ID
JOIN Products p ON o.PRODUCT_ID = p.PRODUCT_ID
WHERE c.CUSTOMER_ID = 1  -- Change this ID to query different customers
ORDER BY o.ORDER_DATE DESC;

-- b) Find products that are out of stock or low stock (less than 10 units)
SELECT 
    PRODUCT_ID,
    PRODUCT_NAME,
    CATEGORY,
    STOCK,
    CASE 
        WHEN STOCK = 0 THEN 'Out of Stock'
        WHEN STOCK < 10 THEN 'Low Stock'
        ELSE 'In Stock'
    END AS STOCK_STATUS
FROM Products
WHERE STOCK < 10
ORDER BY STOCK;

-- c) Calculate the total revenue generated per product
SELECT 
    p.PRODUCT_ID,
    p.PRODUCT_NAME,
    p.CATEGORY,
    SUM(o.QUANTITY) AS TOTAL_UNITS_SOLD,
    p.PRICE AS UNIT_PRICE,
    ROUND(SUM(o.QUANTITY * p.PRICE), 2) AS TOTAL_REVENUE
FROM Products p
LEFT JOIN Orders o ON p.PRODUCT_ID = o.PRODUCT_ID
GROUP BY p.PRODUCT_ID, p.PRODUCT_NAME, p.CATEGORY, p.PRICE
ORDER BY TOTAL_REVENUE DESC;

-- d) Retrieve the top 5 customers by total purchase amount
SELECT 
    c.CUSTOMER_ID,
    c.NAME,
    COUNT(DISTINCT o.ORDER_ID) AS NUMBER_OF_ORDERS,
    SUM(o.QUANTITY) AS TOTAL_ITEMS_PURCHASED,
    ROUND(SUM(o.QUANTITY * p.PRICE), 2) AS TOTAL_PURCHASE_AMOUNT
FROM Customers c
JOIN Orders o ON c.CUSTOMER_ID = o.CUSTOMER_ID
JOIN Products p ON o.PRODUCT_ID = p.PRODUCT_ID
GROUP BY c.CUSTOMER_ID, c.NAME
ORDER BY TOTAL_PURCHASE_AMOUNT DESC
LIMIT 5;




-- e) Find customers who placed orders in at least two different product categories
SELECT 
    c.CUSTOMER_ID,
    c.NAME,
    COUNT(DISTINCT p.CATEGORY) AS NUMBER_OF_CATEGORIES,
    GROUP_CONCAT(DISTINCT p.CATEGORY) AS CATEGORIES_PURCHASED
FROM Customers c
JOIN Orders o ON c.CUSTOMER_ID = o.CUSTOMER_ID
JOIN Products p ON o.PRODUCT_ID = p.PRODUCT_ID
GROUP BY c.CUSTOMER_ID, c.NAME
HAVING COUNT(DISTINCT p.CATEGORY) >= 2
ORDER BY NUMBER_OF_CATEGORIES DESC, c.NAME;


-- Analytics Queries

-- a) Find the month with the highest total sales
SELECT 
    DATE_FORMAT(ORDER_DATE, '%Y-%m') AS MONTH,
    COUNT(DISTINCT ORDER_ID) AS TOTAL_ORDERS,
    SUM(QUANTITY) AS TOTAL_ITEMS_SOLD,
    ROUND(SUM(QUANTITY * p.PRICE), 2) AS TOTAL_REVENUE
FROM Orders o
JOIN Products p ON o.PRODUCT_ID = p.PRODUCT_ID
GROUP BY DATE_FORMAT(ORDER_DATE, '%Y-%m')
ORDER BY TOTAL_REVENUE DESC
LIMIT 1;

-- b) Identify products with no orders in the last 6 months
SELECT 
    p.PRODUCT_ID,
    p.PRODUCT_NAME,
    p.CATEGORY,
    p.PRICE,
    p.STOCK,
    MAX(o.ORDER_DATE) AS LAST_ORDER_DATE
FROM Products p
LEFT JOIN Orders o ON p.PRODUCT_ID = o.PRODUCT_ID
GROUP BY p.PRODUCT_ID, p.PRODUCT_NAME, p.CATEGORY, p.PRICE, p.STOCK
HAVING MAX(o.ORDER_DATE) IS NULL OR MAX(o.ORDER_DATE) < DATE_SUB(CURDATE(), INTERVAL 6 MONTH)
ORDER BY LAST_ORDER_DATE;

-- c) Retrieve customers who have never placed an order
SELECT 
    c.CUSTOMER_ID,
    c.NAME,
    c.EMAIL,
    c.PHONE
FROM Customers c
LEFT JOIN Orders o ON c.CUSTOMER_ID = o.CUSTOMER_ID
WHERE o.ORDER_ID IS NULL;

-- d) Calculate the average order value across all orders
SELECT 
    COUNT(DISTINCT ORDER_ID) AS TOTAL_ORDERS,
    ROUND(AVG(ORDER_TOTAL), 2) AS AVERAGE_ORDER_VALUE
FROM (
    SELECT 
        ORDER_ID,
        SUM(QUANTITY * PRICE) AS ORDER_TOTAL
    FROM Orders o
    JOIN Products p ON o.PRODUCT_ID = p.PRODUCT_ID
    GROUP BY ORDER_ID
) AS order_totals;