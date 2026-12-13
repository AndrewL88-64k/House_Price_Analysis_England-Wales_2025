# House_Price_Analysis_England-Wales_2025
SQL analysis of house prices in 2025 across over one million HM Land Registry records in England and Wales, findings are presented in a Power BI dashboard

## Key Findings
- Detached homes had an average price of £511,350, about 55% more than flats (£329,550).
- Within counties with at least 50 flat sales, the detached premium ranged from 90% (Pembrokeshire) to 270% (Middlesbrough). The national gap is smaller, likely because flats are concentrated in expensive areas such as London.
- Greater London was the most expensive county by far (£698,602) and Blackpool the cheapest (£151,299).
- The overall average sale price was £372,356

## Power BI Dashboard
![Page 1](Findings/Page1.png)
![Page 2](Findings/Page2.png)
![Page 3](Findings/Page3.png)
![Full Dashboard](Findings/Housing_project_2025.pbix)

## Data
HM Land Registry Price Paid Data, 2025 (England and Wales):

https://www.gov.uk/government/statistical-data-sets/price-paid-data-yearly-file

## Method
1. Loaded the raw 2025 file (over 1 million records) into MySQL.
2. Cleaned the data by removing cancelled sales, non-standard sales (Category B), non-housing property types, and prices outside of £10,000 to £20 million to avoid outliers, leaving 831,492 sales.
3. Built lookup tables for locations and property types, and a main sales table
4. Wrote SQL queries (joins, subqueries, views, conditional aggregation, ROLLUP) to compare counties and property types.
5. Built a 3-page interactive Power BI dashboard.

## Cleaning Decisions
- Price bounds remove £1 family transfers and typing errors
- Counties need 500+ sales to be ranked, and 50+ flat sales for the premium comparison, so small samples do not distort results.

## Limitations in the Data
- Only 1 year of data, so no trends over time.
- Data consists of only England and Wales.
- Averages are pulled up by very expensive sales, so medians are shown alongside them.
- Shows only differences and not their causes

## Files
- `SQL/` the scripts, in the order they were run
- `Findings/` screenshots of the dashboard and full Power BI dashboard
