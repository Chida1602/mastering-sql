/* ==============================================================================
   SQL Indexing
-------------------------------------------------------------------------------
   This script demonstrates various index types in SQL Server including clustered,
   non-clustered, columnstore, unique, and filtered indexes. It provides examples 
   of creating a heap table, applying different index types, and testing their 
   usage with sample queries.

   Table of Contents:
	   Index Types:
			 - Clustered and Non-Clustered Indexes
			 - Leftmost Prefix Rule Explanation
			 - Columnstore Indexes
			 - Unique Indexes
			 - Filtered Indexes
		Index Monitoring:
			 - Monitor Index Usage
			 - Monitor Missing Indexes
			 - Monitor Duplicate Indexes
			 - Update Statistics
			 - Fragmentations
=================================================================================
*/

/* ==============================================================================
   Clustered and Non-Clustered Indexes
============================================================================== */

-- Create a Heap Table as a copy of Sales.Customers 
SELECT *
INTO Sales.DBcustomers
FROM Sales.Customers;

-- Test Query: Select Data and Check the Execution Plan
SELECT *
FROM Sales.DBCustomers
WHERE CustomerID = 1;

-- Create a Clustered Index on Sales.DBCustomers using CustomerID
CREATE CLUSTERED INDEX idx_DBCustomers_CustomerID
ON Sales.DBCustomers (CustomerID);

-- Attempt to create a second Clustered Index on the same table (will fail) 
CREATE CLUSTERED INDEX idx_DBCustomers_CustomerID
ON Sales.DBCustomers (CustomerID);

-- Drop the Clustered Index 
DROP INDEX idx_DBCustomers_CustomerID
ON Sales.DBCustomers;

-- Test Query: Select Data with a Filter on LastName
SELECT *
FROM Sales.DBCustomers
WHERE LastName = 'Brown';

-- Create a Non-Clustered Index on LastName
CREATE NONCLUSTERED INDEX idx_DBCustomers_LastName
ON Sales.DBCustomers (LastName);

-- Create an additional Non-Clustered Index on FirstName
CREATE INDEX idx_DBCustomers_FirstName
ON Sales.DBCustomers (FirstName);

-- Create a Composite (Composed) Index on Country and Score 
CREATE INDEX idx_DBCustomers_CountryScore
ON Sales.DBCustomers (Country, Score);

-- Query that uses the Composite Index
SELECT *
FROM Sales.DBCustomers
WHERE Country = 'USA'
  AND Score > 500;

-- Query that likely won't use the Composite Index due to column order
SELECT *
FROM Sales.DBCustomers
WHERE Score > 500
  AND Country = 'USA';

/* ==============================================================================
   Leftmost Prefix Rule Explanation
-------------------------------------------------------------------------------
   For a composite index defined on columns (A, B, C, D), the index can be
   utilized by queries that filter on:
     - Column A only,
     - Columns A and B,
     - Columns A, B, and C.
   However, queries that filter on:
     - Column B only,
     - Columns A and C,
     - Columns A, B, and D,
   will not be able to fully utilize the index due to the leftmost prefix rule.
=================================================================================
*/

-- will use the composite index

SELECT *
FROM Sales.DBCustomers
WHERE Country = 'USA';

-- will not use the composite index as it exceeds left most prefix rule
SELECT *
FROM Sales.DBCustomers
WHERE Score > 500;

/* ==============================================================================
   Columnstore Indexes
============================================================================== */

-- Create a Clustered Columnstore Index on Sales.DBCustomers
CREATE CLUSTERED COLUMNSTORE INDEX idx_DBCustomers_CS
ON Sales.DBCustomers;
GO

-- Drop the Clustered Index 
DROP INDEX idx_DBCustomers_CustomerID
ON Sales.DBCustomers;

-- Create a Non-Clustered Columnstore Index on the FirstName column
CREATE NONCLUSTERED COLUMNSTORE INDEX idx_DBCustomers_CS_FirstName
ON Sales.DBCustomers (FirstName);
GO -- it throws error bcoz only one column store in a table 

-- Drop the Clustered Index 
DROP INDEX idx_DBCustomers_CS
ON Sales.DBCustomers;

--re Create a Non-Clustered Columnstore Index on the FirstName column
CREATE NONCLUSTERED COLUMNSTORE INDEX idx_DBCustomers_CS_FirstName
ON Sales.DBCustomers (FirstName);
GO -- it throws error bcoz only one column store in a table 

-- Switch context to AdventureWorksDW2022 for FactInternetSales examples */
USE AdventureWorksDW2025;

-- Create a Heap Table from FactInternetSales
SELECT * FROM FactInternetSales

SELECT *
INTO FactInternetSales_HP
FROM FactInternetSales;

-- Create a RowStore Table from FactInternetSales
SELECT *
INTO FactInternetSales_RS
FROM FactInternetSales;

-- Create a Clustered Index (RowStore) on FactInternetSales_RS
CREATE CLUSTERED INDEX idx_FactInternetSales_RS_PK
ON FactInternetSales_RS (SalesOrderNumber, SalesOrderLineNumber);

SELECT * FROM FactInternetSales_RS;

-- Create a Columnstore Table from FactInternetSales
SELECT *
INTO FactInternetSales_CS
FROM FactInternetSales;

-- Create a Clustered Columnstore Index on FactInternetSales_CS
CREATE CLUSTERED COLUMNSTORE INDEX idx_FactInternetSales_CS_PK
ON FactInternetSales_CS;

DROP INDEX idx_FactInternetSales_CS_PK
ON FactInternetSales_CS;

-- Create a non-Clustered Columnstore Index on FactInternetSales_CS
CREATE NONCLUSTERED COLUMNSTORE INDEX idx_FactInternetSales_CS_up
ON FactInternetSales_CS(unitPrice);

DROP INDEX idx_FactInternetSales_CS_up
ON FactInternetSales_CS;

/* ==============================================================================
   Unique Indexes
============================================================================== */

USE SalesDB;

SELECT * FROM Sales.Products;

-- Attempt to create a Unique Index on the Category column in Sales.Products.
--  Note: This may fail if duplicate values exist.

CREATE UNIQUE NONCLUSTERED INDEX idx_products_Category
ON Sales.Products(Category) ;
  
-- Create a Unique nonclustered Index on the Product column in Sales.Products
CREATE UNIQUE NONCLUSTERED INDEX idx_Products_Product
ON Sales.Products(Product)
  
-- Test Insert: Attempt to insert a duplicate value (should fail if the constraint is enforced)
INSERT INTO Sales.Products (ProductID, Product)
VALUES (106, 'Caps');

-- Drop the unique index 
DROP INDEX idx_Products_Product 
ON Sales.Products

-- Test Insert: Attempt to insert a duplicate value (should allow bcoz the unique index is dropped)
INSERT INTO Sales.Products(ProductID,Product)
Values(106,'caps')

-- create a table copy of sales.Products
SELECT *
INTO Sales.Products_Copy
FROM Sales.Products;

-- Check whether the table have any indexes
EXEC sp_helpindex 'Sales.Products_Copy';

-- Create a Unique Clustered Index on the Product column in Sales.Products
CREATE UNIQUE CLUSTERED INDEX idx_ProductsCopy_Product
ON Sales.Products_Copy(Product);

-- Test Insert: Attempt to insert a duplicate value (should fail if the constraint is enforced)
INSERT INTO Sales.Products_Copy (ProductID, Product)
VALUES (106, 'Caps');

/* ==============================================================================
   Filtered Indexes
============================================================================== */

-- Test Query: Select Customers where Country is 'USA' 
SELECT *
FROM Sales.Customers
WHERE Country = 'USA';

-- To turn On the performance statistics
SET STATISTICS TIME ON;
SET STATISTICS IO ON;
  
-- Create a Non-Clustered Filtered Index on the Country column for rows where Country = 'USA'
CREATE NONCLUSTERED INDEX idx_Customers_Country
ON Sales.Customers (Country)
WHERE Country = 'USA';

-- Test Query: Select Customers where Country is 'Germany' will be slower as there is no filtered index
SELECT *
FROM Sales.Customers
WHERE Country = 'Germany';

-- To turn off the performance statistics
SET STATISTICS TIME OFF;
SET STATISTICS IO OFF;
 
/* ==============================================================================
   Index Monitoring
-------------------------------------------------------------------------------
     - List indexes and monitor their usage.
     - Report missing and duplicate indexes.
     - Retrieve and update statistics.
     - Check index fragmentation and perform index maintenance (reorganize/rebuild).
=================================================================================
*/