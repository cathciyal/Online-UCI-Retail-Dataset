-- Start fresh each time the script runs
DROP TABLE IF EXISTS fact_sales, dim_customer, dim_product, dim_date;

-- ========== DIMENSION: customer ==========
CREATE TABLE dim_customer AS
SELECT
    ROW_NUMBER() OVER (ORDER BY "CustomerID") AS customer_key,
    "CustomerID"                               AS customer_id,
    MODE() WITHIN GROUP (ORDER BY "Country")   AS country,       -- most common country
    MAX("CustomerType")                        AS customer_type  -- Known / Anonymous
FROM stg_sales
GROUP BY "CustomerID";

-- ========== DIMENSION: product ==========
CREATE TABLE dim_product AS
SELECT
    ROW_NUMBER() OVER (ORDER BY "StockCode")     AS product_key,
    "StockCode"                                   AS stock_code,
    MODE() WITHIN GROUP (ORDER BY "Description")  AS description  -- one name per product
FROM stg_sales
GROUP BY "StockCode";


-- ========== DIMENSION: date (every day, no gaps) ==========
CREATE TABLE dim_date AS
SELECT
    TO_CHAR(d, 'YYYYMMDD')::INT  AS date_key,
    d::DATE                       AS full_date,
    EXTRACT(YEAR FROM d)::INT     AS year,
    EXTRACT(QUARTER FROM d)::INT  AS quarter,
    EXTRACT(MONTH FROM d)::INT    AS month,
    TO_CHAR(d, 'Month')           AS month_name,
    TO_CHAR(d, 'Day')             AS weekday
FROM GENERATE_SERIES(
    (SELECT MIN("InvoiceDate"::TIMESTAMP)::DATE FROM stg_sales),
    (SELECT MAX("InvoiceDate"::TIMESTAMP)::DATE FROM stg_sales),
    INTERVAL '1 day'
) AS d;

-- ========== FACT: sales ==========
CREATE TABLE fact_sales AS
SELECT
    s."InvoiceNo"                                    AS invoice_no,
    TO_CHAR(s."InvoiceDate"::TIMESTAMP, 'YYYYMMDD')::INT AS date_key,
    p.product_key,
    c.customer_key,
    s."Quantity"                                     AS quantity,
    s."UnitPrice"                                    AS unit_price,
    s."Revenue"                                      AS revenue,
    s."InvoiceNo" LIKE 'C%'                          AS is_cancelled
FROM stg_sales s
JOIN dim_product  p ON p.stock_code  = s."StockCode"
JOIN dim_customer c ON c.customer_id = s."CustomerID";

-- ========== Keys ==========
ALTER TABLE dim_customer ADD PRIMARY KEY (customer_key);
ALTER TABLE dim_product  ADD PRIMARY KEY (product_key);
ALTER TABLE dim_date     ADD PRIMARY KEY (date_key);
ALTER TABLE fact_sales ADD FOREIGN KEY (customer_key) REFERENCES dim_customer;
ALTER TABLE fact_sales ADD FOREIGN KEY (product_key)  REFERENCES dim_product;
ALTER TABLE fact_sales ADD FOREIGN KEY (date_key)     REFERENCES dim_date;