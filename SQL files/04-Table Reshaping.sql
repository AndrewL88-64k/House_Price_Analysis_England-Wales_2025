-- Adds price bands, indexes and a trigger.

SET SQL_SAFE_UPDATES = 0;

ALTER TABLE sales ADD COLUMN price_band VARCHAR(20);
ALTER TABLE sales RENAME COLUMN postcode_area TO postcode_district;

-- CASE checks the conditions top to bottom and stops at the first match
UPDATE sales
SET price_band = CASE WHEN price < 200000 THEN 'Under 200k'
                      WHEN price < 500000 THEN '200k-500k'
                      ELSE 'Over 500k' END;

-- Indexes make searching and grouping faster
CREATE INDEX idx_price  ON sales(price);
CREATE INDEX idx_county ON locations(county);

-- Any sale added in future gets a price band automatically
CREATE TRIGGER set_price_band
BEFORE INSERT ON sales
FOR EACH ROW
SET NEW.price_band = CASE WHEN NEW.price < 200000 THEN 'Under 200k'
                          WHEN NEW.price < 500000 THEN '200k-500k'
                          ELSE 'Over 500k' END;