# MT5 Risk-Managed Trend Expert Advisor Portfolio

This repository is a portfolio-ready MetaTrader 5 project that demonstrates Expert Advisor architecture, signal design, order execution, position management, risk controls, and backtest documentation in MQL5.

The default configuration targets `EURUSD` on `H1`. It is designed as a clean sample project, not as a promise of trading profitability.

## Project Contents

```text
Experts/RiskManagedTrendEA.mq5          Main Expert Advisor
Include/RiskManagedTrendEA/             Shared MQL5 modules
Indicators/TrendRiskDashboard.mq5       Companion visual indicator
presets/*.set                           Example Strategy Tester input presets
docs/                                   Strategy, inputs, testing, and resume notes
reports/backtest-report-template.md     Backtest reporting template
tools/parse_mt5_report.py               Optional report summary helper
```

## Features

- EMA trend filter with RSI momentum confirmation.
- ATR-based stop loss, take profit, break-even, and trailing stop.
- Risk-per-trade position sizing using account equity and symbol tick value.
- Spread filter, optional session filter, daily loss guard, max-position cap, and magic-number isolation.
- Broker volume-step, minimum-volume, stop-distance, and margin validation.
- Modular code layout for signal, risk, execution, filters, logging, and position management.
- Portfolio documentation and realistic backtest reporting workflow.

## Quick Start

1. Open MetaTrader 5.
2. Go to `File -> Open Data Folder`.
3. Copy these project folders into the terminal data folder:
   - `Experts`
   - `Include`
   - `Indicators`
   - `presets`
4. Open `MetaEditor`.
5. Compile:
   - `Experts/RiskManagedTrendEA.mq5`
   - `Indicators/TrendRiskDashboard.mq5`
6. In Strategy Tester, select `RiskManagedTrendEA`, symbol `EURUSD`, timeframe `H1`.
7. Load one of the files from `presets/`.
8. Run a backtest and document the result using `reports/backtest-report-template.md`.

## Recommended Backtest Setup

- Symbol: `EURUSD`
- Timeframe: `H1`
- Model: `Every tick based on real ticks` when available
- Period: last 1-3 years
- Initial deposit: 10,000 USD
- Leverage: broker default
- Optimization: disabled for the first smoke test

## Important Notes

- This is an engineering portfolio project, not investment advice.
- The EA avoids martingale, grid recovery, and unrealistic profit claims.
- Real-money usage requires forward testing, broker-specific validation, and risk review.
