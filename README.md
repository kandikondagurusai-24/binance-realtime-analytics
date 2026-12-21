# Real-Time Market Analytics Dashboard

An end-to-end real-time analytics project: live trade data streams from
Binance, gets cleaned and aggregated in Python, stored for SQL analysis,
and pushed to a Power BI dashboard that updates automatically.

## Architecture

```
Binance WebSocket (live trades, no API key)
        |
        v
Python script (clean + aggregate every 60 seconds)
        |
        +--> market_summary.csv / MySQL  --> SQL analysis
        |
        +--> Power BI streaming dataset  --> live dashboard
```

## How to run

1. Install dependencies:
   ```
   pip install websockets requests
   ```
2. Start the stream:
   ```
   python binance_stream.py
   ```
   Every 60 seconds it prints a summary per coin (BTC, ETH, BNB) and
   appends it to `market_summary.csv`.
3. Load `market_summary.csv` into MySQL: run `setup_mysql.sql` first
   (creates the table and loads the CSV), then `analysis_queries.sql`.

## What success looks like

- Within seconds: `Connected to Binance live stream. Collecting trades...`
- After the first full 60 seconds: one summary row each for BTCUSDT,
  ETHUSDT and BNBUSDT, and `market_summary.csv` appears next to the script.
- Leave it running 30-60 minutes before the SQL/Power BI steps, so you
  have enough rows for moving averages and hourly rankings.

## If something goes wrong

- `ModuleNotFoundError: websockets` -> run `pip install -r requirements.txt`
  in the same folder, then start the script again.
- Connected but no rows yet -> wait a full 60 seconds; rows are written
  once per minute, not per trade.
- MySQL refuses the CSV load -> see the notes inside `setup_mysql.sql`
  (enable `local_infile`, or use Workbench's Table Data Import Wizard).

## Power BI live dashboard setup

1. Go to app.powerbi.com and open your workspace.
2. Create a **Streaming dataset** with API as the source.
3. Add fields: `timestamp` (DateTime), `symbol` (Text),
   `avg_price`, `high_price`, `low_price`, `last_price`, `volume`,
   `trade_count`, `price_change_pct` (all Number).
4. Turn **Historic data analysis = On** so you can build reports.
5. Copy the **Push URL** Power BI gives you.
6. Set it as an environment variable and restart the script:
   - Windows: `set POWERBI_PUSH_URL=<your push url>`
   - Mac/Linux: `export POWERBI_PUSH_URL="<your push url>"`
7. Build the dashboard:
   - KPI cards: last price, 1-hour price change %, total volume,
     trades per minute
   - Line chart: avg_price over time, split by symbol
   - Bar chart: volume by symbol
   - Slicer: symbol
   The tiles refresh automatically as new rows are pushed.

## Key findings (fill in from your own run)

- Busiest trading minute observed: ___
- Coin with the highest volatility (high-low range): ___
- How volume relates to price movement: ___

## Interview pitch (30 seconds)

"I built an end-to-end real-time analytics system. Live trade data
streams from Binance into a Python pipeline that cleans and aggregates
it every minute, stores it for SQL analysis, and pushes it to a Power
BI dashboard that updates automatically. It shows current prices,
volume, and volatility for BTC, ETH, and BNB, so an operations or
trading team can spot unusual market activity instantly."
