-- Tinh L, R, F, M
CREATE TABLE LRFM(
	CustomerID INT,
	L_score INT,
	R_score INT,
	F_score INT,
	M_score INT,
	CustomerClassification NVARCHAR(30)
);

-- Compute and save L
WITH ComputeL AS (
SELECT CustomerID, DATEDIFF(DD,
	MIN(OrderDate),  CAST(GETDATE() AS DATE)
)  AS CustomerActiveDay -- for computing L,
FROM FactCustomerSales
GROUP BY CustomerID),

ComputeR AS(SELECT CustomerID, DATEDIFF(DD,
	MAX(OrderDate),  CAST(GETDATE() AS DATE)
)  AS CustomerRecentOrder -- for computing R,
FROM FactCustomerSales
GROUP BY CustomerID), 

ComputeF AS (
	SELECT CustomerID, 
	COUNT(SalesOrderNumber) AS OrderFrequency
FROM FactCustomerSales
GROUP BY CustomerID
),

ComputeM AS (
	SELECT CustomerID,
		SUM(TotalDue) AS Revenue
	FROM FactCustomerSales
	GROUP BY CustomerID 
), LRFMtemp AS 


(SELECT L.CustomerID ,
	CASE 
		WHEN CUME_DIST() OVER ( ORDER BY CustomerActiveDay ) < 0.25 THEN 1
		WHEN CUME_DIST() OVER ( ORDER BY CustomerActiveDay ) >= 0.25 AND CUME_DIST() OVER ( ORDER BY CustomerActiveDay ) < 0.5 THEN 2
		WHEN CUME_DIST() OVER ( ORDER BY CustomerActiveDay ) >= 0.5 AND CUME_DIST() OVER ( ORDER BY CustomerActiveDay ) < 0.75 THEN 3
		WHEN CUME_DIST() OVER ( ORDER BY CustomerActiveDay ) >= 0.75 THEN 4
	END AS L_score,
	CASE 
		WHEN CUME_DIST() OVER ( ORDER BY  CustomerRecentOrder) < 0.25 THEN 1
		WHEN CUME_DIST() OVER ( ORDER BY CustomerRecentOrder) >= 0.25 AND CUME_DIST() OVER ( ORDER BY CustomerRecentOrder ) < 0.5 THEN 2
		WHEN CUME_DIST() OVER ( ORDER BY CustomerRecentOrder ) >= 0.5 AND CUME_DIST() OVER ( ORDER BY CustomerRecentOrder ) < 0.75 THEN 3
		WHEN CUME_DIST() OVER ( ORDER BY CustomerRecentOrder ) >= 0.75 THEN 4
	END AS R_score,
	CASE 
		WHEN CUME_DIST() OVER ( ORDER BY  OrderFrequency) < 0.25 THEN 1
		WHEN CUME_DIST() OVER ( ORDER BY OrderFrequency) >= 0.25 AND CUME_DIST() OVER ( ORDER BY OrderFrequency ) < 0.5 THEN 2
		WHEN CUME_DIST() OVER ( ORDER BY OrderFrequency ) >= 0.5 AND CUME_DIST() OVER ( ORDER BY OrderFrequency ) < 0.75 THEN 3
		WHEN CUME_DIST() OVER ( ORDER BY OrderFrequency ) >= 0.75 THEN 4
	END AS F_score ,
	CASE 
		WHEN CUME_DIST() OVER ( ORDER BY  Revenue) < 0.25 THEN 1
		WHEN CUME_DIST() OVER ( ORDER BY Revenue) >= 0.25 AND CUME_DIST() OVER ( ORDER BY Revenue ) < 0.5 THEN 2
		WHEN CUME_DIST() OVER ( ORDER BY Revenue ) >= 0.5 AND CUME_DIST() OVER ( ORDER BY Revenue ) < 0.75 THEN 3
		WHEN CUME_DIST() OVER ( ORDER BY Revenue ) >= 0.75 THEN 4
	END AS M_score 
	

FROM ComputeL AS L
LEFT JOIN ComputeR AS R
ON L.CustomerID = R.CustomerID
LEFT JOIN ComputeF AS F
ON L.CustomerID = F.CustomerID
LEFT JOIN ComputeM AS M
ON L.CustomerID = M.CustomerID)

INSERT INTO LRFM
SELECT * ,
	CASE
  WHEN R_score >= 3 AND F_score >= 3 AND M_score >= 3 THEN 'Champion'
  WHEN M_score = 4 AND (F_score >= 2 OR R_score >= 2) THEN 'VIP'
  WHEN L_score >= 3 AND (F_score >= 3 OR M_score >= 3) AND R_score <= 2 THEN 'Cant-Lose'
  WHEN F_score >= 3 AND R_score >= 2 AND M_score >= 2 THEN 'Loyal'
  WHEN R_score >= 3 AND (F_score = 2 OR M_score = 2) THEN 'Potential'
  WHEN L_score = 1 AND R_score >= 3 THEN 'New'
  WHEN R_score = 4 AND M_score <= 2 THEN 'Recent-LowValue'
  WHEN R_score <= 2 AND (F_score >= 3 OR M_score >= 3) THEN 'At-Risk'
  WHEN R_score = 1 AND F_score <= 2 AND M_score <= 2 THEN 'Dormant'
  ELSE 'Other'
END as CustomerSegmentation

FROM LRFMtemp

SELECT * FROM LRFM


