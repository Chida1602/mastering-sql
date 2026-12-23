

					/* STORED PROCEDURES */


/* Task-01: For Us Customers Find the total Number of Customers 
And the Average Score */

-- step 01: Write a Query 

SELECT 
	COUNT(*) AS TotalCustomers,
	AVG(Score) AS AvgScore
FROM Sales.Customers
WHERE Country='USA';

-- Step 02: Turning the Query into a stored Procedure

GO
ALTER PROCEDURE GetCustomerSummary AS
BEGIN
	SELECT 
		COUNT(*) AS TotalCustomers,
		AVG(Score) AS AvgScore
	FROM Sales.Customers
	WHERE Country='USA';
END

-- Step 03 : Execute the Stored Procedure

EXEC GetCustomerSummary;

					/* Parameters */

-- For German Customers find the total number of customers and the average
GO
CREATE PROCEDURE GetCustomerSummaryGermany AS
BEGIN
	SELECT 
		COUNT(*) AS TotalCustomers,
		AVG(Score) AS AvgScore
	FROM Sales.Customers
	WHERE Country='Germany';
END

-- Step 03 : Execute the Stored Procedure

EXEC GetCustomerSummaryGermany; -- repetation


-- Define Stored Procedure

GO
ALTER PROCEDURE GetCustomerSummary @Country NVARCHAR(50)
AS 
BEGIN 
	SELECT 
		COUNT(*) AS TotalCustomers,
		AVG(Score) AS AvgScore
	FROM Sales.Customers
	WHERE Country= @Country
END

-- Execute the Stored Procedure using parameter

EXEC GetCustomerSummary @Country ='Germany';

EXEC GetCustomerSummary @Country ='USA';

-- Drop a stored procedure 

DROP PROCEDURE GetCustomerSummaryGermany;

-- Define Stored Procedure with default value in paramater
GO
ALTER PROCEDURE GetCustomerSummaryDefault @Country NVARCHAR(50) ='USA'
AS 
BEGIN 
	SELECT 
		COUNT(*) AS TotalCustomers,
		AVG(Score) AS AvgScore
	FROM Sales.Customers
	WHERE Country= @Country
END

-- Execute the Stored Procedure which returns default parameter 'USA'

EXEC GetCustomerSummaryDefault;

-- Execute the Stored Procedure using parameter 'Germany'

EXEC GetCustomerSummaryDefault @Country = 'Germany';

				/* Multi-Queries in stored Procedures */

-- Define Stored Procedure with multiple queries

GO
ALTER PROCEDURE GetCustomerSummarymulti @Country NVARCHAR(50) ='USA'
AS 
BEGIN 
	SELECT 
		COUNT(*) AS TotalCustomers,
		AVG(Score) AS AvgScore
	FROM Sales.Customers
	WHERE Country= @Country;

	-- find the total number of orders and Total sales
	SELECT 
		COUNT(OrderID) AS TotalOrders,
		SUM(Sales) AS TotalSales
	FROM Sales.Orders AS o
	JOIN Sales.Customers AS c
	ON c.CustomerID = o.CustomerID
	WHERE c.Country = @Country;
END

-- Execute the stored Procedure of mutli queries of country 'USA'

EXEC GetCustomerSummarymulti;

-- Execute the stored Procedure of mutli queries of country 'Germany'

EXEC GetCustomerSummarymulti @Country ='Germany';

						/* Variables */

-- Total Customers From germany : 2
-- Average Score From Germany : 425

GO
ALTER PROCEDURE GetCustomerSummaryVariables 
		@Country NVARCHAR(50) ='USA'
AS 
BEGIN 
	-- step-1: Declare the variables
	DECLARE @TotalCustomers INT, @AvgScore FLOAT;
	-- step-2: assign the values 
	SELECT 
		@TotalCustomers= COUNT(*) ,
		@AvgScore = AVG(Score)
	FROM Sales.Customers
	WHERE Country= @Country;
	-- step-3 : use Variables
	PRINT 'Total Customers From  ' + @Country + ':' + CAST(@TotalCustomers As NVARCHAR);
	PRINT 'Average Score from ' + @Country + ':' +  CAST(@AvgScore As NVARCHAR);

	-- find the total number of orders and Total sales
	SELECT 
		COUNT(OrderID) AS TotalOrders,
		SUM(Sales) AS TotalSales
	FROM Sales.Orders AS o
	JOIN Sales.Customers AS c
	ON c.CustomerID = o.CustomerID
	WHERE c.Country = @Country;
END
GO
-- Execute the stored Procedure of varibale where country is 'USA'

EXEC GetCustomerSummaryVariables;

-- Execute the stored Procedure of variable where country  is 'Germany'

EXEC GetCustomerSummaryVariables @Country ='Germany';


					/* Control Flow IF ELSE */

GO
ALTER PROCEDURE GetCustomerSummaryIfElse
		@Country NVARCHAR(50) ='USA'
AS 
BEGIN 
	-- Declare the variables
	DECLARE @TotalCustomers INT, @AvgScore FLOAT;

	--Prepare & cleanup Data
	IF EXISTS (SELECT 1 FROM  Sales.Customers WHERE 
		Score IS NULL AND Country = @Country)
	BEGIN 
		PRINT('Updating NULL Scores to 0');
		UPDATE Sales.Customers
		SET Score = 0
		WHERE Score IS NULL AND Country  = @Country;
	END

	ELSE 
	BEGIN 
		PRINT('No NuLL Scores Found')
	END;

	-- Generating reports
	SELECT 
		@TotalCustomers= COUNT(*) ,
		@AvgScore = AVG(Score)
	FROM Sales.Customers
	WHERE Country= @Country;

	PRINT 'Total Customers From ' + @Country + ':' + CAST(@TotalCustomers As NVARCHAR);
	PRINT 'Average Score from ' + @Country + ':' +  CAST(@AvgScore As NVARCHAR);

	-- find the total number of orders and Total sales
	SELECT 
		COUNT(OrderID) AS TotalOrders,
		SUM(Sales) AS TotalSales
	FROM Sales.Orders AS o
	JOIN Sales.Customers AS c
	ON c.CustomerID = o.CustomerID
	WHERE c.Country = @Country;
END
GO
-- Execute the stored Procedure of varibale where country is 'USA'

EXEC GetCustomerSummaryIfElse;

					/* Error Handling */

GO
ALTER PROCEDURE GetCustomerSummaryErrorHandling
		@Country NVARCHAR(50) ='USA'
AS 

BEGIN 
--TRY 
BEGIN TRY
	-- Declare the variables
	DECLARE @TotalCustomers INT, @AvgScore FLOAT;

	--Prepare & cleanup Data
	IF EXISTS (SELECT 1 FROM  Sales.Customers WHERE 
		Score IS NULL AND Country = @Country)
	BEGIN 
		PRINT('Updating NULL Scores to 0');
		UPDATE Sales.Customers
		SET Score = 0
		WHERE Score IS NULL AND Country  = @Country;
	END

	ELSE 
	BEGIN 
		PRINT('No NuLL Scores Found')
	END;

	-- Generating reports
	SELECT 
		@TotalCustomers= COUNT(*) ,
		@AvgScore = AVG(Score)
	FROM Sales.Customers
	WHERE Country= @Country;

	PRINT 'Total Customers From germany ' + @Country + ':' + CAST(@TotalCustomers As NVARCHAR);
	PRINT 'Average Score from ' + @Country + ':' +  CAST(@AvgScore As NVARCHAR);

	-- find the total number of orders and Total sales
	SELECT 
		COUNT(OrderID) AS TotalOrders,
		SUM(Sales) AS TotalSales,
		1/0
	FROM Sales.Orders AS o
	JOIN Sales.Customers AS c
	ON c.CustomerID = o.CustomerID
	WHERE c.Country = @Country;

END TRY 
-- catch
BEGIN CATCH 
	PRINT('An error occured');
	PRINT('Error Message: '+ ERROR_MESSAGE());
	PRINT('Error Number: '+ CAST(ERROR_NUMBER() AS NVARCHAR));
	PRINT('Error Line: '+ CAST(ERROR_LINE() AS NVARCHAR));
	PRINT('Erroe Procedure: ' + ERROR_PROCEDURE());
END CATCH
END
GO
-- Execute the stored Procedure of varibale where country is 'USA'

EXEC GetCustomerSummaryErrorHandling;

-- Execute the stored Procedure of variable where country  is 'Germany'

EXEC GetCustomerSummaryErrorHandling @Country ='Germany';

				/* styling Stored Procedures */


GO
ALTER PROCEDURE GetCustomerSummaryStyling
		@Country NVARCHAR(50) ='USA'
AS 

BEGIN 
	--TRY 
	BEGIN TRY
		-- Declare the variables
		DECLARE @TotalCustomers INT, @AvgScore FLOAT;
		-- =============================
		--Step-1: Prepare & cleanup Data
		-- =============================
		IF EXISTS (SELECT 1 FROM  Sales.Customers WHERE 
			Score IS NULL AND Country = @Country)
		BEGIN 
			PRINT('Updating NULL Scores to 0');
			UPDATE Sales.Customers
			SET Score = 0
			WHERE Score IS NULL AND Country  = @Country;
		END

		ELSE 
		BEGIN 
			PRINT('No NuLL Scores Found')
		END;

		-- ===================================
		-- step-2 : Generating Summary reports
		-- ===================================
		-- Caluclate total customers and Average score for specific country
		SELECT 
			@TotalCustomers= COUNT(*) ,
			@AvgScore = AVG(Score)
		FROM Sales.Customers
		WHERE Country= @Country;

		PRINT 'Total Customers From germany ' + @Country + ':' + CAST(@TotalCustomers As NVARCHAR);
		PRINT 'Average Score from ' + @Country + ':' +  CAST(@AvgScore As NVARCHAR);

		-- Calculate the total number of orders and Total sales for specific Country
		SELECT 
			COUNT(OrderID) AS TotalOrders,
			SUM(Sales) AS TotalSales
		FROM Sales.Orders AS o
		JOIN Sales.Customers AS c
		ON c.CustomerID = o.CustomerID
		WHERE c.Country = @Country;
	END TRY 
	-- ===============
	-- Error handling 
	-- ===============

	BEGIN CATCH 
		PRINT('An error occured');
		PRINT('Error Message: '+ ERROR_MESSAGE());
		PRINT('Error Number: '+ CAST(ERROR_NUMBER() AS NVARCHAR));
		PRINT('Error Line: '+ CAST(ERROR_LINE() AS NVARCHAR));
		PRINT('Erroe Procedure: ' + ERROR_PROCEDURE());
	END CATCH
END
GO
-- Execute the stored Procedure of varibale where country is 'USA'

EXEC GetCustomerSummaryStyling;

-- Execute the stored Procedure of variable where country  is 'Germany'

EXEC GetCustomerSummaryStyling @Country ='Germany';