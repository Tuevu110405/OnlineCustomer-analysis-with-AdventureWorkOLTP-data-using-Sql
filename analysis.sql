DECLARE @totalcus FLOAT;
SELECT @totalcus = (SELECT COUNT(CustomerID) FROM LRFM )
SELECT @totalcus

SELECT CustomerClassification,
	COUNT(CustomerClassification) AS CustomerEachClass,
	COUNT(CustomerClassification) / @totalcus * 100 AS PercentEachClass
FROM LRFM 
GROUP BY CustomerClassification
ORDER BY COUNT(CustomerClassification) DESC;

-- Analyzing Email Promotion(marketing campaign)
WITH Analysis AS (
SELECT DC.*, CustomerClassification
FROM DimCustomer AS DC 
LEFT JOIN LRFM 
ON DC.CustomerID = LRFM.CustomerID 
)
SELECT CustomerClassification,	
	SUM(EmailPromotion) AS TotalEPromotion,
	SUM(EmailPromotion) / CAST( COUNT(CustomerID) AS FLOAT) AS AverageEpEachtype,
	SUM(EmailPromotion)/ (SELECT CAST(SUM(EmailPromotion) AS FLOAT) FROM Analysis) * 100 AS PercentByClass
FROM Analysis
GROUP BY CustomerClassification
ORDER BY SUM(EmailPromotion) DESC

-- Location analysis 
DECLARE @totalcus FLOAT;
SELECT @totalcus = (SELECT COUNT(CustomerID) FROM LRFM )
SELECT @totalcus;
WITH Analysis AS (
SELECT DC.*, CustomerClassification
FROM DimCustomer AS DC 
LEFT JOIN LRFM 
ON DC.CustomerID = LRFM.CustomerID 
)
SELECT CountryRegionName, 
	COUNT(CountryRegionName) AS CountryChampion, 
	COUNT(CountryRegionName)/ @totalcus AS PercentCustomerByCountry

FROM Analysis
GROUP BY CountryRegionName
ORDER BY COUNT(CountryRegionName) DESC

WITH Analysis AS (
SELECT DC.*, CustomerClassification
FROM DimCustomer AS DC 
LEFT JOIN LRFM 
ON DC.CustomerID = LRFM.CustomerID 
)
SELECT CountryRegionName, 
	COUNT(CountryRegionName) AS CountryChampion
FROM Analysis
WHERE CustomerClassification = 'Champion' OR 
	CustomerClassification = 'Loyal' OR 
	CustomerClassification = 'Vip'
GROUP BY CountryRegionName
ORDER BY COUNT(CountryRegionName) DESC

WITH Analysis AS (
SELECT DC.*, CustomerClassification
FROM DimCustomer AS DC 
LEFT JOIN LRFM 
ON DC.CustomerID = LRFM.CustomerID 
)
SELECT CountryRegionName, 
	COUNT(CountryRegionName) AS CountryChampion
FROM Analysis
WHERE CustomerClassification = 'At-Risk' OR 
	--CustomerClassification = 'Recent-LowValue' OR 
	CustomerClassification = 'Cant-Lose'
GROUP BY CountryRegionName
ORDER BY COUNT(CountryRegionName) DESC







