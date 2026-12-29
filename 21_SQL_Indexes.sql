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

-- List all indexes on a specific table
sp_helpindex 'Sales.DBCustomers'

sp_helpindex 'Sales.Customers'

SELECT * FROM sys.indexes;

SELECT * FROM sys.tables;

SELECT * FROM sys.dm_db_index_usage_stats

-- Monitor Index Usage
SELECT 
	tbl.name AS TableName,
    idx.name AS IndexName,
    idx.type_desc AS IndexType,
    idx.is_primary_key AS IsPrimaryKey,
    idx.is_unique AS IsUnique,
    idx.is_disabled AS IsDisabled,
    s.user_seeks AS UserSeeks,
    s.user_scans AS UserScans,
    s.user_lookups AS UserLookups,
    s.user_updates AS UserUpdates,
    COALESCE(s.last_user_seek, s.last_user_scan) AS LastUpdate
FROM sys.indexes idx
JOIN sys.tables tbl
    ON idx.object_id = tbl.object_id
LEFT JOIN sys.dm_db_index_usage_stats s
    ON s.object_id = idx.object_id
    AND s.index_id = idx.index_id
ORDER BY tbl.name, idx.name;

-- Test trail : we have now used the index in the sales.Products table 
-- lets now re-run the above to check the usage of the index
SELECT * FROM Sales.Products
WHERE Product='Caps';

/* ==============================================================================
   Monitor Missing Indexes
============================================================================== */

USE AdventureWorksDW2025;

SELECT
    fs.SalesOrderNumber,
    dp.EnglishProductName,
    dp.Color
FROM FactInternetSales fs
INNER JOIN DimProduct dp
ON fs.ProductKey = dp.Productkey
WHERE dp.Color = 'Black'
AND fs.OrderDatekey BETWEEN 20101229 AND 20101231

SELECT * 
FROM sys.dm_db_missing_index_details;

/* ==============================================================================
   Monitor Duplicate Indexes
============================================================================== */
USE SalesDB;

SELECT  
	tbl.name AS TableName,
	col.name AS IndexColumn,
	idx.name AS IndexName,
	idx.type_desc AS IndexType,
	COUNT(*) OVER (PARTITION BY  tbl.name , col.name ) ColumnCount
FROM sys.indexes idx
JOIN sys.tables tbl ON idx.object_id = tbl.object_id
JOIN sys.index_columns ic ON idx.object_id = ic.object_id AND idx.index_id = ic.index_id
JOIN sys.columns col ON ic.object_id = col.object_id AND ic.column_id = col.column_id
ORDER BY ColumnCount DESC;


/* ==============================================================================
   Update Statistics
============================================================================== */

SELECT 
    SCHEMA_NAME(t.schema_id) AS SchemaName,
    t.name AS TableName,
    s.name AS StatisticName,
    sp.last_updated AS LastUpdate,
    DATEDIFF(day, sp.last_updated, GETDATE()) AS LastUpdateDay,
    sp.rows AS 'Rows',
    sp.modification_counter AS ModificationsSinceLastUpdate
FROM sys.stats AS s
JOIN sys.tables AS t
    ON s.object_id = t.object_id
CROSS APPLY sys.dm_db_stats_properties(s.object_id, s.stats_id) AS sp
ORDER BY sp.modification_counter DESC;

-- Update statistics for a specific automatically created system statistic
UPDATE STATISTICS Sales.DBCustomers _WA_Sys_00000001_67DE6983;
GO

-- Update all statistics for the Sales.DBCustomers table
UPDATE STATISTICS Sales.DBCustomers;
GO

-- Update statistics for all tables in the database
EXEC sp_updatestats;
GO

/* ==============================================================================
   Fragementations
============================================================================== */

-- Retrieve index fragmentation statistics for the current database
SELECT * FROM sys.dm_db_index_physical_stats(DB_ID(), NULL, NULL, NULL, 'LIMITED') 
 
SELECT 
    tbl.name AS TableName,
    idx.name AS IndexName,
    s.avg_fragmentation_in_percent,
    s.page_count
FROM sys.dm_db_index_physical_stats(DB_ID(), NULL, NULL, NULL, 'LIMITED') AS s
INNER JOIN sys.tables tbl 
    ON s.object_id = tbl.object_id
INNER JOIN sys.indexes AS idx 
    ON idx.object_id = s.object_id
    AND idx.index_id = s.index_id
ORDER BY s.avg_fragmentation_in_percent DESC;

-- Reorganize the index (lightweight defragmentation)
ALTER INDEX idx_DBCustomers_CS_FirstName 
ON Sales.DBcustomers REORGANIZE;
GO

-- Rebuild the index (full rebuild, more resource-intensive)
ALTER INDEX idx_Customers_Country 
ON Sales.Customers REBUILD;
GO

/* ==============================================================================
   Fill factor
============================================================================== */

-- When creating an index:
CREATE NONCLUSTERED INDEX idx_DBCustomers_CS_FirstNam
ON Sales.DBcustomers(FirstName)
WITH (FILLFACTOR = 80);

-- Sales.DBcustomers
ALTER INDEX idx_Customers_Country 
ON Sales.Customers 
REBUILD WITH (FILLFACTOR = 80);

-- To check the fill factor:
SELECT
    name,
    fill_factor
FROM sys.indexes
WHERE object_id = OBJECT_ID('DBcustomers');


/* ==============================================================================
   Page Splits
============================================================================== */

-- Check page splits using sys.dm_os_performance_counters
/* This tells you how frequently page splits are 
occurring for the relevant SQL Server object.*/
SELECT
    object_name,
    counter_name,
    instance_name,
    cntr_value
FROM sys.dm_os_performance_counters
WHERE counter_name LIKE '%Page Splits%';

-- Find page splits for a particular table and index
SELECT
    OBJECT_NAME(ios.object_id) AS TableName,
    i.name AS IndexName,
    ios.leaf_allocation_count AS LeafPageSplits,
    ios.nonleaf_allocation_count AS NonLeafPageSplits
FROM sys.dm_db_index_operational_stats
(
    DB_ID(),
    OBJECT_ID('Sales.DBcustomers'),
    NULL,
    NULL
) AS ios
JOIN sys.indexes AS i
    ON ios.object_id = i.object_id
    AND ios.index_id = i.index_id;