# Retail Sales and Customer Analytics

Open `Retail Sales and Customer Analytics.pbip` in Power BI Desktop. Keep the `.Report` and `.SemanticModel` folders alongside it. Refresh the report to load the embedded sample rows on first open.

To load your SQL results, export a UTF-8 comma-separated file with one row per invoice line and these headers:

```csv
InvoiceNo,StockCode,Description,Quantity,InvoiceDate,UnitPrice,CustomerID,Country
```

Use a timestamp such as `2011-12-01 13:45:00`. Keep any cleaning rules from your SQL analysis in the export. In Power BI Desktop, use **Home → Transform data → Edit parameters**, set `CsvPath` to the full file path, and refresh. An empty `CsvPath` loads the sample data.

Gross sales are in GBP and exclude cancellations, returns, and nonpositive unit prices. Orders count distinct invoice numbers. The customer visuals use identified customers only. Repeat customers have at least two distinct orders within the selected filters. Products are grouped by description.

The RFM chart uses illustrative rules applied in order. At risk means the customer's last order was more than 90 days before the latest selected transaction. High value means at least three orders and at least £500 of spend. Returning means at least two orders. Other identified customers are one-time customers.
