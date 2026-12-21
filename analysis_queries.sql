-- Real-Time Market Analytics: SQL analysis queries
-- Load market_summary.csv into a table named market_summary first.
-- Columns: timestamp, symbol, avg_price, high_price, low_price,
--          last_price, volume, trade_count, price_change_pct

-- 1. Latest price per coin
SELECT symbol, last_price, timestamp
FROM market_summary
WHERE (symbol, timestamp) IN (
    SELECT symbol, MAX(timestamp) FROM market_summary GROUP BY symbol
);

-- 2. Which coin moved the most in the last hour?
SELECT symbol,
       ROUND(AVG(price_change_pct), 4) AS avg_change_pct,
       ROUND(SUM(volume), 2)           AS total_volume,
       SUM(trade_count)                AS total_trades
FROM market_summary
WHERE timestamp >= NOW() - INTERVAL 1 HOUR
GROUP BY symbol
ORDER BY ABS(avg_change_pct) DESC;

-- 3. Busiest minute (highest trade count)
SELECT timestamp, symbol, trade_count, volume
FROM market_summary
ORDER BY trade_count DESC
LIMIT 10;

-- 4. 15-minute moving average price per coin (window function)
SELECT timestamp, symbol, avg_price,
       ROUND(AVG(avg_price) OVER (
           PARTITION BY symbol
           ORDER BY timestamp
           ROWS BETWEEN 14 PRECEDING AND CURRENT ROW
       ), 4) AS moving_avg_15m
FROM market_summary
ORDER BY symbol, timestamp;

-- 5. Volatility: average high-low range per coin
SELECT symbol,
       ROUND(AVG(high_price - low_price), 4) AS avg_range,
       ROUND(MAX(high_price - low_price), 4) AS max_range
FROM market_summary
GROUP BY symbol;

-- 6. Rank coins by total volume each hour
SELECT DATE_FORMAT(timestamp, '%Y-%m-%d %H:00') AS hour_bucket,
       symbol,
       ROUND(SUM(volume), 2) AS hourly_volume,
       RANK() OVER (
           PARTITION BY DATE_FORMAT(timestamp, '%Y-%m-%d %H:00')
           ORDER BY SUM(volume) DESC
       ) AS volume_rank
FROM market_summary
GROUP BY hour_bucket, symbol
ORDER BY hour_bucket, volume_rank;
