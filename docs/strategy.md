# Strategy Logic

## Objective

`RiskManagedTrendEA` is a trend-following Expert Advisor for MetaTrader 5. It converts a simple discretionary idea into deterministic MQL5 logic: trade in the direction of the higher-timeframe trend, confirm momentum, size risk consistently, and let ATR-based exits control downside.

## Signal Model

The EA evaluates signals only on a new closed bar of the configured signal timeframe.

Default setup:

- Symbol: `EURUSD`
- Timeframe: `H1`
- Fast EMA: `50`
- Slow EMA: `200`
- RSI: `14`
- ATR: `14`

Buy conditions:

- Fast EMA is above Slow EMA.
- Closed candle price is above Fast EMA.
- RSI is greater than or equal to `InpBuyRsiMin`.

Sell conditions:

- Fast EMA is below Slow EMA.
- Closed candle price is below Fast EMA.
- RSI is less than or equal to `InpSellRsiMax`.

If no setup is valid, the EA logs the reason and waits for the next signal bar.

## Risk and Exit Model

Position size is calculated from account equity:

```text
cash risk = equity * risk percent / 100
volume = cash risk / estimated loss per lot at stop loss
```

Stop loss and take profit are ATR-based:

```text
stop distance = ATR * InpAtrStopMultiplier
target distance = ATR * InpAtrTakeProfitMultiplier
```

The EA also validates broker minimum stop distance, volume step, minimum volume, maximum volume, and free margin before sending a trade request.

## Position Management

Open positions are managed on every tick:

- Break-even can move stop loss after the position reaches a configurable R multiple.
- ATR trailing stop can follow price after entry.
- Only positions matching the configured symbol and magic number are managed.

## Safety Filters

The EA includes:

- Spread filter.
- Optional server-time session filter.
- Daily equity loss guard.
- Maximum open positions per symbol/magic.
- Auto-trading and account permission checks.

## Design Constraints

The EA intentionally does not use martingale, grid averaging, hidden stop loss, or broker-specific assumptions. The goal is a defensible portfolio project that can be tested, reviewed, and extended.
