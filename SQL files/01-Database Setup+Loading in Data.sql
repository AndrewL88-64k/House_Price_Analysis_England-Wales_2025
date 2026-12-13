-- House Price Analysis, England and Wales, 2025
--
-- Creates the database and the raw table, then loads the HM Land Registry
-- Price Paid Data file for 2025.
-- Source: https://www.gov.uk/government/statistical-data-sets/price-paid-data-yearly-file

CREATE DATABASE housing;
USE housing;

-- Raw table: one column per field in the CSV, in the same order.
-- The Land Registry file has no header row, so the order must match exactly.
CREATE TABLE all_sales(
    transaction_id   VARCHAR(50),
    price            INT,
    date_of_transfer DATETIME,
    postcode         VARCHAR(10),
    property_type    CHAR(1),   -- D detached, S semi-detached, T terraced, F flat, O other
    old_new          CHAR(1),   -- Y new build, N existing
    duration         CHAR(1),   -- F freehold, L leasehold
    primadd          VARCHAR(100),
    secadd           VARCHAR(100),
    street           VARCHAR(100),
    locality         VARCHAR(100),
    town_city        VARCHAR(100),
    district         VARCHAR(100),
    county           VARCHAR(100),
    ppd_category     CHAR(1),   -- A standard market sale, B other (repossessions etc.)
    record_status    CHAR(1)    -- A added, C changed, D deleted
);

-- Loading local files must be enabled on the server and in the client first:
--   SET GLOBAL local_infile = 1;
--   and OPT_LOCAL_INFILE=1 in the MySQL Workbench connection settings.
-- Use forward slashes in the path.
LOAD DATA LOCAL INFILE 'C:/data/pp-2025.csv'   --  This is the path to where your file is downloaded
INTO TABLE all_sales
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"';

-- Check the load
SELECT COUNT(*), MIN(date_of_transfer), MAX(date_of_transfer) FROM all_sales;
-- Result: 1,004,363 unfiltered sales, from 01/01/2025 to 31/12/2025
