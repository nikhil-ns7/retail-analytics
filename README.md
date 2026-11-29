# Retail Sales and Customer Analytics

A MySQL analysis of online retail transactions and a Power BI report for exploring sales, products, markets, and customer behavior.

## Dashboard

The report tracks gross sales, orders, customers, average order value, and repeat customer rate. It shows monthly sales, the top five products, sales by country and hour, customer retention, and RFM segments. Month and country slicers filter the report.

![Retail Power BI dashboard with KPI cards, sales charts, customer retention, and RFM segments](docs/images/retail-overview.png)

*Sample data with July 2011 selected.*

## MySQL project

Use MySQL 8.0 and run the scripts in order against a fresh `retail_analytics` schema.

1. [Create the database and raw table](sql/01_create_schema.sql).
2. [Import, inspect, and deduplicate the transactions](sql/02_import_and_clean.sql). Set the `LOAD DATA LOCAL INFILE` path to your copy of `Online Retail.csv`. The import expects Latin-1 text, Windows line endings, and timestamps such as `01/12/10 08:26`. MySQL and its client must support local file imports.
3. [Run the exploratory and business analysis queries](sql/03_retail_analysis.sql). The script builds the retail transaction view and includes queries for sales trends, country and product performance, repeat customers, and RFM segmentation. The view is revised as the analysis progresses.

The repository contains SQL scripts and the editable report. The raw dataset is stored separately.

## Power BI report

Open the [Power BI project](Power%20BI/Retail%20Sales%20and%20Customer%20Analytics.pbip) in Power BI Desktop. It starts with sample data. See the [report setup instructions](Power%20BI/README.md) to connect a cleaned SQL export.
