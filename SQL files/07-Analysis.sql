-- Queries behind the headline findings.

-- Overall: number of sales, average, cheapest and most expensive
SELECT COUNT(*) AS sales, ROUND(AVG(price)) AS avg_price,
       MIN(price) AS cheapest, MAX(price) AS priciest
FROM sales;

-- Average price by property type
SELECT p.type_name, COUNT(*) AS sales, ROUND(AVG(s.price)) AS avg_price
FROM sales s
JOIN property_types p ON s.property_type = p.property_type
GROUP BY p.type_name
ORDER BY avg_price DESC;

-- Top 5 and bottom 5 counties by average price (counties with at least 500 sales)
(SELECT county, COUNT(*) AS sales, ROUND(AVG(price)) AS avg_price, 'Top 5' AS grp
 FROM sales_full GROUP BY county HAVING COUNT(*) >= 500
 ORDER BY avg_price DESC LIMIT 5)
UNION
(SELECT county, COUNT(*) AS sales, ROUND(AVG(price)) AS avg_price, 'Bottom 5' AS grp
 FROM sales_full GROUP BY county HAVING COUNT(*) >= 500
 ORDER BY avg_price ASC LIMIT 5);

-- Highest and lowest detached premium
-- (counties with at least 50 detached and 50 flat sales)
SELECT * FROM vw_detached_premium ORDER BY detached_premium_pct DESC LIMIT 5;
-- Highest: Middlesbrough, 270% (462 detached and 86 flat sales)

SELECT * FROM vw_detached_premium ORDER BY detached_premium_pct ASC LIMIT 5;
-- Lowest: Pembrokeshire, 90% (765 detached and 110 flat sales)

-- Counties with an average price above the average of all sales (counties with 500+ sales)
SELECT COUNT(*) AS counties_above_average
FROM (SELECT county FROM sales_full
      GROUP BY county
      HAVING COUNT(*) >= 500
         AND AVG(price) > (SELECT AVG(price) FROM sales)) t;
-- Result: 30

-- Total number of counties ranked (counties with 500+ sales)
SELECT COUNT(*) AS counties_ranked
FROM (SELECT county FROM sales_full GROUP BY county HAVING COUNT(*) >= 500) t;
-- Result: 112