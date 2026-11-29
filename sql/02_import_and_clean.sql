USE retail_analytics;

SHOW VARIABLES LIKE 'local_infile';

SELECT COUNT(*) FROM raw_online_retail;

LOAD DATA LOCAL INFILE
'./Online Retail.csv'

INTO TABLE raw_online_retail

CHARACTER SET latin1

FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
ESCAPED BY '"'

LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS

(@InvoiceNo, @StockCode, @Description, @Quantity,
 @InvoiceDate, @UnitPrice, @CustomerID, @Country)

SET
InvoiceNo = @InvoiceNo,
StockCode = @StockCode,
Description = @Description,
Quantity = @Quantity,
InvoiceDate = STR_TO_DATE(@InvoiceDate, '%d/%m/%y %H:%i'),
UnitPrice = @UnitPrice,
CustomerID = NULLIF(@CustomerID, ''),
Country = @Country;

SELECT
    COUNT(*) AS total_records,
    COUNT(InvoiceDate) AS valid_dates
FROM raw_online_retail;

SELECT COUNT(*) FROM raw_online_retail;

SELECT *
FROM raw_online_retail
LIMIT 10;

SELECT
    COUNT(*) AS total_records,
    SUM(CASE WHEN CustomerID IS NULL THEN 1 ELSE 0 END) AS missing_customer_ids,
    SUM(CASE WHEN Description IS NULL THEN 1 ELSE 0 END) AS missing_descriptions,
    SUM(CASE WHEN InvoiceDate IS NULL THEN 1 ELSE 0 END) AS missing_invoice_dates,
    SUM(CASE WHEN UnitPrice IS NULL THEN 1 ELSE 0 END) AS missing_prices
FROM raw_online_retail;

SELECT
    MIN(InvoiceDate) AS first_transaction,
    MAX(InvoiceDate) AS last_transaction
FROM raw_online_retail;

SELECT
    InvoiceNo,
    StockCode,
    COUNT(*) AS duplicate_count
FROM raw_online_retail
GROUP BY InvoiceNo, StockCode
HAVING COUNT(*) > 1
ORDER BY duplicate_count DESC
LIMIT 10;

SELECT *
FROM raw_online_retail
WHERE InvoiceNo = '555524'
AND StockCode = '22698';

SELECT
    InvoiceNo,
    StockCode,
    Description,
    Quantity,
    InvoiceDate,
    UnitPrice,
    CustomerID,
    Country,
    COUNT(*) AS duplicate_count
FROM raw_online_retail
GROUP BY
    InvoiceNo,
    StockCode,
    Description,
    Quantity,
    InvoiceDate,
    UnitPrice,
    CustomerID,
    Country
HAVING COUNT(*) > 1
ORDER BY duplicate_count DESC;

SELECT
    COUNT(*) AS duplicate_groups,
    SUM(duplicate_count) AS rows_in_duplicate_groups,
    SUM(duplicate_count - 1) AS extra_duplicate_rows
FROM (
    SELECT COUNT(*) AS duplicate_count
    FROM raw_online_retail
    GROUP BY
        InvoiceNo,
        StockCode,
        Description,
        Quantity,
        InvoiceDate,
        UnitPrice,
        CustomerID,
        Country
    HAVING COUNT(*) > 1
) AS duplicates;

SELECT
    COUNT(*) AS negative_quantity_records,
    SUM(ABS(Quantity)) AS total_negative_quantity
FROM raw_online_retail
WHERE Quantity < 0;

SELECT
    COUNT(*) AS cancellation_records
FROM raw_online_retail
WHERE InvoiceNo LIKE 'C%';

SELECT
    COUNT(*) AS cancellation_records,
    SUM(CASE WHEN Quantity < 0 THEN 1 ELSE 0 END) AS negative_quantity_cancellations,
    SUM(CASE WHEN Quantity >= 0 THEN 1 ELSE 0 END) AS non_negative_quantity_cancellations
FROM raw_online_retail
WHERE InvoiceNo LIKE 'C%';

SELECT
    InvoiceNo,
    StockCode,
    Description,
    Quantity,
    UnitPrice,
    CustomerID,
    Country
FROM raw_online_retail
WHERE Quantity < 0
  AND InvoiceNo NOT LIKE 'C%'
LIMIT 10;

SELECT
    COUNT(*) AS total_records,
    SUM(CASE WHEN UnitPrice = 0 THEN 1 ELSE 0 END) AS zero_price_records,
    SUM(CASE WHEN Description IS NULL OR TRIM(Description) = '' THEN 1 ELSE 0 END) AS missing_descriptions,
    SUM(CASE WHEN CustomerID IS NULL OR TRIM(CustomerID) = '' THEN 1 ELSE 0 END) AS missing_customer_ids
FROM raw_online_retail
WHERE Quantity < 0
  AND InvoiceNo NOT LIKE 'C%';

  SELECT
    COUNT(*) AS zero_or_negative_price_records,
    SUM(CASE WHEN UnitPrice = 0 THEN 1 ELSE 0 END) AS zero_price_records,
    SUM(CASE WHEN UnitPrice < 0 THEN 1 ELSE 0 END) AS negative_price_records
FROM raw_online_retail
WHERE UnitPrice <= 0;


SELECT
    StockCode,
    Description,
    COUNT(*) AS record_count
FROM raw_online_retail
WHERE UnitPrice = 0
GROUP BY StockCode, Description
ORDER BY record_count DESC
LIMIT 10;

SELECT
    COUNT(*) AS total_zero_price_records,
    SUM(CASE WHEN Quantity > 0 THEN 1 ELSE 0 END) AS positive_quantity_records,
    SUM(CASE WHEN Quantity < 0 THEN 1 ELSE 0 END) AS negative_quantity_records,
    SUM(CASE WHEN Quantity = 0 THEN 1 ELSE 0 END) AS zero_quantity_records
FROM raw_online_retail
WHERE UnitPrice = 0;

SELECT
    InvoiceNo,
    StockCode,
    Description,
    Quantity,
    InvoiceDate,
    CustomerID,
    Country
FROM raw_online_retail
WHERE UnitPrice = 0
  AND Quantity > 0
LIMIT 10;

SELECT
    COUNT(*) AS total_records,
    SUM(CASE WHEN Description IS NULL OR TRIM(Description) = '' THEN 1 ELSE 0 END) AS missing_descriptions,
    SUM(CASE WHEN CustomerID IS NULL OR TRIM(CustomerID) = '' THEN 1 ELSE 0 END) AS missing_customer_ids,
    SUM(CASE WHEN Description IS NOT NULL AND TRIM(Description) <> '' THEN 1 ELSE 0 END) AS available_descriptions
FROM raw_online_retail
WHERE UnitPrice = 0
  AND Quantity > 0;

SELECT
    COUNT(*) AS total_records,
    SUM(CASE
        WHEN StockCode IS NULL OR TRIM(StockCode) = ''
        THEN 1 ELSE 0
    END) AS missing_stockcodes
FROM raw_online_retail;

SELECT
    StockCode,
    COUNT(*) AS record_count
FROM raw_online_retail
GROUP BY StockCode
ORDER BY record_count DESC
LIMIT 20;

SELECT
    StockCode,
    Description,
    COUNT(*) AS record_count
FROM raw_online_retail
WHERE StockCode REGEXP '[A-Za-z]'
GROUP BY StockCode, Description
ORDER BY record_count DESC
LIMIT 20;

SELECT
    Description,
    COUNT(*) AS record_count
FROM raw_online_retail
WHERE Description IS NOT NULL
  AND (
      Description LIKE '%POSTAGE%'
      OR Description LIKE '%MANUAL%'
      OR Description LIKE '%ADJUST%'
      OR Description LIKE '%FEE%'
      OR Description LIKE '%CHARGE%'
      OR Description LIKE '%BANK CHARGES%'
  )
GROUP BY Description
ORDER BY record_count DESC;

SELECT
    COUNT(DISTINCT Country) AS total_countries
FROM raw_online_retail;

SELECT
    Country,
    COUNT(*) AS total_transactions
FROM raw_online_retail
GROUP BY Country
ORDER BY total_transactions DESC;

SELECT
    Country,
    COUNT(DISTINCT InvoiceNo) AS total_invoices
FROM raw_online_retail
GROUP BY Country
ORDER BY total_invoices DESC
LIMIT 10;

SELECT
    Country,
    COUNT(DISTINCT CustomerID) AS unique_customers
FROM raw_online_retail
WHERE CustomerID IS NOT NULL
GROUP BY Country
ORDER BY unique_customers DESC
LIMIT 10;

SELECT
    COUNT(DISTINCT CustomerID) AS total_unique_customers
FROM raw_online_retail
WHERE CustomerID IS NOT NULL;

SELECT
    COUNT(DISTINCT InvoiceNo) AS total_unique_invoices
FROM raw_online_retail;

SELECT
    COUNT(DISTINCT InvoiceNo) AS non_cancellation_invoices
FROM raw_online_retail
WHERE InvoiceNo NOT LIKE 'C%';

SELECT
    COUNT(DISTINCT InvoiceNo) AS unique_cancellation_invoices
FROM raw_online_retail
WHERE InvoiceNo LIKE 'C%';

SELECT
    ROUND(SUM(Quantity * UnitPrice), 2) AS total_transaction_value
FROM raw_online_retail
WHERE InvoiceNo NOT LIKE 'C%';

SELECT
    Country,
    ROUND(SUM(Quantity * UnitPrice), 2) AS total_sales
FROM raw_online_retail
WHERE InvoiceNo NOT LIKE 'C%'
GROUP BY Country
ORDER BY total_sales DESC
LIMIT 10;

SELECT
    StockCode,
    Description,
    SUM(Quantity) AS total_quantity_sold
FROM raw_online_retail
WHERE InvoiceNo NOT LIKE 'C%'
  AND Quantity > 0
GROUP BY StockCode, Description
ORDER BY total_quantity_sold DESC
LIMIT 10;

SELECT
    StockCode,
    Description,
    ROUND(SUM(Quantity * UnitPrice), 2) AS total_revenue
FROM raw_online_retail
WHERE InvoiceNo NOT LIKE 'C%'
  AND Quantity > 0
GROUP BY StockCode, Description
ORDER BY total_revenue DESC
LIMIT 10;

CREATE TABLE cleaned_online_retail LIKE raw_online_retail;
SHOW TABLES;

INSERT INTO cleaned_online_retail
SELECT *
FROM raw_online_retail;
SELECT COUNT(*) AS total_records
FROM cleaned_online_retail;

CREATE TEMPORARY TABLE duplicate_rows AS
SELECT
    row_id,
    ROW_NUMBER() OVER (
        PARTITION BY
            InvoiceNo,
            StockCode,
            Description,
            Quantity,
            InvoiceDate,
            UnitPrice,
            CustomerID,
            Country
        ORDER BY row_id
    ) AS row_num
FROM cleaned_online_retail;
SELECT COUNT(*) AS duplicate_rows_to_remove
FROM duplicate_rows
WHERE row_num > 1;

DELETE FROM cleaned_online_retail
WHERE row_id IN (
    SELECT row_id
    FROM duplicate_rows
    WHERE row_num > 1
);

SELECT COUNT(*) AS total_records
FROM cleaned_online_retail;

SELECT
    COUNT(*) AS total_records,
    SUM(
        CASE
            WHEN CustomerID IS NULL OR TRIM(CustomerID) = ''
            THEN 1
            ELSE 0
        END
    ) AS missing_customer_ids
FROM cleaned_online_retail;

SELECT
    SUM(CASE WHEN CustomerID IS NULL THEN 1 ELSE 0 END) AS null_customer_ids,
    SUM(CASE WHEN CustomerID = '' THEN 1 ELSE 0 END) AS blank_customer_ids
FROM cleaned_online_retail;

SELECT
    COUNT(*) AS total_records,
    SUM(
        CASE
            WHEN Description IS NULL OR TRIM(Description) = ''
            THEN 1
            ELSE 0
        END
    ) AS missing_descriptions
FROM cleaned_online_retail;

SELECT
    StockCode,
    COUNT(*) AS record_count
FROM cleaned_online_retail
WHERE Description IS NULL OR TRIM(Description) = ''
GROUP BY StockCode
ORDER BY record_count DESC
LIMIT 10;

SELECT DISTINCT
    StockCode,
    Description
FROM cleaned_online_retail
WHERE StockCode = '23084';

SELECT
    COUNT(*) AS total_records,
    SUM(CASE WHEN Quantity > 0 THEN 1 ELSE 0 END) AS positive_quantity,
    SUM(CASE WHEN Quantity < 0 THEN 1 ELSE 0 END) AS negative_quantity,
    SUM(CASE WHEN UnitPrice = 0 THEN 1 ELSE 0 END) AS zero_price_records
FROM cleaned_online_retail
WHERE Description IS NULL OR TRIM(Description) = '';

SELECT
    COUNT(*) AS total_invalid_prices,
    SUM(CASE WHEN UnitPrice = 0 THEN 1 ELSE 0 END) AS zero_prices,
    SUM(CASE WHEN UnitPrice < 0 THEN 1 ELSE 0 END) AS negative_prices
FROM cleaned_online_retail
WHERE UnitPrice <= 0;

SELECT
    InvoiceNo,
    StockCode,
    Description,
    Quantity,
    InvoiceDate,
    UnitPrice,
    CustomerID,
    Country
FROM cleaned_online_retail
WHERE UnitPrice < 0;

SELECT
    COUNT(*) AS total_zero_price_records,
    SUM(CASE WHEN Quantity > 0 THEN 1 ELSE 0 END) AS positive_quantity,
    SUM(CASE WHEN Quantity < 0 THEN 1 ELSE 0 END) AS negative_quantity,
    SUM(CASE WHEN Quantity = 0 THEN 1 ELSE 0 END) AS zero_quantity
FROM cleaned_online_retail
WHERE UnitPrice = 0;

SELECT
    COUNT(*) AS total_records,
    SUM(CASE
        WHEN Description IS NULL OR TRIM(Description) = ''
        THEN 1 ELSE 0
    END) AS missing_descriptions,
    SUM(CASE
        WHEN CustomerID IS NULL
        THEN 1 ELSE 0
    END) AS missing_customer_ids,
    SUM(CASE
        WHEN Description IS NOT NULL AND TRIM(Description) <> ''
        THEN 1 ELSE 0
    END) AS available_descriptions
FROM cleaned_online_retail
WHERE UnitPrice = 0
  AND Quantity > 0;

  SELECT
    Description,
    COUNT(*) AS record_count
FROM cleaned_online_retail
WHERE UnitPrice = 0
  AND Quantity > 0
  AND Description IS NOT NULL
  AND TRIM(Description) <> ''
GROUP BY Description
ORDER BY record_count DESC
LIMIT 15;

SELECT
    Description,
    COUNT(*) AS record_count
FROM cleaned_online_retail
WHERE UnitPrice = 0
  AND Quantity < 0
GROUP BY Description
ORDER BY record_count DESC
LIMIT 15;

SELECT
    COUNT(*) AS total_records,
    SUM(
        CASE
            WHEN InvoiceDate IS NULL THEN 1
            ELSE 0
        END
    ) AS missing_invoice_dates
FROM cleaned_online_retail;

SELECT
    COUNT(*) AS total_records,
    SUM(CASE WHEN Quantity = 0 THEN 1 ELSE 0 END) AS zero_quantity_records,
    SUM(CASE WHEN Quantity < 0 THEN 1 ELSE 0 END) AS negative_quantity_records,
    SUM(CASE WHEN Quantity > 0 THEN 1 ELSE 0 END) AS positive_quantity_records
FROM cleaned_online_retail;

SELECT
    COUNT(*) AS total_records,
    SUM(CASE WHEN Quantity > 0 THEN 1 ELSE 0 END) AS positive_quantity,
    SUM(CASE WHEN Quantity < 0 THEN 1 ELSE 0 END) AS negative_quantity,
    SUM(CASE WHEN Quantity = 0 THEN 1 ELSE 0 END) AS zero_quantity
FROM cleaned_online_retail;

SELECT
    COUNT(*) AS negative_quantity_records,
    SUM(CASE
        WHEN InvoiceNo LIKE 'C%' THEN 1
        ELSE 0
    END) AS cancellation_records,
    SUM(CASE
        WHEN InvoiceNo NOT LIKE 'C%' THEN 1
        ELSE 0
    END) AS other_negative_records
FROM cleaned_online_retail
WHERE Quantity < 0;

SELECT
    COUNT(*) AS total_cancellation_records,
    SUM(CASE WHEN UnitPrice > 0 THEN 1 ELSE 0 END) AS positive_prices,
    SUM(CASE WHEN UnitPrice = 0 THEN 1 ELSE 0 END) AS zero_prices,
    SUM(CASE WHEN UnitPrice < 0 THEN 1 ELSE 0 END) AS negative_prices
FROM cleaned_online_retail
WHERE InvoiceNo LIKE 'C%'
  AND Quantity < 0;

  SELECT
    COUNT(*) AS total_cancellation_records,
    SUM(CASE WHEN UnitPrice > 0 THEN 1 ELSE 0 END) AS positive_prices,
    SUM(CASE WHEN UnitPrice = 0 THEN 1 ELSE 0 END) AS zero_prices,
    SUM(CASE WHEN UnitPrice < 0 THEN 1 ELSE 0 END) AS negative_prices
FROM cleaned_online_retail
WHERE InvoiceNo LIKE 'C%'
  AND Quantity < 0;

  SELECT
    ROUND(SUM(Quantity * UnitPrice), 2) AS cancellation_value
FROM cleaned_online_retail
WHERE InvoiceNo LIKE 'C%'
  AND Quantity < 0;

  SELECT
    StockCode,
    Description,
    COUNT(*) AS record_count
FROM cleaned_online_retail
WHERE StockCode IN ('POST', 'DOT', 'M', 'B')
GROUP BY StockCode, Description
ORDER BY record_count DESC;

SELECT
    InvoiceNo,
    StockCode,
    Description,
    Quantity,
    UnitPrice,
    CustomerID,
    InvoiceDate
FROM cleaned_online_retail
WHERE StockCode = 'B';

SELECT
    InvoiceNo,
    StockCode,
    Description,
    Quantity,
    UnitPrice,
    CustomerID,
    Country
FROM cleaned_online_retail
WHERE StockCode = 'M'
LIMIT 15;

SELECT
    COUNT(*) AS total_records,
    SUM(CASE WHEN Quantity > 0 THEN 1 ELSE 0 END) AS positive_quantity,
    SUM(CASE WHEN Quantity < 0 THEN 1 ELSE 0 END) AS negative_quantity,
    SUM(CASE WHEN UnitPrice > 0 THEN 1 ELSE 0 END) AS positive_price,
    SUM(CASE WHEN UnitPrice = 0 THEN 1 ELSE 0 END) AS zero_price,
    SUM(CASE WHEN CustomerID IS NULL THEN 1 ELSE 0 END) AS missing_customer_ids
FROM cleaned_online_retail
WHERE StockCode = 'M';

SELECT
    InvoiceNo,
    Quantity,
    UnitPrice,
    ROUND(Quantity * UnitPrice, 2) AS transaction_value,
    CustomerID,
    InvoiceDate
FROM cleaned_online_retail
WHERE StockCode = 'M'
  AND Quantity < 0
LIMIT 15;

SELECT
    StockCode,
    Description,
    COUNT(*) AS total_records,
    ROUND(SUM(Quantity * UnitPrice), 2) AS transaction_value
FROM cleaned_online_retail
WHERE StockCode IN ('POST', 'DOT')
GROUP BY StockCode, Description
ORDER BY StockCode, Description;
SELECT
    StockCode,
    Description,
    COUNT(*) AS record_count
FROM cleaned_online_retail
WHERE StockCode REGEXP '^[A-Za-z]+$'
GROUP BY StockCode, Description
ORDER BY record_count DESC
LIMIT 20;
SELECT
    StockCode,
    Description,
    COUNT(*) AS total_records,
    SUM(Quantity) AS total_quantity,
    ROUND(SUM(Quantity * UnitPrice), 2) AS transaction_value
FROM cleaned_online_retail
WHERE StockCode IN ('D', 'S')
GROUP BY StockCode, Description;

SELECT
    StockCode,
    Description,
    COUNT(*) AS total_records,
    SUM(Quantity) AS total_quantity,
    ROUND(SUM(Quantity * UnitPrice), 2) AS transaction_value
FROM cleaned_online_retail
WHERE StockCode IN ('AMAZONFEE', 'CRUK')
GROUP BY StockCode, Description;

SELECT
    StockCode,
    Description,
    COUNT(*) AS record_count
FROM cleaned_online_retail
WHERE Description IS NOT NULL
  AND (
      LOWER(Description) LIKE '%fee%'
      OR LOWER(Description) LIKE '%charge%'
      OR LOWER(Description) LIKE '%commission%'
      OR LOWER(Description) LIKE '%adjust%'
      OR LOWER(Description) LIKE '%discount%'
      OR LOWER(Description) LIKE '%postage%'
  )
GROUP BY StockCode, Description
ORDER BY record_count DESC;
SELECT
    StockCode,
    Description,
    COUNT(*) AS record_count,
    SUM(Quantity) AS total_quantity,
    ROUND(SUM(Quantity * UnitPrice), 2) AS transaction_value
FROM cleaned_online_retail
WHERE StockCode IN (
    'BANK CHARGES',
    '23574',
    '22035',
    '21181',
    '22501',
    '22502',
    '21033',
    '21736',
    '21319',
    '23084',
    '17109D',
    '21830',
    '22740',
    '51020A',
    '51020B',
    '48189',
    '20665',
    '20967',
    '23595',
    '85017C',
    '21829',
    '84507C',
    '22687',
    '21794',
    '47566B',
    '21823',
    '22548',
    '37327',
    '35818B',
    '23118'
)
GROUP BY StockCode, Description
ORDER BY record_count DESC;

SELECT
    InvoiceNo,
    StockCode,
    Description,
    Quantity,
    InvoiceDate,
    UnitPrice,
    CustomerID,
    Country,
    ROUND(Quantity * UnitPrice, 2) AS transaction_value
FROM cleaned_online_retail
WHERE StockCode IN ('BANK CHARGES', '23574')
ORDER BY StockCode, InvoiceDate;

SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT row_id) AS unique_row_ids,
    COUNT(DISTINCT InvoiceNo) AS unique_invoices,
    COUNT(DISTINCT StockCode) AS unique_stockcodes
FROM cleaned_online_retail;

SELECT COUNT(*) AS remaining_duplicate_groups
FROM (
    SELECT
        InvoiceNo,
        StockCode,
        Description,
        Quantity,
        InvoiceDate,
        UnitPrice,
        CustomerID,
        Country
    FROM cleaned_online_retail
    GROUP BY
        InvoiceNo,
        StockCode,
        Description,
        Quantity,
        InvoiceDate,
        UnitPrice,
        CustomerID,
        Country
    HAVING COUNT(*) > 1
) AS duplicates;
