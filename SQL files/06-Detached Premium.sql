-- The detached-house premium over flats, by county.

-- First version of the view
CREATE VIEW vw_detached_premium AS
SELECT county,
       ROUND(AVG(CASE WHEN property_type = 'D' THEN price END)) AS detached_avg,
       ROUND(AVG(CASE WHEN property_type = 'F' THEN price END)) AS flat_avg,
       ROUND(100 * AVG(CASE WHEN property_type = 'D' THEN price END)
                 / AVG(CASE WHEN property_type = 'F' THEN price END) - 100) AS detached_premium_pct
FROM sales_full
GROUP BY county
HAVING COUNT(*) >= 500 AND flat_avg IS NOT NULL;
-- A VIEW stores no data, only the query, so it can be rerun whenever needed.
-- CASE returns the price for detached sales and NULL for everything else, and AVG ignores
-- NULL, so each AVG covers one property type only (conditional aggregation).
-- This version drops counties with fewer than 500 sales and counties with no flat sales.
-- The rounded average prices of detached homes and flats are divided to give the detached
-- premium as a percentage.

SELECT * FROM vw_detached_premium ORDER BY detached_premium_pct DESC;

SELECT * FROM vw_detached_premium ORDER BY detached_premium_pct ASC;
-- Gives the counties with the highest and lowest premium.

CREATE PROCEDURE county_report(IN county_name VARCHAR(100))
SELECT type_name, COUNT(*) AS sales, ROUND(AVG(price)) AS avg_price
FROM sales_full
WHERE county = county_name
GROUP BY type_name;
-- A saved query with a blank in it: for any county we choose, CALL returns the number of
-- sales and the average price for each property type.

CALL county_report('ESSEX');

-- Final version of the view: also counts detached and flat sales per county, and keeps only
-- counties with at least 50 detached sales and at least 50 flat sales, so that no premium
-- rests on a small sample.
CREATE OR REPLACE VIEW vw_detached_premium AS
SELECT county,
       SUM(property_type = 'D') AS detached_sales,
       SUM(property_type = 'F') AS flat_sales,
       ROUND(AVG(CASE WHEN property_type = 'D' THEN price END)) AS detached_avg,
       ROUND(AVG(CASE WHEN property_type = 'F' THEN price END)) AS flat_avg,
       ROUND(100 * AVG(CASE WHEN property_type = 'D' THEN price END)
                 / AVG(CASE WHEN property_type = 'F' THEN price END) - 100) AS detached_premium_pct
FROM sales_full
GROUP BY county
HAVING SUM(property_type = 'D') >= 50 AND SUM(property_type = 'F') >= 50;

SELECT * FROM vw_detached_premium ORDER BY detached_premium_pct DESC;

SELECT * FROM vw_detached_premium ORDER BY detached_premium_pct ASC;