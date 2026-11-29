CREATE DATABASE retail_analytics;
USE retail_analytics;
SELECT DATABASE();
CREATE TABLE raw_online_retail (
    row_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    InvoiceNo VARCHAR(20),
    StockCode VARCHAR(20),
    Description TEXT,
    Quantity INT,
    InvoiceDate DATETIME,
    UnitPrice DECIMAL(10,2),
    CustomerID BIGINT NULL,
    Country VARCHAR(100)
);
SHOW TABLES;
DESCRIBE raw_online_retail;

ALTER TABLE raw_online_retail
MODIFY CustomerID VARCHAR(20) NULL;
