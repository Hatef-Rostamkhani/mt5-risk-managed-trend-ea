# Compile Results

Compilation was tested locally with:

```text
C:\Program Files\MetaTrader 5\MetaEditor64.exe
```

## Results

| File | Result |
| --- | --- |
| `Experts/RiskManagedTrendEA.mq5` | `0 errors, 0 warnings` |
| `Indicators/TrendRiskDashboard.mq5` | `0 errors, 0 warnings` |

## Manual Compile Command Pattern

From WSL, the compile command pattern is:

```bash
"/mnt/c/Program Files/MetaTrader 5/MetaEditor64.exe" /compile:"D:\Projects\mql5\Experts\RiskManagedTrendEA.mq5" /log:"D:\Projects\mql5\build_ea.log"
```

For normal MetaEditor usage:

1. Open MetaEditor.
2. Open the `.mq5` file.
3. Press `F7`.
4. Confirm that the Toolbox compile output shows `0 errors, 0 warnings`.
