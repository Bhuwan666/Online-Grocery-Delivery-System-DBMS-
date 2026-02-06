--create database
CREATE DATABASE OnlineOrderSystem;

--use database
USE OnlineOrderSystem;

--create table City
CREATE TABLE City (
	CityID INT PRIMARY KEY,
	CityName VARCHAR(100) NOT NULL
);

--insert data in table city
INSERT INTO City (CityID, CityName) 
VALUES (1, 'London'),(2, 'Manchester');

SELECT * FROM City;

--create table Customer
CREATE TABLE Customer (
	CustomerID INT PRIMARY KEY,
	FirstName VARCHAR(50) NOT NULL,
	LastName VARCHAR(50) NOT NULL,
	Email VARCHAR(100) NOT NULL UNIQUE,
	CityID INT NOT NULL,
	FOREIGN KEY (CityID) REFERENCES City(CityID)
);

--insert data in table Customer
INSERT INTO Customer (CustomerID, FirstName, LastName, Email, CityID) 
VALUES (101, 'Bhuwan', 'Magar', 'bhuwan.magar@email.com', 1),
(102, 'Barsha', 'Tamang', 'barsha.tamang@email.com', 2);

SELECT * FROM Customer;

--create table CustomerPhone
CREATE TABLE CustomerPhone (
	CustomerID INT,
	Phone VARCHAR(20),
	PRIMARY KEY (CustomerID, Phone),
	FOREIGN KEY (CustomerID) REFERENCES Customer(CustomerID)
);

--insert data in table CustomerPhone
INSERT INTO CustomerPhone (CustomerID, Phone)
VALUES (101, '07400000001'),
(102, '07400000002');

SELECT * FROM CustomerPhone;

--create table Category
CREATE TABLE Category (
	CategoryID INT PRIMARY KEY,
	CategoryName VARCHAR(100) NOT NULL,
	CategoryDescription VARCHAR(255)
);

--insert data in table Category
INSERT INTO Category (CategoryID, CategoryName, CategoryDescription) 
VALUES (10, 'Groceries', 'Daily grocery items'),
(20, 'Beverages', 'Soft drinks and juices');

SELECT * FROM Category;


--create table Product
CREATE TABLE Product (
	ProductID INT PRIMARY KEY,
	ProductName VARCHAR(100) NOT NULL,
	ProductDescription VARCHAR(255),
	Price DECIMAL(10,2) NOT NULL,
	CategoryID INT NOT NULL,
	FOREIGN KEY (CategoryID) REFERENCES Category(CategoryID)
);

--insert data in table Product
INSERT INTO Product (ProductID, ProductName, ProductDescription, Price, CategoryID) VALUES
(1001, 'Rice 5kg', 'Basmati rice 5kg', 22.50, 10),
(1002, 'Milk 1L', 'Fresh milk', 1.50, 10);

SELECT * FROM Product;

--create table Inventory
CREATE TABLE Inventory (
	ProductID INT PRIMARY KEY,
	QuantityInStock INT NOT NULL,
	ReorderLevel INT NOT NULL,
	UnitOfMeasure VARCHAR(20) NOT NULL,
	FOREIGN KEY (ProductID) REFERENCES Product(ProductID)
);

--insert data in table Inventory
INSERT INTO Inventory (ProductID, QuantityInStock, ReorderLevel, UnitOfMeasure) VALUES
(1001, 50, 10, 'Bag'),
(1002, 120, 20, 'Bottle');

SELECT * FROM Inventory;


--create tabel Order
CREATE TABLE [Order] (
	OrderID INT PRIMARY KEY,
	OrderDate DATE NOT NULL,
	OrderStatus VARCHAR(50) NOT NULL,
	CustomerID INT NOT NULL,
	CityID INT NOT NULL,
	FOREIGN KEY (CustomerID) REFERENCES Customer(CustomerID),
	FOREIGN KEY (CityID) REFERENCES City(CityID)
);

--insert data in table Order
INSERT INTO [ORDER] (OrderID, OrderDate, OrderStatus, CustomerID, CityID)
VALUES (5001,'2026-01-10', 'Placed', 101, 1),
(5002, '2026-01-12', 'Placed', 102, 2);

SELECT * FROM [Order];

--create table OrderItem
CREATE TABLE OrderItem (
	OrderID INT,
	ProductID INT,
	Quantity INT NOT NULL,
	UnitPriceAtTime DECIMAL(10,2) NOT NULL,
	PRIMARY KEY (OrderID, ProductID),
	FOREIGN KEY (OrderID) REFERENCES [Order](OrderID),
	FOREIGN KEY (ProductID) REFERENCES Product(ProductID)
);

--insert data in table OrderItem
INSERT INTO [OrderItem] (OrderID, ProductID, Quantity, UnitPriceAtTime) 
VALUES (5001, 1001, 1, 22.50),
(5002, 1002, 2, 2.20);

SELECT * FROM [OrderItem];

--create table Payment
CREATE TABLE Payment (
	PaymentID INT PRIMARY KEY,
	OrderID INT UNIQUE,
	PaymentMethod VARCHAR(50) NOT NULL,
	PaymentStatus VARCHAR(50) NOT NULL,
	Amount DECIMAL(10,2) NOT NULL,
	PaidAt DATETIME,
	TransactionReference VARCHAR(100),
	FOREIGN KEY (OrderID) REFERENCES [Order](OrderID)
);

--insert data in table Payment
INSERT INTO Payment (PaymentID, OrderID, PaymentMethod, PaymentStatus, Amount, PaidAt, TransactionReference) 
VALUES (9001, 5001, 'Card', 'Completed', 26.90, GETDATE(), 'TXN-5001-ABC');

SELECT * FROM Payment;

--list all customers and their cities
SELECT 
	c.CustomerID,
	c.FirstName,
	c.LastName,
	ct.CityName
FROM Customer c
JOIN City ct ON c.CityID = ct.CityID;

--orders places by each customer
SELECT
	c.CustomerID,
	c.FirstName,
	c.LastName,
	o.OrderDate,
	SUM(oi.Quantity * oi.UnitPriceAtTime) AS TotalAmount
FROM Customer c
JOIN [Order] o ON c.CustomerID = o.CustomerID
JOIN OrderItem oi ON o.OrderID = oi.OrderID
GROUP BY
	c.CustomerID,
	c.FirstName,
	c.LastName,
	o.OrderID,
	o.OrderDate
ORDER BY o.OrderDate DESC;

--products and their categories
SELECT 
	p.ProductID,
	p.ProductName,
	p.Price,
	c.CategoryName
From Product p
JOIN Category c ON p.CategoryID = c.CategoryID;

--total quantity sold per product
SELECT
	p.ProductName,
	SUM(oi.Quantity) AS TotalQuantitySold
FROM OrderItem oi
JOIN Product p ON oi.ProductID = p.ProductID
GROUP BY p.ProductName
ORDER BY TotalQuantitySold DESC;

--inventory levels for each product
SELECT 
	p.ProductName,
	i.QuantityInStock,
	i.ReorderLevel
FROM Inventory i
JOIN Product p ON i.ProductID = p.ProductID;

--payment linked to orders
SELECT
	o.OrderID,
	p.PaymentMethod,
	p.PaymentStatus,
	p.Amount,
	p.PaidAt
FROM [Order] o
JOIN Payment p ON o.OrderID = p.OrderID;

--Customer Order
SELECT
	cu.CustomerID,
	cu.FirstName,
	cu.LastName,
	ci.CityName,
	Count(DISTINCT o.OrderID) AS TotalOrders,
	SUM(oi.Quantity * oi.UnitPriceAtTime) AS TotalSpent
FROM Customer cu
JOIN CITY ci 
	ON ci.CityID = cu.CityID
LEFT JOIN [ORDER] o 
	ON o.CustomerID = cu.CustomerID
LEFT JOIN OrderItem oi
	ON oi.OrderID = o.OrderID
GROUP BY 
	cu.CustomerID,
	cu.FirstName, 
	cu.LastName, 
	ci.CityName
ORDER BY TotalSpent DESC;

--best selling products 
SELECT TOP 10
	p.ProductID,
	p.ProductName,
	SUM(oi.Quantity) AS UnitsSold,
	SUM(oi.Quantity * oi.UnitpriceAtTime) AS Revenue
FROM OrderItem oi
JOIN Product p ON p.ProductID = oi.ProductID
GROUP BY p.ProductID, p.ProductName
ORDER BY Revenue DESC;

--sales by product category
SELECT
	c.CategoryName,
	SUM(oi.Quantity) AS TotalUnitsSold,
	SUM(oi.Quantity * oi.UnitPriceAtTime) AS CategoryRevenue
FROM OrderItem oi
JOIN Product p ON p.ProductID = oi.ProductID
JOIN Category c ON c.CategoryID = p.CategoryID
GROUP BY c.CategoryName
ORDER BY CategoryRevenue DESC;

--inventory stock status report
SELECT
	p.ProductID,
	p.ProductName,
	i.QuantityInStock,
	i.ReorderLevel,
	CASE
		WHEN i.QuantityInStock <= i.ReorderLevel THEN 'REORDER'
		ELSE 'OK'
	END AS StockStatus
FROM Inventory i
JOIN Product p ON p.ProductID = i.ProductID
ORDER BY StockStatus DESC, i.QuantityInStock ASC;

--PaymentStatus Report
SELECT
	o.OrderID,
	o.OrderDate,
	SUM(oi.Quantity * oi.UnitPriceAtTime) AS TotalAmount,
	CASE
		WHEN p.PaymentID is NULL THEN 'UNPAID'
		ELSE 'PAID'
	END AS PaymentStatus,
	p.PaymentMethod,
	p.PaidAt
FROM [Order] o
LEFT JOIN OrderItem oi
	ON oi.OrderID = o.OrderID
LEFT JOIN Payment p 
	ON p.OrderID = o.OrderID
GROUP BY
	o.OrderID,
	o.OrderDate,
	p.PaymentID,
	p.PaymentMethod,
	p.PaidAt
ORDER BY o.OrderDate DESC;


--orders delivered by City
SELECT
	o.OrderID,
	o.OrderDate,
	ci.CityName AS DeliveredCity,
	SUM(oi.Quantity * oi.UnitPriceAtTime) AS TotalAmount
FROM [Order] o
JOIN City ci 
	ON ci.CityID = o.CityID
JOIN OrderItem oi
	ON oi.OrderID = o.OrderID
GROUP BY 
	o.OrderID,
	o.OrderDate,
	ci.CityName
ORDER BY o.OrderDate DESC;

--create two roles
USE OnlineOrderSystem;
GO

CREATE ROLE db_readonly;
CREATE ROLE db_dataentry;
GO


-- Create logins (server level)
CREATE LOGIN ReadOnlyUser WITH PASSWORD = 'BHUWAN1234';
CREATE LOGIN DataEntryUser WITH PASSWORD = 'BHUWAN1234';
GO

--Create database users
USE OnlineOrderSystem;
GO
CREATE USER ReadOnlyUser FOR LOGIN ReadOnlyUser;
CREATE USER DataEntryUser FOR LOGIN DataEntryUser;
GO


--Read-only: SELECT on all tables
GRANT SELECT ON dbo.City TO db_readonly; 
GRANT SELECT ON dbo.Customer TO db_readonly; 
GRANT SELECT ON dbo.CustomerPhone TO db_readonly; 
GRANT SELECT ON dbo.Category TO db_readonly; 
GRANT SELECT ON dbo.Product TO db_readonly; 
GRANT SELECT ON dbo.Inventory TO db_readonly; 
GRANT SELECT ON dbo.[Order] TO db_readonly; 
GRANT SELECT ON dbo.OrderItem TO db_readonly; 
GRANT SELECT ON dbo.Payment TO db_readonly; 

--Data-entry: insert/update where appropriate
GRANT INSERT, UPDATE ON dbo.Customer TO db_dataentry;
GRANT INSERT, UPDATE ON dbo.CustomerPhone TO db_dataentry;
GRANT INSERT, UPDATE ON dbo.[Order] TO db_dataentry;
GRANT INSERT, UPDATE ON dbo.OrderItem TO db_dataentry;
GRANT INSERT, UPDATE ON dbo.Payment TO db_dataentry;

--Add users to roles
EXEC sp_addrolemember 'db_readonly', 'ReadOnlyUser';
EXEC sp_addrolemember 'db_dataentry', 'DataEntryUser';
GO
