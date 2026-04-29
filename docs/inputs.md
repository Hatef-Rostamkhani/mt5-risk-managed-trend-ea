# Input Reference

## Core

| Input | Default | Description |
| --- | ---: | --- |
| `InpTradeSymbol` | `EURUSD` | Symbol to trade. Use an empty value to trade the chart symbol. |
| `InpSignalTimeframe` | `PERIOD_H1` | Timeframe used for signal calculation. |
| `InpMagicNumber` | `50721001` | Magic number used to isolate EA positions. |
| `InpAllowNewTrades` | `true` | Enables or disables new entries. Existing positions can still be managed. |
| `InpMaxOpenPositions` | `1` | Maximum number of managed open positions for the symbol and magic number. |
| `InpVerboseLogs` | `true` | Enables informational logs for rejected or skipped setups. |

## Signal

| Input | Default | Description |
| --- | ---: | --- |
| `InpFastEmaPeriod` | `50` | Fast EMA period. |
| `InpSlowEmaPeriod` | `200` | Slow EMA period. Must be greater than the fast EMA period. |
| `InpRsiPeriod` | `14` | RSI period. |
| `InpBuyRsiMin` | `52.0` | Minimum RSI value required for buy signals. |
| `InpSellRsiMax` | `48.0` | Maximum RSI value required for sell signals. |
| `InpAtrPeriod` | `14` | ATR period used for stops and trailing logic. |

## Risk

| Input | Default | Description |
| --- | ---: | --- |
| `InpRiskPercent` | `1.0` | Equity percentage risked per trade. |
| `InpMaxVolume` | `2.0` | Hard cap on position volume. |
| `InpAtrStopMultiplier` | `2.0` | ATR multiplier for stop-loss distance. |
| `InpAtrTakeProfitMultiplier` | `3.0` | ATR multiplier for take-profit distance. Set to `0` to disable fixed TP. |
| `InpUseBreakEven` | `true` | Enables break-even stop movement. |
| `InpBreakEvenTriggerR` | `1.0` | Profit threshold in R before break-even can trigger. |
| `InpBreakEvenOffsetPoints` | `2` | Offset beyond entry after break-even is triggered. |
| `InpUseTrailingStop` | `true` | Enables ATR trailing stop. |
| `InpTrailingAtrMultiplier` | `2.0` | ATR multiplier used for trailing stop distance. |

## Filters

| Input | Default | Description |
| --- | ---: | --- |
| `InpMaxSpreadPoints` | `20` | Maximum allowed spread in points. Set to `0` to disable. |
| `InpSlippagePoints` | `10` | Maximum trade deviation in points. |
| `InpUseSessionFilter` | `false` | Enables server-time session filtering. |
| `InpSessionStartHour` | `7` | Session start hour in broker server time. |
| `InpSessionEndHour` | `20` | Session end hour in broker server time. |
| `InpUseDailyLossGuard` | `true` | Blocks new entries after the daily equity loss limit is reached. |
| `InpDailyLossLimitPercent` | `3.0` | Daily equity loss limit from the first observed equity of the server day. |
