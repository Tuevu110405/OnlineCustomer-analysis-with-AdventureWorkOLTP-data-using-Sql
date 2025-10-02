CREATE DATABASE Project1;

CREATE TABLE DimCustomer (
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


INSERT INTO DimCustomer(CustomerID,BusinessEntityID,StoreId,
TerritoryID,FirstName,MiddleName,LastName,EmailPromotion,AddressLine1,AddressLine2,
City, StateProvinceName, CountryRegionName)
SELECT * FROM ##TempDimCustomer1

-- Remove Duplicate 
WITH DuplicateCTE AS (
    SELECT
        *,
        ROW_NUMBER() OVER(
            PARTITION BY CustomerID -- Nhóm các hàng có cùng CustomerID lại với nhau
            ORDER BY CustomerID -- Sắp xếp trong nhóm, để quyết định giữ lại hàng nào
        ) AS RowNum
    FROM
        DimCustomer
)
DELETE FROM DuplicateCTE WHERE RowNum > 1;

-- Check duplicate CustomerID
SELECT
    CustomerID,
    COUNT(*) AS SoLuongTrungLap
FROM
    DimCustomer
GROUP BY
    CustomerID
HAVING
    COUNT(*) > 1;

ALTER TABLE DimCustomer
ALTER COLUMN CustomerID INT NOT NULL;
ALTER TABLE DimCustomer
ADD CONSTRAINT customerid_pk
PRIMARY KEY (CustomerID);

CREATE TABLE FactCustomerSales(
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

INSERT INTO FactCustomerSales(CustomerID, SalesOrderID, SalesOrderNumber,
	TaxAmt, Freight, TotalDue, OrderDate, DueDate, ShipDate)
SELECT * FROM ##TempFactCustomer;

ALTER TABLE FactCustomerSales
ALTER COLUMN SalesOrderID INT NOT NULL;

ALTER TABLE FactCustomerSales
ADD CONSTRAINT salesorderid_pk
PRIMARY KEY (SalesOrderID); 

ALTER TABLE FactCustomerSales
ADD CONSTRAINT customerid_fk
FOREIGN KEY (CustomerID) REFERENCES DimCustomer(CustomerID)
