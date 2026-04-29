#ifndef RISK_MANAGED_TREND_SIGNAL_ENGINE_MQH
#define RISK_MANAGED_TREND_SIGNAL_ENGINE_MQH

#include "Types.mqh"

class CSignalEngine
  {
private:
   string            m_symbol;
   ENUM_TIMEFRAMES   m_timeframe;
   int               m_fast_ema_period;
   int               m_slow_ema_period;
   int               m_rsi_period;
   int               m_atr_period;
   double            m_buy_rsi_min;
   double            m_sell_rsi_max;
   int               m_fast_handle;
   int               m_slow_handle;
   int               m_rsi_handle;
   int               m_atr_handle;

   bool              ReadBufferValue(const int handle,const int shift,double &value,string &reason) const
     {
      double buffer[];
      ArraySetAsSeries(buffer,true);
      ResetLastError();
      int copied=CopyBuffer(handle,0,shift,1,buffer);
      if(copied!=1)
        {
         reason=StringFormat("CopyBuffer failed. handle=%d, shift=%d, error=%d",
                             handle,shift,GetLastError());
         return(false);
        }
      value=buffer[0];
      return(true);
     }

public:
                     CSignalEngine(void)
     {
      m_symbol="";
      m_timeframe=PERIOD_H1;
      m_fast_ema_period=50;
      m_slow_ema_period=200;
      m_rsi_period=14;
      m_atr_period=14;
      m_buy_rsi_min=52.0;
      m_sell_rsi_max=48.0;
      m_fast_handle=INVALID_HANDLE;
      m_slow_handle=INVALID_HANDLE;
      m_rsi_handle=INVALID_HANDLE;
      m_atr_handle=INVALID_HANDLE;
     }

   bool              Configure(const string symbol,
                               const ENUM_TIMEFRAMES timeframe,
                               const int fast_ema_period,
                               const int slow_ema_period,
                               const int rsi_period,
                               const int atr_period,
                               const double buy_rsi_min,
                               const double sell_rsi_max,
                               string &reason)
     {
      m_symbol=symbol;
      m_timeframe=timeframe;
      m_fast_ema_period=fast_ema_period;
      m_slow_ema_period=slow_ema_period;
      m_rsi_period=rsi_period;
      m_atr_period=atr_period;
      m_buy_rsi_min=buy_rsi_min;
      m_sell_rsi_max=sell_rsi_max;

      if(m_fast_ema_period<2 || m_slow_ema_period<=m_fast_ema_period)
        {
         reason="EMA periods are invalid. Slow EMA must be greater than Fast EMA.";
         return(false);
        }
      if(m_rsi_period<2 || m_atr_period<2)
        {
         reason="RSI and ATR periods must be greater than one.";
         return(false);
        }

      Release();

      m_fast_handle=iMA(m_symbol,m_timeframe,m_fast_ema_period,0,MODE_EMA,PRICE_CLOSE);
      m_slow_handle=iMA(m_symbol,m_timeframe,m_slow_ema_period,0,MODE_EMA,PRICE_CLOSE);
      m_rsi_handle=iRSI(m_symbol,m_timeframe,m_rsi_period,PRICE_CLOSE);
      m_atr_handle=iATR(m_symbol,m_timeframe,m_atr_period);

      if(m_fast_handle==INVALID_HANDLE || m_slow_handle==INVALID_HANDLE ||
         m_rsi_handle==INVALID_HANDLE || m_atr_handle==INVALID_HANDLE)
        {
         reason=StringFormat("Failed to create indicator handles. error=%d",GetLastError());
         return(false);
        }

      reason="";
      return(true);
     }

   void              Release(void)
     {
      if(m_fast_handle!=INVALID_HANDLE)
         IndicatorRelease(m_fast_handle);
      if(m_slow_handle!=INVALID_HANDLE)
         IndicatorRelease(m_slow_handle);
      if(m_rsi_handle!=INVALID_HANDLE)
         IndicatorRelease(m_rsi_handle);
      if(m_atr_handle!=INVALID_HANDLE)
         IndicatorRelease(m_atr_handle);

      m_fast_handle=INVALID_HANDLE;
      m_slow_handle=INVALID_HANDLE;
      m_rsi_handle=INVALID_HANDLE;
      m_atr_handle=INVALID_HANDLE;
     }

   bool              GetAtr(const int shift,double &atr,string &reason) const
     {
      return(ReadBufferValue(m_atr_handle,shift,atr,reason));
     }

   bool              Evaluate(StrategySignal &signal,string &reason) const
     {
      ResetStrategySignal(signal);

      int bars=Bars(m_symbol,m_timeframe);
      int required_bars=MathMax(m_slow_ema_period,MathMax(m_rsi_period,m_atr_period))+5;
      if(bars<required_bars)
        {
         reason=StringFormat("Not enough bars for signal calculation. bars=%d, required=%d",
                             bars,required_bars);
         signal.reason=reason;
         return(false);
        }

      if(!ReadBufferValue(m_fast_handle,1,signal.fast_ema,reason))
         return(false);
      if(!ReadBufferValue(m_slow_handle,1,signal.slow_ema,reason))
         return(false);
      if(!ReadBufferValue(m_rsi_handle,1,signal.rsi,reason))
         return(false);
      if(!ReadBufferValue(m_atr_handle,1,signal.atr,reason))
         return(false);

      signal.close_price=iClose(m_symbol,m_timeframe,1);
      signal.bar_time=iTime(m_symbol,m_timeframe,1);

      if(signal.fast_ema==EMPTY_VALUE || signal.slow_ema==EMPTY_VALUE ||
         signal.rsi==EMPTY_VALUE || signal.atr==EMPTY_VALUE || signal.atr<=0.0)
        {
         reason="Indicator values are not ready.";
         signal.reason=reason;
         return(false);
        }

      bool bullish_trend=(signal.fast_ema>signal.slow_ema && signal.close_price>signal.fast_ema);
      bool bearish_trend=(signal.fast_ema<signal.slow_ema && signal.close_price<signal.fast_ema);

      if(bullish_trend && signal.rsi>=m_buy_rsi_min)
        {
         signal.direction=SIGNAL_BUY;
         signal.reason=StringFormat("Bullish trend confirmed. fast_ema=%.5f, slow_ema=%.5f, rsi=%.2f",
                                    signal.fast_ema,signal.slow_ema,signal.rsi);
        }
      else if(bearish_trend && signal.rsi<=m_sell_rsi_max)
        {
         signal.direction=SIGNAL_SELL;
         signal.reason=StringFormat("Bearish trend confirmed. fast_ema=%.5f, slow_ema=%.5f, rsi=%.2f",
                                    signal.fast_ema,signal.slow_ema,signal.rsi);
        }
      else
        {
         signal.direction=SIGNAL_NONE;
         signal.reason=StringFormat("No valid setup. close=%.5f, fast_ema=%.5f, slow_ema=%.5f, rsi=%.2f",
                                    signal.close_price,signal.fast_ema,signal.slow_ema,signal.rsi);
        }

      reason=signal.reason;
      return(true);
     }
  };

#endif
