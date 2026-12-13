-- Lookup tables and the main sales table.

CREATE TABLE property_types (
    property_type CHAR(1) PRIMARY KEY,
    type_name     VARCHAR(30) NOT NULL UNIQUE
);
INSERT INTO property_types VALUES
 ('D','Detached'), ('S','Semi-detached'), ('T','Terraced'), ('F','Flat');   -- Letter codes -> words

-- Each town and county once, with an automatically assigned ID.
-- TRIM removes stray spaces, UPPER standardises capitals, DISTINCT keeps one copy of each place.
CREATE TABLE locations (
    location_id INT AUTO_INCREMENT PRIMARY KEY,
    town_city   VARCHAR(100) NOT NULL,
    county      VARCHAR(100) NOT NULL,
    UNIQUE (town_city, county)
);
INSERT INTO locations (town_city, county)
SELECT DISTINCT UPPER(TRIM(town_city)), UPPER(TRIM(county))
FROM all_sales;

-- Main table: 7 columns. Constraints protect the data:
--   PRIMARY KEY  every sale has a unique ID
--   CHECK        blocks prices under GBP 10,000
--   FOREIGN KEY  every sale points at a real property type and location
--   DEFAULT 'N'  fills a missing new-build flag
CREATE TABLE sales (
    transaction_id  INT PRIMARY KEY,
    price           INT NOT NULL CHECK (price >= 10000),
    sale_date       DATE,
    postcode_area   VARCHAR(10),
    property_type   CHAR(1),
    old_new         CHAR(1) DEFAULT 'N',
    location_id     INT,
    FOREIGN KEY (property_type) REFERENCES property_types(property_type),
    FOREIGN KEY (location_id) REFERENCES locations(location_id) ON DELETE SET NULL
);

-- DATE() strips the time; SUBSTRING_INDEX keeps the postcode before the space (SS1 2AB -> SS1);
-- the join swaps each town and county for its location ID.
INSERT IGNORE INTO sales
      (transaction_id, price, sale_date, postcode_area, property_type, old_new, location_id)
SELECT s.transaction_id, s.price, DATE(s.date_of_transfer),
       SUBSTRING_INDEX(s.postcode, ' ', 1), s.property_type, s.old_new, l.location_id
FROM all_sales s
JOIN locations l
  ON l.town_city = UPPER(TRIM(s.town_city))
 AND l.county    = UPPER(TRIM(s.county));

SELECT COUNT(*) FROM sales;