-- PROJECT: DATA DIGGER
-- E-Commerce Store Database
-- Database: MySQL

CREATE DATABASE IF NOT EXISTS Data_Digger;
USE Data_Digger;

-- 1. CUSTOMERS TABLE

CREATE TABLE Customers (
    CustomerID INT PRIMARY KEY,
    Name VARCHAR(100),
    Email VARCHAR(100),
    Address VARCHAR(200)
);

INSERT INTO Customers VALUES
(1, 'Alice', 'alice@gmail.com', 'Surat'),
(2, 'Rahul', 'rahul@gmail.com', 'Ahmedabad'),
(3, 'Priya', 'priya@gmail.com', 'Mumbai'),
(4, 'Amit', 'amit@gmail.com', 'Vadodara'),
(5, 'Neha', 'neha@gmail.com', 'Rajkot');

-- 2. ORDERS TABLE

CREATE TABLE Orders (
    OrderID INT PRIMARY KEY,
    CustomerID INT,
    OrderDate DATE,
    TotalAmount DECIMAL(10,2),
    FOREIGN KEY (CustomerID)
    REFERENCES Customers(CustomerID)
);

INSERT INTO Orders VALUES
(101, 1, CURDATE() - INTERVAL 5 DAY, 2500),
(102, 2, CURDATE() - INTERVAL 12 DAY, 1800),
(103, 3, CURDATE() - INTERVAL 20 DAY, 4200),
(104, 1, CURDATE() - INTERVAL 35 DAY, 3200),
(105, 4, CURDATE() - INTERVAL 2 DAY, 1500),
(106, 5, CURDATE() - INTERVAL 8 DAY, 2800);

-- 3. PRODUCTS TABLE

CREATE TABLE Products (
    ProductID INT PRIMARY KEY,
    ProductName VARCHAR(100),
    Price DECIMAL(10,2),
    Stock INT
);

INSERT INTO Products VALUES
(201, 'Keyboard', 1500, 25),
(202, 'Mouse', 700, 40),
(203, 'Monitor', 12000, 15),
(204, 'Printer', 8000, 10),
(205, 'USB Cable', 300, 0),
(206, 'Laptop', 55000, 8);

-- 4. ORDER DETAILS TABLE

CREATE TABLE OrderDetails (
    OrderDetailID INT PRIMARY KEY,
    OrderID INT,
    ProductID INT,
    Quantity INT,
    SubTotal DECIMAL(10,2),
    FOREIGN KEY (OrderID)
    REFERENCES Orders(OrderID),
    FOREIGN KEY (ProductID)
    REFERENCES Products(ProductID)
);

INSERT INTO OrderDetails VALUES
(1, 101, 201, 1, 1500),
(2, 101, 202, 1, 700),
(3, 102, 202, 2, 1400),
(4, 103, 203, 1, 12000),
(5, 104, 204, 1, 8000),
(6, 105, 201, 1, 1500),
(7, 106, 206, 1, 55000),
(8, 102, 201, 1, 1500);

-- =====================================
-- CUSTOMER QUERIES
-- =====================================

-- Display all customers
SELECT * FROM Customers;

-- Update customer address
UPDATE Customers
SET Address = 'Surat, Gujarat'
WHERE CustomerID = 1;

-- Display customers named Alice
SELECT * FROM Customers
WHERE Name = 'Alice';

-- Delete customer example
-- Use a transaction so original data is restored.
START TRANSACTION;

DELETE FROM Orders
WHERE CustomerID = 5;

DELETE FROM Customers
WHERE CustomerID = 5;

ROLLBACK;

-- =====================================
-- ORDERS QUERIES
-- =====================================

-- Display all orders of a specific customer
SELECT *
FROM Orders
WHERE CustomerID = 1;

-- Update order amount
UPDATE Orders
SET TotalAmount = 2600
WHERE OrderID = 101;

-- Delete order example
START TRANSACTION;

DELETE FROM OrderDetails
WHERE OrderID = 106;

DELETE FROM Orders
WHERE OrderID = 106;

ROLLBACK;

-- Orders from the last 30 days
SELECT *
FROM Orders
WHERE OrderDate >= CURDATE() - INTERVAL 30 DAY;

-- Highest order amount
SELECT MAX(TotalAmount) AS Highest_Order
FROM Orders;

-- Lowest order amount
SELECT MIN(TotalAmount) AS Lowest_Order
FROM Orders;

-- Average order amount
SELECT AVG(TotalAmount) AS Average_Order
FROM Orders;

-- =====================================
-- PRODUCTS QUERIES
-- =====================================

-- Display products in descending price order
SELECT *
FROM Products
ORDER BY Price DESC;

-- Update product price
UPDATE Products
SET Price = 1600
WHERE ProductID = 201;

-- Products between 500 and 2000
SELECT *
FROM Products
WHERE Price BETWEEN 500 AND 2000;

-- Most expensive product
SELECT *
FROM Products
WHERE Price = (SELECT MAX(Price) FROM Products);

-- Cheapest product
SELECT *
FROM Products
WHERE Price = (SELECT MIN(Price) FROM Products);

-- Delete product if it is out of stock
DELETE FROM Products
WHERE Stock = 0
AND ProductID NOT IN (
    SELECT ProductID
    FROM OrderDetails
);

-- =====================================
-- ORDER DETAILS QUERIES
-- =====================================

-- All details for a specific order
SELECT *
FROM OrderDetails
WHERE OrderID = 101;

-- Total revenue from order details
SELECT SUM(SubTotal) AS Total_Revenue
FROM OrderDetails;

-- Top 3 most ordered products
SELECT
    p.ProductID,
    p.ProductName,
    SUM(od.Quantity) AS Total_Quantity
FROM Products p
JOIN OrderDetails od
ON p.ProductID = od.ProductID
GROUP BY p.ProductID, p.ProductName
ORDER BY Total_Quantity DESC
LIMIT 3;

-- Count how many times a product was sold
SELECT
    ProductID,
    COUNT(*) AS Times_Sold
FROM OrderDetails
WHERE ProductID = 201
GROUP BY ProductID;

-- =====================================
-- ADDITIONAL SQL ANALYSIS
-- =====================================

-- Customer order details using JOIN
SELECT
    c.Name,
    o.OrderID,
    o.OrderDate,
    o.TotalAmount
FROM Customers c
JOIN Orders o
ON c.CustomerID = o.CustomerID;

-- Product sales report
SELECT
    p.ProductName,
    SUM(od.Quantity) AS Total_Quantity,
    SUM(od.SubTotal) AS Total_Sales
FROM Products p
JOIN OrderDetails od
ON p.ProductID = od.ProductID
GROUP BY p.ProductID, p.ProductName;

-- Display customers who have placed orders
SELECT DISTINCT c.*
FROM Customers c
JOIN Orders o
ON c.CustomerID = o.CustomerID;

-- Display orders above average order value
SELECT *
FROM Orders
WHERE TotalAmount > (
    SELECT AVG(TotalAmount)
    FROM Orders
);

-- Display products with low stock
SELECT *
FROM Products
WHERE Stock < 10;

-- Final table records
SELECT * FROM Customers;
SELECT * FROM Orders;
SELECT * FROM Products;
SELECT * FROM OrderDetails;