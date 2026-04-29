# Testing Guide

## Compile Test

Compile both files in MetaEditor:

- `Experts/RiskManagedTrendEA.mq5`
- `Indicators/TrendRiskDashboard.mq5`

Expected result:

- `0 errors`
- Warnings should be reviewed and fixed if they indicate unsafe conversion or unused trade logic.

## Strategy Tester Smoke Test

Use this as the first validation pass:

- Expert: `RiskManagedTrendEA`
- Symbol: `EURUSD`
- Timeframe: `H1`
- Period: last 1 year
- Model: `Every tick based on real ticks` when available
- Deposit: `10000`
- Preset: `presets/EURUSD_H1_Balanced.set`
- Optimization: disabled

Acceptance criteria:

- The EA initializes successfully.
- Trades, if any, include stop loss.
- Position volume respects the configured risk percent and broker lot step.
- No positions from other symbols or magic numbers are modified.
- Journal logs explain skipped signals or blocked entries.

## Visual Mode Test

Run the same setup in visual mode and add `TrendRiskDashboard` to the chart.

Acceptance criteria:

- Fast and Slow EMA lines display correctly.
- Dashboard bias matches EMA and RSI state.
- The EA only evaluates entries on new signal bars.
- Break-even and trailing stop changes are visible on open positions.

## Spread Stress Scenario

Set `InpMaxSpreadPoints` to a very low value, such as `1`.

Acceptance criteria:

- New entries are blocked when spread is higher than the limit.
- Existing managed positions still receive trailing and break-even updates.
- Journal logs include the spread rejection reason.

## Session Filter Scenario

Enable `InpUseSessionFilter` and choose a session outside the current server hour.

Acceptance criteria:

- New entries are blocked outside the configured session.
- The log includes the server hour and allowed session range.

## Risk Sizing Scenario

Run two tests with the same settings:

- Deposit: `1000`
- Deposit: `100000`

Acceptance criteria:

- Lot size changes proportionally with equity.
- Lot size does not exceed `InpMaxVolume`.
- Trades are rejected cleanly if calculated volume is below broker minimum.

## Backtest Report Checklist

Record these values after each meaningful run:

- Net profit
- Equity drawdown
- Balance drawdown
- Profit factor
- Win rate
- Total trades
- Average trade
- Largest loss
- Notes about market period and spread assumptions
