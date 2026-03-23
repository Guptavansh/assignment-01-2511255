## ETL Decisions

### Decision 1 — Date Format Standardization
Problem: The date column in retail_transactions.csv used three different
formats inconsistently across rows: DD/MM/YYYY (e.g. 29/08/2023),
DD-MM-YYYY (e.g. 12-12-2023), and ISO format YYYY-MM-DD (e.g. 2023-02-05).
Loading this data directly would either fail or produce incorrect date
values — for example, 12-12-2023 could be misread as December 12th or
December 12th depending on the parser used.

Resolution: All dates were parsed using a format detection rule before
loading. If the string starts with "20", it is treated as YYYY-MM-DD.
If it contains "/" it is treated as DD/MM/YYYY. If it contains "-" but
does not start with "20", it is treated as DD-MM-YYYY. All values were
then converted to ISO format YYYY-MM-DD before being mapped to date_key
in dim_date.

### Decision 2 — Category Casing Normalization
Problem: The category column had inconsistent casing across rows —
"electronics" (all lowercase), "Electronics" (title case), "Groceries"
(plural), and "Grocery" (singular) all appeared for what should be the
same category values. Running a GROUP BY category on raw data would
return multiple rows for the same logical category, making reports
incorrect. For example, Electronics revenue would be split across two
separate rows.

Resolution: All category values were normalized to Title Case and a
singular canonical form before loading into dim_product. Specifically,
"electronics" was corrected to "Electronics" and "Groceries" was
corrected to "Grocery". This was applied uniformly so every product in
the same category shares exactly the same string in the warehouse.

### Decision 3 — NULL and Invalid Value Handling
Problem: Some rows in the raw file had NULL or missing values in the
customer_id column. Additionally, a small number of rows had zero or
negative values in units_sold — likely caused by returns or data entry
errors. Loading these directly into the fact table would corrupt
aggregations. Zero-unit transactions would count as real sales, and
NULL customer IDs would break any customer-level reporting.

Resolution: Rows with NULL customer_id were assigned the sentinel value
"CUST_UNKNOWN" so they could still be tracked but excluded from
customer-level analysis using a WHERE clause. Rows with units_sold
less than or equal to zero were excluded from fact_sales entirely for
this load — they would be handled in a separate fact_returns table in
a production pipeline. Only rows with valid positive units_sold and a
parseable date were loaded into fact_sales.