

CREATE TABLE ##TempFactCustomer(
	CustomerID INT,
	SalesOrderID INT,
	SalesOrderNumber NVARCHAR(25),
	TaxAmt FLOAT,
	Freight FLOAT,
	TotalDue FLOAT,
	OrderDate DATETIME,
	DueDate DATETIME,
	ShipDate DATETIME
);
INSERT INTO ##TempFactCustomer(CustomerID, SalesOrderID, SalesOrderNumber,
	TaxAmt, Freight, TotalDue, OrderDate, DueDate, ShipDate)

-- FactCustomerSales 
SELECT CustomerID, SalesOrderID,SalesOrderNumber,
	TaxAmt, Freight, TotalDue,
	OrderDate, DueDate, ShipDate
FROM Sales.SalesOrderHeader;

CREATE TABLE ##TempDimCustomer1 (
    CustomerID INT,
    BusinessEntityID INT,
    StoreID INT,
    TerritoryID INT,
    FirstName NVARCHAR(50),
    MiddleName NVARCHAR(50),
    LastName NVARCHAR(50),
    EmailPromotion INT,
    AddressLine1 NVARCHAR(60),
    AddressLine2 NVARCHAR(60),
    City NVARCHAR(30),
    StateProvinceName NVARCHAR(50),
    CountryRegionName NVARCHAR(50)
);


INSERT INTO ##TempDimCustomer1(CustomerID,BusinessEntityID,StoreId,
TerritoryID,FirstName,MiddleName,LastName,EmailPromotion,AddressLine1,AddressLine2,
City, StateProvinceName, CountryRegionName)

-- DimCustomer 
SELECT CustomerID, PP.BusinessEntityID, StoreId, 
	TerritoryID, PP.FirstName, PP.MiddleName, PP.LastName, PP.EmailPromotion,
	SI.AddressLine1, SI.AddressLine2, SI.City, SI.StateProvinceName, SI.CountryRegionName
FROM Sales.Customer AS SC 
LEFT JOIN Person.Person AS PP
ON SC.PersonID = PP.BusinessEntityID
LEFT JOIN Sales.vIndividualCustomer AS SI
ON SC.PersonID = SI.BusinessEntityID;




SELECT * FROM Sales.Customer
EXEC sp_help 'Sales.SalesOrderHeader';


