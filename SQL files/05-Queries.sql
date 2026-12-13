-- Joins, a reusable view, and the analysis queries.

-- INNER JOIN: average price by property type
SELECT p.type_name, COUNT(*) AS sales, ROUND(AVG(s.price)) AS avg_price
FROM sales s
INNER JOIN property_types p ON s.property_type = p.property_type
GROUP BY p.type_name
ORDER BY avg_price DESC;
-- Gives the number of sales for each house type and its average price. INNER JOIN only
-- selects rows that match in both property_types and sales.

-- LEFT JOIN: new builds per county (counties with none show 0)
SELECT l.county, COUNT(s.transaction_id) AS new_builds
FROM locations l
LEFT JOIN sales s ON s.location_id = l.location_id AND s.old_new = 'Y'
GROUP BY l.county
ORDER BY new_builds DESC;
-- LEFT JOIN keeps everything from the left table (locations) and adds up the new-build
-- sales for each county in the new column new_builds.

-- VIEW: one flat table to reuse
CREATE VIEW sales_full AS
SELECT s.transaction_id, s.price, s.sale_date, s.old_new, s.price_band,
       s.property_type, p.type_name, l.town_city, l.county
FROM sales s
JOIN property_types p ON s.property_type = p.property_type
JOIN locations l ON s.location_id = l.location_id;
-- Creates the view sales_full, which saves the big join so every later query can say
-- FROM sales_full.

-- Summary table for the self join
CREATE TABLE town_summary AS
SELECT county, town_city, COUNT(*) AS sales, ROUND(AVG(price)) AS avg_price
FROM sales_full
GROUP BY county, town_city
HAVING COUNT(*) >= 50;
-- Creates a new table, town_summary, from the view. HAVING COUNT(*) >= 50 removes any
-- group with fewer than 50 sales after GROUP BY has formed its groups.

-- SELF JOIN: for each Essex town, the pricier towns in the same county
SELECT a.town_city AS town, a.avg_price,
       b.town_city AS pricier_town, b.avg_price AS pricier_avg
FROM town_summary a
JOIN town_summary b ON a.county = b.county AND b.avg_price > a.avg_price
WHERE a.county = 'ESSEX'
ORDER BY a.town_city, b.avg_price
LIMIT 30;
-- A self join compares a table with itself: copy a is each Essex town and copy b is any
-- pricier town in the same county.

-- Overview: aggregates and date functions
SELECT COUNT(*) AS sales, MIN(price) AS cheapest, MAX(price) AS priciest,
       ROUND(AVG(price)) AS avg_price, SUM(price) AS total_value,
       MIN(sale_date) AS first_sale, MAX(sale_date) AS last_sale,
       DATEDIFF(MAX(sale_date), MIN(sale_date)) AS days_covered
FROM sales;
-- How many sales there were, the cheapest, the most expensive, the average price, the
-- total value of the sales, when the first and last sale were, and how many days the
-- data covers.

-- WHERE with AND, OR, NOT, BETWEEN, IN
SELECT town_city, county, type_name, price
FROM sales_full
WHERE (property_type = 'D' OR property_type = 'S')
  AND price BETWEEN 500000 AND 1000000
  AND NOT old_new = 'Y'
  AND county IN ('ESSEX', 'SUFFOLK', 'NORFOLK')
ORDER BY price DESC
LIMIT 20;
-- Shows the top 20 detached or semi-detached homes sold for between GBP 500,000 and
-- GBP 1,000,000 that are not new builds and are in Essex, Suffolk or Norfolk, ordered by
-- price from highest to lowest.

-- To see the real most expensive homes in this region, remove the upper limit:
SELECT town_city, county, type_name, price
FROM sales_full
WHERE (property_type = 'D' OR property_type = 'S')
  AND price >= 500000
  AND NOT old_new = 'Y'
  AND county IN ('ESSEX', 'SUFFOLK', 'NORFOLK')
ORDER BY price DESC
LIMIT 20;

-- Wildcards: % is any number of characters, _ is exactly one
SELECT town_city, COUNT(*) AS sales, ROUND(AVG(price)) AS avg_price
FROM sales_full
WHERE town_city LIKE 'SOUTH%' OR town_city LIKE '_ONDON'
GROUP BY town_city;
-- Selects all the places starting with SOUTH, or matching _ONDON, using wildcard characters.

-- Top 10 counties: GROUP BY, HAVING, ORDER BY, LIMIT, CONCAT
SELECT CONCAT(county, ' (', COUNT(*), ' sales)') AS county_info,
       ROUND(AVG(price)) AS avg_price
FROM sales_full
GROUP BY county
HAVING COUNT(*) >= 500
ORDER BY avg_price DESC
LIMIT 10;
-- Shows the top 10 counties by average price (counties with at least 500 sales). CONCAT
-- combines the county and its number of sales into one column, county_info.

-- UNION: top 5 and bottom 5 counties stacked
(SELECT county, ROUND(AVG(price)) AS avg_price, 'Top 5' AS grp
 FROM sales_full GROUP BY county HAVING COUNT(*) >= 500
 ORDER BY avg_price DESC LIMIT 5)
UNION
(SELECT county, ROUND(AVG(price)) AS avg_price, 'Bottom 5' AS grp
 FROM sales_full GROUP BY county HAVING COUNT(*) >= 500
 ORDER BY avg_price ASC LIMIT 5);
-- Shows the top 5 and bottom 5 counties by average price. UNION combines both results
-- into one.

-- Subquery: counties dearer than the average of all sales
SELECT county, ROUND(AVG(price)) AS avg_price
FROM sales_full
GROUP BY county
HAVING AVG(price) > (SELECT AVG(price) FROM sales)
ORDER BY avg_price DESC;
-- Shows all the counties whose average price is greater than the average price of all sales.

-- WITH ROLLUP: subtotals per county (the NULL rows are the totals)
SELECT county, type_name, COUNT(*) AS sales, ROUND(AVG(price)) AS avg_price
FROM sales_full
WHERE county IN ('ESSEX', 'KENT', 'SURREY')
GROUP BY county, type_name WITH ROLLUP;