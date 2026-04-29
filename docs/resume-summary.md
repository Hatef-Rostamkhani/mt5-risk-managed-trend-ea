# Resume Summary

## Project Title

Risk-Managed Trend Expert Advisor for MetaTrader 5

## Short Description

Designed and implemented a modular MQL5 Expert Advisor for MetaTrader 5 using EMA trend filtering, RSI momentum confirmation, ATR-based exits, dynamic risk-per-trade sizing, broker constraint validation, and structured backtest documentation.

## Resume Bullets

- Built a MetaTrader 5 Expert Advisor in MQL5 with modular signal, risk, trade execution, market filter, and position management components.
- Implemented EMA/RSI/ATR strategy logic with new-bar execution, magic-number isolation, spread filtering, session filtering, and daily loss protection.
- Added equity-based lot sizing with broker volume-step, stop-distance, tick-value, and margin validation before order submission.
- Developed a companion custom indicator for chart-level trend and risk visualization.
- Documented strategy assumptions, input parameters, testing scenarios, and backtest reporting workflow for portfolio presentation.

## Technical Keywords

MQL5, MetaTrader 5, Expert Advisor, Algo Trading, Strategy Tester, EMA, RSI, ATR, Risk Management, Position Sizing, Backtesting, Trade Execution, Custom Indicator

## Interview Talking Points

- Why the EA evaluates only closed bars instead of current forming candles.
- How risk-per-trade sizing is calculated from stop-loss distance and tick value.
- How the EA avoids managing positions from other strategies by checking symbol and magic number.
- Why broker constraints must be validated before order submission.
- How backtest results should be reported without overstating profitability.
