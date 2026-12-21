-- Real-Time Market Analytics: beginner-level SQL queries
-- Load market_summary.csv into a table named market_summary first
-- (run setup_mysql.sql).
-- Columns: timestamp, symbol, avg_price, high_price, low_price,
--          last_price, volume, trade_count, price_change_pct

-- 1. See all the data (first 20 rows)
SELECT *
FROM market_summary
LIMIT 20;

-- 2. Latest records first
SELECT timestamp, symbol, last_price, volume
FROM market_summary
ORDER BY timestamp DESC
LIMIT 10;

-- 3. Only Bitcoin records
SELECT timestamp, avg_price, last_price, volume
FROM market_summary
WHERE symbol = 'BTCUSDT'
ORDER BY timestamp DESC
LIMIT 10;

-- 4. Average price of each coin
SELECT symbol, AVG(avg_price) AS average_price
FROM market_summary
GROUP BY symbol;

-- 5. Highest and lowest price of each coin
SELECT symbol,
       MAX(high_price) AS highest_price,
       MIN(low_price)  AS lowest_price
FROM market_summary
GROUP BY symbol;

-- 6. Total volume and total trades of each coin
SELECT symbol,
       SUM(volume)      AS total_volume,
       SUM(trade_count) AS total_trades
FROM market_summary
GROUP BY symbol
ORDER BY total_volume DESC;

-- 7. Busiest minutes (most trades)
SELECT timestamp, symbol, trade_count
FROM market_summary
ORDER BY trade_count DESC
LIMIT 10;

-- 8. Minutes where the price went up
SELECT timestamp, symbol, price_change_pct
FROM market_summary
WHERE price_change_pct > 0
ORDER BY price_change_pct DESC
LIMIT 10;

-- 9. How many records for each coin
SELECT symbol, COUNT(*) AS total_records
FROM market_summary
GROUP BY symbol;

-- 10. Coins with average volume above 10
SELECT symbol, AVG(volume) AS average_volume
FROM market_summary
GROUP BY symbol
HAVING AVG(volume) > 10;
