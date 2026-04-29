#ifndef RISK_MANAGED_TREND_TYPES_MQH
#define RISK_MANAGED_TREND_TYPES_MQH

enum ENUM_SIGNAL_DIRECTION
  {
   SIGNAL_SELL=-1,
   SIGNAL_NONE=0,
   SIGNAL_BUY=1
  };

struct StrategySignal
  {
   ENUM_SIGNAL_DIRECTION direction;
   datetime              bar_time;
   double                close_price;
   double                fast_ema;
   double                slow_ema;
   double                rsi;
   double                atr;
   string                reason;
  };

void ResetStrategySignal(StrategySignal &signal)
  {
   signal.direction=SIGNAL_NONE;
   signal.bar_time=0;
   signal.close_price=0.0;
   signal.fast_ema=0.0;
   signal.slow_ema=0.0;
   signal.rsi=0.0;
   signal.atr=0.0;
   signal.reason="";
  }

string SignalDirectionToText(const ENUM_SIGNAL_DIRECTION direction)
  {
   if(direction==SIGNAL_BUY)
      return("BUY");
   if(direction==SIGNAL_SELL)
      return("SELL");
   return("NONE");
  }

#endif
