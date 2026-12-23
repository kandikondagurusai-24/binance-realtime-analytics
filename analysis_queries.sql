
SELECT *
FROM market_summary
LIMIT 20;

SELECT timestamp, symbol, last_price, volume
FROM market_summary
ORDER BY timestamp DESC
LIMIT 10;

SELECT timestamp, avg_price, last_price, volume
FROM market_summary
WHERE symbol = 'BTCUSDT'
ORDER BY timestamp DESC
LIMIT 10;

SELECT symbol, AVG(avg_price) AS average_price
FROM market_summary
GROUP BY symbol;

SELECT symbol,
       MAX(high_price) AS highest_price,
       MIN(low_price)  AS lowest_price
FROM market_summary
GROUP BY symbol;

SELECT symbol,
       SUM(volume)      AS total_volume,
       SUM(trade_count) AS total_trades
FROM market_summary
GROUP BY symbol
ORDER BY total_volume DESC;

SELECT timestamp, symbol, trade_count
FROM market_summary
ORDER BY trade_count DESC
LIMIT 10;

SELECT timestamp, symbol, price_change_pct
FROM market_summary
WHERE price_change_pct > 0
ORDER BY price_change_pct DESC
LIMIT 10;

SELECT symbol, COUNT(*) AS total_records
FROM market_summary
GROUP BY symbol;

SELECT symbol, AVG(volume) AS average_volume
FROM market_summary
GROUP BY symbol
HAVING AVG(volume) > 10;
