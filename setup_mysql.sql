-- Run this once in MySQL before analysis_queries.sql
CREATE DATABASE IF NOT EXISTS realtime_project;
USE realtime_project;

CREATE TABLE IF NOT EXISTS market_summary (
    timestamp        DATETIME,
    symbol           VARCHAR(20),
    avg_price        DECIMAL(18,4),
    high_price       DECIMAL(18,4),
    low_price        DECIMAL(18,4),
    last_price       DECIMAL(18,4),
    volume           DECIMAL(18,6),
    trade_count      INT,
    price_change_pct DECIMAL(10,4)
);

-- Load the CSV the Python script creates.
-- Change the path to where market_summary.csv is on your computer.
-- If MySQL blocks LOAD DATA LOCAL, enable it: SET GLOBAL local_infile = 1;
-- (or use MySQL Workbench: right-click table > Table Data Import Wizard)
LOAD DATA LOCAL INFILE 'market_summary.csv'
INTO TABLE market_summary
FIELDS TERMINATED BY ','
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(@ts, symbol, avg_price, high_price, low_price, last_price, volume, trade_count, price_change_pct)
SET timestamp = STR_TO_DATE(LEFT(@ts, 19), '%Y-%m-%dT%H:%i:%s');

SELECT COUNT(*) AS rows_loaded FROM market_summary;
