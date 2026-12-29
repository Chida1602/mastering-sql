USE AdventureWorksDW2025;

-- Retrieve all rows of data from a table FactResellerSales
SELECT * FROM FactResellerSales;

-- copy the table FactResellerSales As Heap
SELECT *
INTO FactResellerSales_HP
FROM FactResellerSales;

/* ==============================================================================
   Actual vs Estimated execution plan
============================================================================== */

-- Retrieve all rows of data from a table FactResellerSales_HP
SELECT * FROM FactResellerSales_HP;


/* ==============================================================================
   HEAP VS CLUSTERED execution plan
============================================================================== */

-- Order by Primarykey for FactResellerSales (clustered)
SELECT * FROM FactResellerSales
ORDER BY SalesOrderNumber;

-- Order by Primarykey for FactResellerSales_HP (heap)
SELECT * FROM FactResellerSales_HP
ORDER BY SalesOrderNumber;

/* ==============================================================================
    NONCLUSTERED execution plan
============================================================================== */

-- Filter by CarrierTrackingNumber for FactResellerSales (clustered)
SELECT * FROM FactResellerSales
WHERE CarrierTrackingNumber='4911-403C-98';

-- Filter by CarrierTrackingNumber for FactResellerSales_HP (heap)
SELECT * FROM FactResellerSales_HP
WHERE CarrierTrackingNumber='4911-403C-98';

-- create a nonclustered Index on column CarrierTrackingNumber
CREATE NONCLUSTERED INDEX idx_FactReseller_CTA
ON FactResellerSales(CarrierTrackingNumber)

-- verify on a table FactResellerSales
SELECT * FROM FactResellerSales
WHERE CarrierTrackingNumber='4911-403C-98';

-- avoid keylookup concept
CREATE NONCLUSTERED INDEX idx_FactReseller_CTAs
ON FactResellerSales(CarrierTrackingNumber)
INCLUDE(ResellerKey) 
--now without key lookup  the column resellerkey will retrive 

/* ==============================================================================
   ROWSTORE VS COLUMNSTORE execution plan
============================================================================== */

-- Perform an join operation on rowstore clustered table
SELECT 
    p.EnglishProductName AS ProductName,
    SUM(s.SalesAmount) As TotalSales
FROM FactResellerSales AS s
JOIN DimProduct p
ON p.ProductKey=s.ProductKey
GROUP BY p.EnglishProductName


-- Perform an join operation on rowstore heap table
SELECT 
    p.EnglishProductName AS ProductName,
    SUM(s.SalesAmount) As TotalSales
FROM FactResellerSales_HP AS s
JOIN DimProduct p
ON p.ProductKey=s.ProductKey
GROUP BY p.EnglishProductName

-- create a clustered columnstore index on heap table 
CREATE CLUSTERED COLUMNSTORE INDEX idx_FactResellerSales_HP
ON FactResellerSales_HP

-- re-run an clustered columnstore table 
-- and compare the both columnstore and rowstore
SELECT 
    p.EnglishProductName AS ProductName,
    SUM(s.SalesAmount) As TotalSales
FROM FactResellerSales_HP AS s
JOIN DimProduct p
ON p.ProductKey=s.ProductKey
GROUP BY p.EnglishProductName

/* ==============================================================================
   SQL Hints
============================================================================== */
USE SalesDB;

-- In general it uses nesteed loops in execution plan
SELECT 
    o.sales,
    c.Country
FROM Sales.Orders AS o
LEFT JOIN sales.Customers AS c
ON o.CustomerID=c.CustomerID

/* Query hints */

-- MAXDOP 
SELECT *
FROM Sales.Customers
WHERE Country = 'USA'
OPTION (MAXDOP 1);

-- RECOMPILE
SELECT *
FROM Sales.Customers
WHERE Country = 'USA'
OPTION (RECOMPILE);

-- OPTIMIZE FOR
SELECT *
FROM sales.Customers
-- WHERE Country = @Country
-- OPTION (OPTIMIZE FOR (Country = 'USA'));

/* Join hints */

-- HASH JOIN
SELECT 
    o.sales,
    c.Country
FROM Sales.Orders AS o
LEFT JOIN sales.Customers AS c
ON o.CustomerID=c.CustomerID
OPTION (HASH JOIN);

-- LOOP JOIN
SELECT 
    o.sales,
    c.Country
FROM Sales.Orders AS o
LEFT JOIN sales.Customers AS c
ON o.CustomerID=c.CustomerID
OPTION (LOOP JOIN)

-- MERGE JOIN
SELECT 
    o.sales,
    c.Country
FROM Sales.Orders AS o
LEFT JOIN sales.Customers AS c
ON o.CustomerID=c.CustomerID
OPTION (MERGE JOIN)

/* TABLE Hints */

-- INDEX Hint
SELECT 
    o.sales,
    c.Country
FROM Sales.Orders AS o
LEFT JOIN sales.Customers AS c WITH (INDEX([PK_customers]))
ON o.CustomerID=c.CustomerID;

-- FORCESEEK
SELECT 
    o.sales,
    c.Country
FROM Sales.Orders AS o
LEFT JOIN sales.Customers AS c WITH (FORCESEEK)
ON o.CustomerID=c.CustomerID;

-- NOLOCK
SELECT *
FROM Sales.DBcustomers WITH (NOLOCK);