USE retail_analytics;


SELECT
    COUNT(*) AS total_records,

    SUM(CASE
        WHEN Quantity > 0 THEN 1
        ELSE 0
    END) AS positive_quantity_records,

    SUM(CASE
        WHEN Quantity < 0 THEN 1
        ELSE 0
    END) AS negative_quantity_records,

    ROUND(SUM(Quantity * UnitPrice), 2)
        AS net_transaction_value,

    ROUND(SUM(CASE
        WHEN Quantity > 0
        THEN Quantity * UnitPrice
        ELSE 0
    END), 2) AS positive_transaction_value,

    ROUND(SUM(CASE
        WHEN Quantity < 0
        THEN Quantity * UnitPrice
        ELSE 0
    END), 2) AS negative_transaction_value

FROM cleaned_online_retail
WHERE StockCode = 'M';

SELECT
    CASE
        WHEN InvoiceNo LIKE 'C%' THEN 'Cancellation'
        ELSE 'Normal Invoice'
    END AS invoice_type,

    COUNT(*) AS total_records,

    SUM(Quantity) AS total_quantity,

    ROUND(
        SUM(Quantity * UnitPrice), 2
    ) AS transaction_value

FROM cleaned_online_retail
WHERE StockCode = 'M'
GROUP BY invoice_type;

CREATE OR REPLACE VIEW vw_retail_transactions AS

SELECT
    row_id,
    InvoiceNo,
    StockCode,
    Description,
    Quantity,
    InvoiceDate,
    UnitPrice,
    CustomerID,
    Country,

    ROUND(Quantity * UnitPrice, 2) AS transaction_value,

    CASE
        WHEN StockCode IN ('POST', 'DOT')
            THEN 'Postage'

        WHEN StockCode = 'M'
            THEN 'Manual Transaction'

        WHEN StockCode = 'D'
            THEN 'Discount'

        WHEN StockCode = 'S'
            THEN 'Samples'

        WHEN StockCode = 'AMAZONFEE'
            THEN 'Platform Fee'

        WHEN StockCode = 'CRUK'
            THEN 'Commission'

        WHEN StockCode = 'B'
            THEN 'Accounting Adjustment'

        WHEN StockCode = 'BANK CHARGES'
            THEN 'Bank Charges'

        WHEN StockCode = '23574'
            THEN 'Packing Charge'

        ELSE 'Merchandise'
    END AS transaction_category,

    CASE
        WHEN InvoiceNo LIKE 'C%'
            THEN 'Cancellation'
        ELSE 'Normal Invoice'
    END AS invoice_status

FROM cleaned_online_retail;

SELECT
    transaction_category,
    invoice_status,
    COUNT(*) AS total_records,
    ROUND(SUM(transaction_value), 2) AS total_value
FROM vw_retail_transactions
GROUP BY
    transaction_category,
    invoice_status
ORDER BY transaction_category;


CREATE OR REPLACE VIEW vw_retail_transactions AS

SELECT
    row_id,
    InvoiceNo,
    StockCode,
    Description,
    Quantity,
    InvoiceDate,
    UnitPrice,
    CustomerID,
    Country,

    ROUND(Quantity * UnitPrice, 2) AS transaction_value,

    CASE
        WHEN StockCode IN ('POST', 'DOT') THEN 'Postage'
        WHEN StockCode = 'M' THEN 'Manual Transaction'
        WHEN StockCode = 'D' THEN 'Discount'
        WHEN StockCode = 'S' THEN 'Samples'
        WHEN StockCode = 'AMAZONFEE' THEN 'Platform Fee'
        WHEN StockCode = 'CRUK' THEN 'Commission'
        WHEN StockCode = 'B' THEN 'Accounting Adjustment'
        WHEN StockCode = 'BANK CHARGES' THEN 'Bank Charges'
        WHEN StockCode = '23574' THEN 'Packing Charge'
        ELSE 'Merchandise'
    END AS transaction_category,

    CASE
        WHEN InvoiceNo LIKE 'C%' THEN 'Cancellation'
        ELSE 'Normal Invoice'
    END AS invoice_status

FROM cleaned_online_retail;

SELECT
    transaction_category,
    invoice_status,
    COUNT(*) AS total_records,
    ROUND(SUM(transaction_value), 2) AS total_value
FROM vw_retail_transactions
GROUP BY
    transaction_category,
    invoice_status
ORDER BY transaction_category;

SELECT
    invoice_status,
    COUNT(*) AS total_records,
    COUNT(DISTINCT InvoiceNo) AS total_invoices,
    SUM(Quantity) AS total_quantity,
    ROUND(SUM(transaction_value), 2) AS transaction_value
FROM vw_retail_transactions
WHERE transaction_category = 'Merchandise'
GROUP BY invoice_status;

SELECT
    invoice_status,
    COUNT(*) AS total_records,

    SUM(CASE
        WHEN UnitPrice = 0 THEN 1
        ELSE 0
    END) AS zero_price_records,

    SUM(CASE
        WHEN UnitPrice < 0 THEN 1
        ELSE 0
    END) AS negative_price_records,

    SUM(CASE
        WHEN Quantity < 0 AND InvoiceNo NOT LIKE 'C%' THEN 1
        ELSE 0
    END) AS non_cancellation_negative_quantity,

    ROUND(SUM(transaction_value), 2) AS transaction_value

FROM vw_retail_transactions
WHERE transaction_category = 'Merchandise'
GROUP BY invoice_status;

SELECT
    Description,
    COUNT(*) AS total_records,
    SUM(Quantity) AS total_quantity,
    COUNT(DISTINCT StockCode) AS unique_stockcodes
FROM vw_retail_transactions
WHERE transaction_category = 'Merchandise'
  AND UnitPrice = 0
GROUP BY Description
ORDER BY total_records DESC
LIMIT 20;

SELECT
    COUNT(*) AS total_records,

    SUM(CASE
        WHEN Quantity > 0 AND UnitPrice > 0 THEN 1
        ELSE 0
    END) AS positive_merchandise_records,

    SUM(CASE
        WHEN Quantity > 0 AND UnitPrice > 0
        THEN Quantity
        ELSE 0
    END) AS units_sold,

    ROUND(SUM(CASE
        WHEN Quantity > 0 AND UnitPrice > 0
        THEN transaction_value
        ELSE 0
    END), 2) AS gross_merchandise_sales,

    SUM(CASE
        WHEN UnitPrice = 0 THEN 1
        ELSE 0
    END) AS zero_price_records

FROM vw_retail_transactions
WHERE transaction_category = 'Merchandise'
  AND invoice_status = 'Normal Invoice';

  SELECT
    ROUND(SUM(
        CASE
            WHEN invoice_status = 'Normal Invoice'
             AND Quantity > 0
             AND UnitPrice > 0
            THEN transaction_value
            ELSE 0
        END
    ), 2) AS gross_merchandise_sales,

    ROUND(SUM(
        CASE
            WHEN invoice_status = 'Cancellation'
            THEN transaction_value
            ELSE 0
        END
    ), 2) AS cancellation_value,

    ROUND(SUM(
        CASE
            WHEN invoice_status = 'Normal Invoice'
             AND Quantity > 0
             AND UnitPrice > 0
            THEN transaction_value
            ELSE 0
        END
    ) + SUM(
        CASE
            WHEN invoice_status = 'Cancellation'
            THEN transaction_value
            ELSE 0
        END
    ), 2) AS net_merchandise_transaction_value

FROM vw_retail_transactions
WHERE transaction_category = 'Merchandise';

SELECT
    DATE_FORMAT(InvoiceDate, '%Y-%m') AS sales_month,
    COUNT(DISTINCT InvoiceNo) AS total_invoices,
    SUM(Quantity) AS units_sold,
    ROUND(SUM(transaction_value), 2) AS gross_sales
FROM vw_retail_transactions
WHERE transaction_category = 'Merchandise'
  AND invoice_status = 'Normal Invoice'
  AND Quantity > 0
  AND UnitPrice > 0
GROUP BY sales_month
ORDER BY sales_month;

SELECT
    DAYNAME(InvoiceDate) AS sales_day,
    DAYOFWEEK(InvoiceDate) AS day_number,
    COUNT(DISTINCT InvoiceNo) AS total_invoices,
    SUM(Quantity) AS units_sold,
    ROUND(SUM(transaction_value), 2) AS gross_sales
FROM vw_retail_transactions
WHERE transaction_category = 'Merchandise'
  AND invoice_status = 'Normal Invoice'
  AND Quantity > 0
  AND UnitPrice > 0
GROUP BY sales_day, day_number
ORDER BY day_number;

SELECT
    DAYNAME(InvoiceDate) AS sales_day,
    COUNT(*) AS total_records,
    COUNT(DISTINCT InvoiceNo) AS total_invoices,
    ROUND(SUM(transaction_value), 2) AS transaction_value
FROM vw_retail_transactions
WHERE DAYOFWEEK(InvoiceDate) = 7
GROUP BY sales_day;

SELECT
    COUNT(DISTINCT InvoiceNo) AS total_invoices,
    ROUND(SUM(transaction_value), 2) AS total_sales,
    ROUND(
        SUM(transaction_value) / COUNT(DISTINCT InvoiceNo),
        2
    ) AS average_order_value
FROM vw_retail_transactions
WHERE transaction_category = 'Merchandise'
  AND invoice_status = 'Normal Invoice'
  AND Quantity > 0
  AND UnitPrice > 0;

  SELECT
    DATE_FORMAT(InvoiceDate, '%Y-%m') AS sales_month,
    COUNT(DISTINCT InvoiceNo) AS total_invoices,
    ROUND(SUM(transaction_value), 2) AS total_sales,
    ROUND(
        SUM(transaction_value) / COUNT(DISTINCT InvoiceNo),
        2
    ) AS average_order_value
FROM vw_retail_transactions
WHERE transaction_category = 'Merchandise'
  AND invoice_status = 'Normal Invoice'
  AND Quantity > 0
  AND UnitPrice > 0
GROUP BY sales_month
ORDER BY sales_month;

SELECT
    HOUR(InvoiceDate) AS sales_hour,
    COUNT(DISTINCT InvoiceNo) AS total_invoices,
    SUM(Quantity) AS units_sold,
    ROUND(SUM(transaction_value), 2) AS gross_sales
FROM vw_retail_transactions
WHERE transaction_category = 'Merchandise'
  AND invoice_status = 'Normal Invoice'
  AND Quantity > 0
  AND UnitPrice > 0
GROUP BY sales_hour
ORDER BY sales_hour;

SELECT
    COUNT(DISTINCT CASE
        WHEN invoice_status = 'Normal Invoice'
        THEN InvoiceNo
    END) AS normal_invoices,

    COUNT(DISTINCT CASE
        WHEN invoice_status = 'Cancellation'
        THEN InvoiceNo
    END) AS cancelled_invoices,

    ROUND(
        COUNT(DISTINCT CASE
            WHEN invoice_status = 'Cancellation'
            THEN InvoiceNo
        END) * 100.0 /
        COUNT(DISTINCT InvoiceNo),
        2
    ) AS cancellation_rate
FROM vw_retail_transactions
WHERE transaction_category = 'Merchandise';

SELECT
    DATE_FORMAT(InvoiceDate, '%Y-%m') AS sales_month,

    COUNT(DISTINCT CASE
        WHEN invoice_status = 'Normal Invoice'
        THEN InvoiceNo
    END) AS normal_invoices,

    COUNT(DISTINCT CASE
        WHEN invoice_status = 'Cancellation'
        THEN InvoiceNo
    END) AS cancelled_invoices

FROM vw_retail_transactions
WHERE transaction_category = 'Merchandise'
GROUP BY sales_month
ORDER BY sales_month;

WITH monthly_sales AS (
    SELECT
        DATE_FORMAT(InvoiceDate, '%Y-%m') AS sales_month,
        SUM(transaction_value) AS total_sales
    FROM vw_retail_transactions
    WHERE transaction_category = 'Merchandise'
      AND invoice_status = 'Normal Invoice'
      AND Quantity > 0
      AND UnitPrice > 0
    GROUP BY DATE_FORMAT(InvoiceDate, '%Y-%m')
)

SELECT
    sales_month,
    ROUND(total_sales, 2) AS current_month_sales,

    ROUND(
        LAG(total_sales) OVER (ORDER BY sales_month),
        2
    ) AS previous_month_sales,

    ROUND(
        total_sales -
        LAG(total_sales) OVER (ORDER BY sales_month),
        2
    ) AS sales_difference,

    ROUND(
        (
            total_sales -
            LAG(total_sales) OVER (ORDER BY sales_month)
        ) * 100.0 /
        NULLIF(
            LAG(total_sales) OVER (ORDER BY sales_month),
            0
        ),
        2
    ) AS growth_percentage

FROM monthly_sales
ORDER BY sales_month;

SELECT
    StockCode,
    Description,
    SUM(Quantity) AS total_units_sold,
    ROUND(SUM(transaction_value), 2) AS total_sales
FROM vw_retail_transactions
WHERE transaction_category = 'Merchandise'
  AND invoice_status = 'Normal Invoice'
  AND Quantity > 0
  AND UnitPrice > 0
  AND Description IS NOT NULL
GROUP BY StockCode, Description
ORDER BY total_units_sold DESC
LIMIT 10;

SELECT
    StockCode,
    Description,
    SUM(Quantity) AS total_units_sold,
    ROUND(SUM(transaction_value), 2) AS total_sales
FROM vw_retail_transactions
WHERE transaction_category = 'Merchandise'
  AND invoice_status = 'Normal Invoice'
  AND Quantity > 0
  AND UnitPrice > 0
  AND Description IS NOT NULL
GROUP BY StockCode, Description
ORDER BY total_sales DESC
LIMIT 10;

SELECT
    StockCode,
    Description,
    SUM(Quantity) AS total_units_sold,
    ROUND(SUM(transaction_value), 2) AS total_sales
FROM vw_retail_transactions
WHERE transaction_category = 'Merchandise'
  AND invoice_status = 'Normal Invoice'
  AND Quantity > 0
  AND UnitPrice > 0
  AND Description IS NOT NULL
GROUP BY StockCode, Description
ORDER BY total_units_sold ASC
LIMIT 10;

SELECT
    DATE_FORMAT(InvoiceDate, '%Y-%m') AS sales_month,
    StockCode,
    Description,
    SUM(Quantity) AS total_units_sold,
    ROUND(SUM(transaction_value), 2) AS total_sales

FROM vw_retail_transactions

WHERE StockCode = '23843'
  AND transaction_category = 'Merchandise'
  AND invoice_status = 'Normal Invoice'
  AND Quantity > 0
  AND UnitPrice > 0

GROUP BY
    DATE_FORMAT(InvoiceDate, '%Y-%m'),
    StockCode,
    Description

ORDER BY sales_month;

SELECT
    InvoiceNo,
    InvoiceDate,
    CustomerID,
    Quantity,
    UnitPrice,
    ROUND(Quantity * UnitPrice, 2) AS transaction_value
FROM vw_retail_transactions
WHERE StockCode = '23843'
  AND transaction_category = 'Merchandise'
  AND invoice_status = 'Normal Invoice'
  AND Quantity > 0
  AND UnitPrice > 0
ORDER BY Quantity DESC;

SELECT
    InvoiceNo,
    StockCode,
    Description,
    Quantity,
    UnitPrice,
    ROUND(Quantity * UnitPrice, 2) AS transaction_value
FROM cleaned_online_retail
WHERE InvoiceNo = '581483'
ORDER BY Quantity DESC;

SELECT
    InvoiceNo,
    StockCode,
    Description,
    Quantity,
    UnitPrice,
    ROUND(Quantity * UnitPrice, 2) AS transaction_value
FROM cleaned_online_retail
WHERE InvoiceNo = '581483'
ORDER BY Quantity DESC;

SELECT
    CustomerID,
    COUNT(DISTINCT InvoiceNo) AS total_invoices,
    SUM(Quantity) AS total_units_purchased,
    ROUND(SUM(Quantity * UnitPrice), 2) AS total_transaction_value,
    MIN(InvoiceDate) AS first_purchase,
    MAX(InvoiceDate) AS last_purchase
FROM cleaned_online_retail
WHERE CustomerID = 16446
  AND InvoiceNo NOT LIKE 'C%'
GROUP BY CustomerID;

SELECT
    InvoiceNo,
    InvoiceDate,
    StockCode,
    Description,
    Quantity,
    UnitPrice,
    ROUND(Quantity * UnitPrice, 2) AS transaction_value
FROM cleaned_online_retail
WHERE CustomerID = 16446
  AND InvoiceNo NOT LIKE 'C%'
ORDER BY InvoiceDate;

SELECT
    StockCode,
    Description,
    SUM(Quantity) AS total_units_sold,
    ROUND(SUM(transaction_value), 2) AS total_sales
FROM vw_retail_transactions
WHERE transaction_category = 'Merchandise'
  AND invoice_status = 'Normal Invoice'
  AND Quantity > 0
  AND UnitPrice > 0
  AND Description IS NOT NULL
  AND InvoiceNo <> '581483'
GROUP BY StockCode, Description
ORDER BY total_units_sold DESC
LIMIT 10;

SELECT
    DATE_FORMAT(InvoiceDate, '%Y-%m') AS sales_month,
    StockCode,
    Description,
    SUM(Quantity) AS total_units_sold,
    ROUND(SUM(transaction_value), 2) AS total_sales
FROM vw_retail_transactions
WHERE StockCode = '23166'
  AND transaction_category = 'Merchandise'
  AND invoice_status = 'Normal Invoice'
  AND Quantity > 0
  AND UnitPrice > 0
GROUP BY
    DATE_FORMAT(InvoiceDate, '%Y-%m'),
    StockCode,
    Description
ORDER BY sales_month;

SELECT
    InvoiceNo,
    InvoiceDate,
    CustomerID,
    Quantity,
    UnitPrice,
    ROUND(Quantity * UnitPrice, 2) AS transaction_value
FROM vw_retail_transactions
WHERE StockCode = '23166'
  AND transaction_category = 'Merchandise'
  AND invoice_status = 'Normal Invoice'
  AND Quantity > 0
  AND UnitPrice > 0
ORDER BY Quantity DESC
LIMIT 10;

SELECT
    InvoiceNo,
    InvoiceDate,
    StockCode,
    Description,
    Quantity,
    UnitPrice,
    ROUND(Quantity * UnitPrice, 2) AS transaction_value
FROM cleaned_online_retail
WHERE CustomerID = 12346
ORDER BY InvoiceDate;

SELECT
    DATE_FORMAT(InvoiceDate, '%Y-%m') AS sales_month,
    SUM(Quantity) AS net_units_sold,
    ROUND(SUM(transaction_value), 2) AS net_sales
FROM vw_retail_transactions
WHERE StockCode = '23166'
  AND transaction_category = 'Merchandise'
  AND Quantity <> 0
  AND UnitPrice > 0
GROUP BY DATE_FORMAT(InvoiceDate, '%Y-%m')
ORDER BY sales_month;

SELECT
    DATE_FORMAT(InvoiceDate, '%Y-%m') AS sales_month,
    SUM(Quantity) AS net_units_sold,
    ROUND(SUM(transaction_value), 2) AS net_sales
FROM vw_retail_transactions
WHERE StockCode = '85099B'
  AND transaction_category = 'Merchandise'
  AND Quantity <> 0
  AND UnitPrice > 0
GROUP BY DATE_FORMAT(InvoiceDate, '%Y-%m')
ORDER BY sales_month;

SELECT
    StockCode,
    Description,
    COUNT(DISTINCT InvoiceNo) AS cancellation_invoices,
    ABS(SUM(Quantity)) AS cancelled_units,
    ROUND(ABS(SUM(transaction_value)), 2) AS cancellation_value
FROM vw_retail_transactions
WHERE transaction_category = 'Merchandise'
  AND invoice_status = 'Cancellation'
  AND Quantity < 0
  AND UnitPrice > 0
  AND Description IS NOT NULL
GROUP BY StockCode, Description
ORDER BY cancelled_units DESC
LIMIT 10;

SELECT
    StockCode,
    Description,
    ROUND(SUM(transaction_value), 2) AS total_sales,
    ROUND(
        SUM(transaction_value) * 100 /
        (
            SELECT SUM(transaction_value)
            FROM vw_retail_transactions
            WHERE transaction_category = 'Merchandise'
              AND invoice_status = 'Normal Invoice'
              AND Quantity > 0
              AND UnitPrice > 0
        ),
        2
    ) AS sales_contribution_pct
FROM vw_retail_transactions
WHERE transaction_category = 'Merchandise'
  AND invoice_status = 'Normal Invoice'
  AND Quantity > 0
  AND UnitPrice > 0
  AND Description IS NOT NULL
GROUP BY StockCode, Description
ORDER BY total_sales DESC
LIMIT 10;

SELECT
    StockCode,
    Description,
    SUM(Quantity) AS total_units_sold,
    ROUND(SUM(transaction_value), 2) AS total_sales,
    ROUND(
        SUM(transaction_value) / SUM(Quantity),
        2
    ) AS average_selling_price
FROM vw_retail_transactions
WHERE transaction_category = 'Merchandise'
  AND invoice_status = 'Normal Invoice'
  AND Quantity > 0
  AND UnitPrice > 0
  AND Description IS NOT NULL
GROUP BY StockCode, Description
HAVING SUM(Quantity) >= 100
ORDER BY average_selling_price DESC
LIMIT 10;

SELECT
    StockCode,
    Description,
    SUM(Quantity) AS total_units_sold,
    ROUND(SUM(transaction_value), 2) AS total_sales,
    ROUND(
        SUM(transaction_value) / SUM(Quantity),
        2
    ) AS average_selling_price

FROM vw_retail_transactions

WHERE transaction_category = 'Merchandise'
  AND invoice_status = 'Normal Invoice'
  AND Quantity > 0
  AND UnitPrice > 0
  AND Description IS NOT NULL
  AND StockCode <> 'C2'

GROUP BY StockCode, Description

HAVING SUM(Quantity) >= 100

ORDER BY average_selling_price ASC,
         total_units_sold DESC

LIMIT 10;

SELECT
    StockCode,
    Description,
    COUNT(*) AS total_records,
    SUM(Quantity) AS total_quantity,
    ROUND(SUM(transaction_value), 2) AS total_value,
    SUM(CASE
        WHEN invoice_status = 'Cancellation' THEN 1
        ELSE 0
    END) AS cancellation_records,
    SUM(CASE
        WHEN invoice_status = 'Normal Invoice' THEN 1
        ELSE 0
    END) AS normal_records

FROM vw_retail_transactions

WHERE StockCode = 'C2'

GROUP BY StockCode, Description;

CREATE OR REPLACE VIEW vw_retail_transactions AS
SELECT
    row_id,
    InvoiceNo,
    StockCode,
    Description,
    Quantity,
    InvoiceDate,
    UnitPrice,
    CustomerID,
    Country,
    ROUND(Quantity * UnitPrice, 2) AS transaction_value,

    CASE
        WHEN StockCode IN ('POST', 'DOT') THEN 'Postage'
        WHEN StockCode = 'C2' THEN 'Carriage Charge'
        WHEN StockCode = 'M' THEN 'Manual Transaction'
        WHEN StockCode = 'D' THEN 'Discount'
        WHEN StockCode = 'S' THEN 'Samples'
        WHEN StockCode = 'AMAZONFEE' THEN 'Platform Fee'
        WHEN StockCode = 'CRUK' THEN 'Commission'
        WHEN StockCode = 'B' THEN 'Accounting Adjustment'
        WHEN StockCode = 'BANK CHARGES' THEN 'Bank Charges'
        WHEN StockCode = '23574' THEN 'Packing Charge'
        ELSE 'Merchandise'
    END AS transaction_category,

    CASE
        WHEN InvoiceNo LIKE 'C%' THEN 'Cancellation'
        ELSE 'Normal Invoice'
    END AS invoice_status

FROM cleaned_online_retail;

SELECT
    transaction_category,
    COUNT(*) AS total_records,
    ROUND(SUM(transaction_value), 2) AS total_value
FROM vw_retail_transactions
WHERE transaction_category = 'Carriage Charge'
GROUP BY transaction_category;

SELECT
    CustomerID,
    COUNT(DISTINCT InvoiceNo) AS total_orders,
    SUM(Quantity) AS total_units_purchased,
    ROUND(SUM(transaction_value), 2) AS total_spending

FROM vw_retail_transactions

WHERE transaction_category = 'Merchandise'
  AND invoice_status = 'Normal Invoice'
  AND Quantity > 0
  AND UnitPrice > 0
  AND CustomerID IS NOT NULL

GROUP BY CustomerID

ORDER BY total_spending DESC

LIMIT 10;

SELECT
    CustomerID,
    COUNT(DISTINCT InvoiceNo) AS total_orders,
    SUM(Quantity) AS total_units_purchased,
    ROUND(SUM(transaction_value), 2) AS total_spending

FROM vw_retail_transactions

WHERE transaction_category = 'Merchandise'
  AND invoice_status = 'Normal Invoice'
  AND Quantity > 0
  AND UnitPrice > 0
  AND CustomerID IS NOT NULL

GROUP BY CustomerID

ORDER BY total_orders DESC

LIMIT 10;

SELECT
    CustomerID,
    COUNT(DISTINCT InvoiceNo) AS total_orders,
    ROUND(SUM(transaction_value), 2) AS total_spending,
    ROUND(
        SUM(transaction_value) /
        COUNT(DISTINCT InvoiceNo),
        2
    ) AS average_order_value

FROM vw_retail_transactions

WHERE transaction_category = 'Merchandise'
  AND invoice_status = 'Normal Invoice'
  AND Quantity > 0
  AND UnitPrice > 0
  AND CustomerID IS NOT NULL

GROUP BY CustomerID

HAVING COUNT(DISTINCT InvoiceNo) >= 5

ORDER BY average_order_value DESC

LIMIT 10;

SELECT
    CASE
        WHEN customer_orders = 1 THEN 'One-Time Customer'
        ELSE 'Repeat Customer'
    END AS customer_type,

    COUNT(*) AS total_customers

FROM (
    SELECT
        CustomerID,
        COUNT(DISTINCT InvoiceNo) AS customer_orders

    FROM vw_retail_transactions

    WHERE transaction_category = 'Merchandise'
      AND invoice_status = 'Normal Invoice'
      AND Quantity > 0
      AND UnitPrice > 0
      AND CustomerID IS NOT NULL

    GROUP BY CustomerID
) AS customer_summary

GROUP BY customer_type;

SELECT
    CASE
        WHEN total_spending < 1000 THEN 'Low Value'
        WHEN total_spending < 5000 THEN 'Medium Value'
        ELSE 'High Value'
    END AS customer_segment,
    COUNT(*) AS total_customers
FROM (
    SELECT
        CustomerID,
        SUM(transaction_value) AS total_spending
    FROM vw_retail_transactions
    WHERE transaction_category = 'Merchandise'
      AND invoice_status = 'Normal Invoice'
      AND Quantity > 0
      AND UnitPrice > 0
      AND CustomerID IS NOT NULL
    GROUP BY CustomerID
) AS customer_summary
GROUP BY customer_segment;

SELECT
    CustomerID,
    MAX(InvoiceDate) AS last_purchase_date,
    DATEDIFF(
        (SELECT MAX(InvoiceDate)
         FROM vw_retail_transactions
         WHERE transaction_category = 'Merchandise'),
        MAX(InvoiceDate)
    ) AS days_since_last_purchase
FROM vw_retail_transactions
WHERE transaction_category = 'Merchandise'
  AND invoice_status = 'Normal Invoice'
  AND Quantity > 0
  AND UnitPrice > 0
  AND CustomerID IS NOT NULL
GROUP BY CustomerID
ORDER BY days_since_last_purchase DESC
LIMIT 10;

SELECT
    CustomerID,
    DATEDIFF(
        (SELECT MAX(InvoiceDate)
         FROM vw_retail_transactions
         WHERE transaction_category = 'Merchandise'),
        MAX(InvoiceDate)
    ) AS Recency,

    COUNT(DISTINCT InvoiceNo) AS Frequency,

    ROUND(SUM(transaction_value), 2) AS Monetary

FROM vw_retail_transactions

WHERE transaction_category = 'Merchandise'
  AND invoice_status = 'Normal Invoice'
  AND Quantity > 0
  AND UnitPrice > 0
  AND CustomerID IS NOT NULL

GROUP BY CustomerID
ORDER BY Monetary DESC
LIMIT 10;

WITH customer_rfm AS (
    SELECT
        CustomerID,

        DATEDIFF(
            (SELECT MAX(InvoiceDate)
             FROM vw_retail_transactions
             WHERE transaction_category = 'Merchandise'),
            MAX(InvoiceDate)
        ) AS Recency,

        COUNT(DISTINCT InvoiceNo) AS Frequency,

        SUM(transaction_value) AS Monetary

    FROM vw_retail_transactions

    WHERE transaction_category = 'Merchandise'
      AND invoice_status = 'Normal Invoice'
      AND Quantity > 0
      AND UnitPrice > 0
      AND CustomerID IS NOT NULL

    GROUP BY CustomerID
),

rfm_scores AS (
    SELECT
        CustomerID,
        Recency,
        Frequency,
        ROUND(Monetary, 2) AS Monetary,

        NTILE(5) OVER (ORDER BY Recency DESC) AS R_Score,

        NTILE(5) OVER (ORDER BY Frequency ASC) AS F_Score,

        NTILE(5) OVER (ORDER BY Monetary ASC) AS M_Score

    FROM customer_rfm
)

SELECT *
FROM rfm_scores
LIMIT 10;

WITH customer_rfm AS (
    SELECT
        CustomerID,

        DATEDIFF(
            (SELECT MAX(InvoiceDate)
             FROM vw_retail_transactions
             WHERE transaction_category = 'Merchandise'),
            MAX(InvoiceDate)
        ) AS Recency,

        COUNT(DISTINCT InvoiceNo) AS Frequency,

        SUM(transaction_value) AS Monetary

    FROM vw_retail_transactions

    WHERE transaction_category = 'Merchandise'
      AND invoice_status = 'Normal Invoice'
      AND Quantity > 0
      AND UnitPrice > 0
      AND CustomerID IS NOT NULL

    GROUP BY CustomerID
),

rfm_scores AS (
    SELECT
        CustomerID,
        Recency,
        Frequency,
        ROUND(Monetary, 2) AS Monetary,

        NTILE(5) OVER (ORDER BY Recency DESC) AS R_Score,
        NTILE(5) OVER (ORDER BY Frequency ASC) AS F_Score,
        NTILE(5) OVER (ORDER BY Monetary ASC) AS M_Score

    FROM customer_rfm
)

SELECT
    CustomerID,
    Recency,
    Frequency,
    Monetary,
    R_Score,
    F_Score,
    M_Score,

    CONCAT(R_Score, F_Score, M_Score) AS RFM_Segment,

    R_Score + F_Score + M_Score AS RFM_Total_Score

FROM rfm_scores
ORDER BY RFM_Total_Score DESC
LIMIT 10;
WITH customer_rfm AS (
    SELECT
        CustomerID,

        DATEDIFF(
            (SELECT MAX(InvoiceDate)
             FROM vw_retail_transactions
             WHERE transaction_category = 'Merchandise'),
            MAX(InvoiceDate)
        ) AS Recency,

        COUNT(DISTINCT InvoiceNo) AS Frequency,

        SUM(transaction_value) AS Monetary

    FROM vw_retail_transactions

    WHERE transaction_category = 'Merchandise'
      AND invoice_status = 'Normal Invoice'
      AND Quantity > 0
      AND UnitPrice > 0
      AND CustomerID IS NOT NULL

    GROUP BY CustomerID
),

rfm_scores AS (
    SELECT
        CustomerID,

        NTILE(5) OVER (ORDER BY Recency DESC) AS R_Score,
        NTILE(5) OVER (ORDER BY Frequency ASC) AS F_Score,
        NTILE(5) OVER (ORDER BY Monetary ASC) AS M_Score

    FROM customer_rfm
)

SELECT
    CASE
        WHEN R_Score >= 4 AND F_Score >= 4 AND M_Score >= 4
            THEN 'Champions'

        WHEN R_Score >= 3 AND F_Score >= 4
            THEN 'Loyal Customers'

        WHEN R_Score >= 4 AND F_Score <= 2
            THEN 'Recent Customers'

        WHEN R_Score <= 2 AND F_Score >= 3
            THEN 'At Risk Customers'

        ELSE 'Others'
    END AS customer_segment,

    COUNT(*) AS total_customers

FROM rfm_scores

GROUP BY customer_segment
ORDER BY total_customers DESC;

SELECT
    StockCode,
    Description,
    ROUND(SUM(transaction_value), 2) AS product_sales
FROM vw_retail_transactions
WHERE transaction_category = 'Merchandise'
  AND invoice_status = 'Normal Invoice'
  AND Quantity > 0
  AND UnitPrice > 0
  AND Description IS NOT NULL
GROUP BY StockCode, Description
HAVING SUM(transaction_value) > (
    SELECT AVG(product_sales)
    FROM (
        SELECT
            StockCode,
            SUM(transaction_value) AS product_sales
        FROM vw_retail_transactions
        WHERE transaction_category = 'Merchandise'
          AND invoice_status = 'Normal Invoice'
          AND Quantity > 0
          AND UnitPrice > 0
          AND Description IS NOT NULL
        GROUP BY StockCode
    ) AS product_summary
)
ORDER BY product_sales DESC;

SELECT
    StockCode,
    Description,
    ROUND(SUM(transaction_value), 2) AS product_sales
FROM vw_retail_transactions
WHERE transaction_category = 'Merchandise'
  AND invoice_status = 'Normal Invoice'
  AND Quantity > 0
  AND UnitPrice > 0
  AND Description IS NOT NULL
GROUP BY StockCode, Description
HAVING SUM(transaction_value) > (
    SELECT AVG(product_sales)
    FROM (
        SELECT
            StockCode,
            SUM(transaction_value) AS product_sales
        FROM vw_retail_transactions
        WHERE transaction_category = 'Merchandise'
          AND invoice_status = 'Normal Invoice'
          AND Quantity > 0
          AND UnitPrice > 0
          AND Description IS NOT NULL
        GROUP BY StockCode
    ) AS product_summary
)
ORDER BY product_sales DESC;

SELECT
    StockCode,
    Description,
    ROUND(SUM(transaction_value), 2) AS product_sales
FROM vw_retail_transactions
WHERE transaction_category = 'Merchandise'
  AND invoice_status = 'Normal Invoice'
  AND Quantity > 0
  AND UnitPrice > 0
  AND Description IS NOT NULL
GROUP BY StockCode, Description
HAVING SUM(transaction_value) > (
    SELECT AVG(product_sales)
    FROM (
        SELECT
            StockCode,
            SUM(transaction_value) AS product_sales
        FROM vw_retail_transactions
        WHERE transaction_category = 'Merchandise'
          AND invoice_status = 'Normal Invoice'
          AND Quantity > 0
          AND UnitPrice > 0
          AND Description IS NOT NULL
        GROUP BY StockCode
    ) AS product_summary
)
ORDER BY product_sales DESC;

SELECT
    SUM(InvoiceNo IS NULL) AS InvoiceNo,
    SUM(StockCode IS NULL) AS StockCode,
    SUM(Description IS NULL) AS Description,
    SUM(Quantity IS NULL) AS Quantity,
    SUM(InvoiceDate IS NULL) AS InvoiceDate,
    SUM(UnitPrice IS NULL) AS UnitPrice,
    SUM(CustomerID IS NULL) AS CustomerID,
    SUM(Country IS NULL) AS Country
FROM cleaned_online_retail;
