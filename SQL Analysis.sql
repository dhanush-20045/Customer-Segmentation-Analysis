---1) Creating database for the project

CREATE DATABASE EcommerceCustomerAnalytics;

----2) Check ROw count after importing the dataset

SELECT Count(*) as Row_count_2009_2010
FROM [EcommerceCustomerAnalytics].[dbo].[Year 2009 - 2010];

SELECT COUNT(*) as Row_count_2010_2011
FROM [EcommerceCustomerAnalytics].dbo.[Year 2010 - 2011];

----3) Combining two tables and converting the data types

SELECT Invoice,
	   StockCode,
	   Description,
	   Quantity,
       COALESCE(
					TRY_CONVERT(datetime2,InvoiceDate,120),
					TRY_CONVERT(datetime2,InvoiceDate,105)
       ) As InvoiceDate,
	   TRY_CONVERT(decimal(10,2),Price) as Price,
	   Customer_ID,Country, '2009-2010' as SourceSheet
INTO dbo.Retailcombined
FROM [EcommerceCustomerAnalytics].[dbo].[Year 2009 - 2010]

UNION ALL

SELECT Invoice,
	   StockCode,
	   Description,
	   Quantity,
       COALESCE(
					TRY_CONVERT(datetime2,InvoiceDate,120),
					TRY_CONVERT(datetime2,InvoiceDate,105)
       ) As InvoiceDate,
	   TRY_CONVERT(decimal(10,2),Price) as Price,
	   Customer_ID,Country, '2010-2011' as SourceSheet
FROM [EcommerceCustomerAnalytics].[dbo].[Year 2010 - 2011];

---4) Confriming the datatype conversion worked cleanly;

Select Count(*) as Total_Rows 
FROM [EcommerceCustomerAnalytics].[dbo].[RetailCombined];

Select Count(*) as Failed_Dates 
FROM [EcommerceCustomerAnalytics].[dbo].[RetailCombined]
WHERE InvoiceDate is null;

Select Count(*) as Failed_Price 
FROM [EcommerceCustomerAnalytics].[dbo].[RetailCombined]
WHERE price is null;

---EDA(Exploratory data analysis)

---CHECK 1 - MISSING CUSTOMER_ID

SELECT COUNT(*) as Missing_CustomerID
FROM [EcommerceCustomerAnalytics].[dbo].[RetailCombined]
WHERE customer_ID IS NULL;

---CHECK 2 - FOR NEGATIVE OR ZERO QUANTITY

SELECT COUNT(*) as Negative_QTY
FROM [EcommerceCustomerAnalytics].[dbo].[RetailCombined]
WHERE Quantity <=0;

---CHECK 3 - MISSING DESCRIPTIONS

SELECT COUNT(*) as Missing_Description
FROM [EcommerceCustomerAnalytics].[dbo].[RetailCombined]
WHERE Description IS NULL;

---CHECK 4 - CHECKING FOR DUPLICATE
SELECT invoice, Stockcode, Description, Quantity, InvoiceDate, Price, Customer_ID, Country, COUNT(*) as Duplicate_Count
FROM [EcommerceCustomerAnalytics].[dbo].[RetailCombined]
GROUP BY invoice, Stockcode, Description, Quantity, InvoiceDate, Price, Customer_ID, Country
HAVING COUNT(*) > 1

---5) DEDUPLICATE AND PROCEED the FINAL CLEANED TABLE;


WITH Deduplicated AS(
	SELECT *,
			ROW_NUMBER() OVER(
							  PARTITION BY invoice, Stockcode, Description, Quantity, InvoiceDate, Price, Customer_ID, Country
							  ORDER BY (SELECT NULL)
			) AS RowNum
	FROM [EcommerceCustomerAnalytics].[dbo].[RetailCombined]
	)
	SELECT invoice, Stockcode, Description, Quantity, InvoiceDate, Price, Customer_ID, Country
	INTO dbo.RetailedCleaned
	FROM Deduplicated
	WHERE RowNum = 1;