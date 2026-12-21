"""
Real-Time Market Analytics - Binance live trade stream
------------------------------------------------------
Connects to Binance public WebSocket (no API key needed),
collects live trades for BTC/ETH/BNB, aggregates them every
60 seconds, saves the summary to market_summary.csv, and
optionally pushes each summary row to a Power BI streaming
dataset so the dashboard updates automatically.

Setup:
    pip install websockets requests
    python binance_stream.py

Optional Power BI push:
    Set the environment variable POWERBI_PUSH_URL to the push
    URL from your Power BI streaming dataset, then run again.
"""

import asyncio
import csv
import json
import os
from collections import defaultdict
from datetime import datetime, timezone

import requests
import websockets

SYMBOLS = ["btcusdt", "ethusdt", "bnbusdt"]
STREAM_URL = (
    "wss://data-stream.binance.vision:443/stream?streams="
    + "/".join(f"{s}@trade" for s in SYMBOLS)
)
CSV_FILE = "market_summary.csv"
PUSH_URL = os.environ.get("POWERBI_PUSH_URL", "")
AGGREGATE_SECONDS = 60

# trades[symbol] = list of (price, quantity)
trades = defaultdict(list)


def summarise(symbol, rows):
    prices = [p for p, _ in rows]
    volume = sum(q for _, q in rows)
    first, last = prices[0], prices[-1]
    return {
        "timestamp": datetime.now(timezone.utc).isoformat(),
        "symbol": symbol.upper(),
        "avg_price": round(sum(prices) / len(prices), 4),
        "high_price": max(prices),
        "low_price": min(prices),
        "last_price": last,
        "volume": round(volume, 6),
        "trade_count": len(rows),
        "price_change_pct": round((last - first) / first * 100, 4) if first else 0,
    }


def save_and_push(summary_rows):
    write_header = not os.path.exists(CSV_FILE)
    with open(CSV_FILE, "a", newline="") as f:
        writer = csv.DictWriter(f, fieldnames=list(summary_rows[0].keys()))
        if write_header:
            writer.writeheader()
        writer.writerows(summary_rows)

    for row in summary_rows:
        print(row, flush=True)

    if PUSH_URL:
        try:
            resp = requests.post(PUSH_URL, json=summary_rows, timeout=10)
            print("Power BI push status:", resp.status_code)
        except requests.RequestException as exc:
            print("Power BI push failed:", exc)


async def aggregator():
    while True:
        await asyncio.sleep(AGGREGATE_SECONDS)
        rows = []
        for symbol, data in list(trades.items()):
            if data:
                rows.append(summarise(symbol, data))
                trades[symbol] = []
        if rows:
            save_and_push(rows)


async def listener():
    while True:  # auto-reconnect if the connection drops
        try:
            async with websockets.connect(STREAM_URL) as ws:
                print("Connected to Binance live stream. Collecting trades...", flush=True)
                async for message in ws:
                    payload = json.loads(message)
                    data = payload.get("data", {})
                    symbol = data.get("s", "").lower()
                    price = float(data.get("p", 0))
                    qty = float(data.get("q", 0))
                    if symbol and price > 0 and qty > 0:  # basic cleaning
                        trades[symbol].append((price, qty))
        except Exception as exc:
            print("Connection lost, reconnecting in 5s:", exc)
            await asyncio.sleep(5)


async def main():
    await asyncio.gather(listener(), aggregator())


if __name__ == "__main__":
    asyncio.run(main())
