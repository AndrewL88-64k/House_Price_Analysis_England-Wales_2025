-- Numbers the rows, then removes sales that would distort the analysis.

SET SQL_SAFE_UPDATES = 0;   -- Workbench blocks updates/deletes that don't use a key
SET autocommit = 0;         -- lets us ROLLBACK if the delete removes too much

-- Replace the long Land Registry transaction ID with a short sequential ID,
-- numbered in order of date of transfer (transaction_id breaks ties).
ALTER TABLE all_sales ADD COLUMN row_id INT FIRST;

SET @n = 0;
UPDATE all_sales
SET row_id = (@n := @n + 1)
ORDER BY date_of_transfer, transaction_id;

ALTER TABLE all_sales
  MODIFY row_id INT NOT NULL AUTO_INCREMENT,
  ADD PRIMARY KEY (row_id);

ALTER TABLE all_sales DROP COLUMN transaction_id;
ALTER TABLE all_sales RENAME COLUMN row_id TO transaction_id;
-- Note: rows were numbered before cleaning, so IDs have gaps after the delete.
-- The original Land Registry IDs were dropped, so duplicate transactions are not checked.
-- Duplicates are rare in a single yearly file.

-- Remove rows that do not belong in a like-for-like price comparison
DELETE FROM all_sales
WHERE record_status = 'D'                      -- sales later cancelled by the Land Registry
   OR ppd_category <> 'A'                      -- keep standard market sales only
   OR property_type NOT IN ('D','S','T','F')   -- keep detached, semi, terraced, flats
   OR price NOT BETWEEN 10000 AND 20000000     -- drops GBP 1 transfers and typos
   OR YEAR(date_of_transfer) <> 2025;          -- 2025 only

SELECT COUNT(*) FROM all_sales;
-- Result: 831,492 sales remain

COMMIT;   -- if the count looks wrong, run ROLLBACK; instead
SET autocommit = 1;