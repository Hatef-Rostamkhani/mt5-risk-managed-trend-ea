#ifndef RISK_MANAGED_TREND_TRADE_MANAGER_MQH
#define RISK_MANAGED_TREND_TRADE_MANAGER_MQH

#include <Trade\Trade.mqh>
#include "RiskManager.mqh"
#include "Types.mqh"

class CTradeExecutor
  {
private:
   string            m_symbol;
   string            m_comment;
   CTrade            m_trade;
   CRiskManager      m_risk;

public:
                     CTradeExecutor(void)
     {
      m_symbol="";
      m_comment="RiskManagedTrendEA";
     }

   void              Configure(const string symbol,
                               const ulong magic,
                               const int deviation_points,
                               const double risk_percent,
                               const double max_volume,
                               const string comment)
     {
      m_symbol=symbol;
      m_comment=comment;
      m_trade.SetExpertMagicNumber(magic);
      m_trade.SetDeviationInPoints((ulong)MathMax(0,deviation_points));
      m_trade.SetTypeFillingBySymbol(symbol);
      m_trade.SetMarginMode();
      m_risk.Configure(symbol,risk_percent,max_volume);
     }

   double            MinimumStopDistance(void) const
     {
      return(m_risk.MinimumStopDistance());
     }

   bool              OpenSignal(const StrategySignal &signal,
                                const double atr_stop_multiplier,
                                const double atr_take_profit_multiplier,
                                string &reason)
     {
      if(signal.direction==SIGNAL_NONE)
        {
         reason="No actionable signal was supplied.";
         return(false);
        }
      if(signal.atr<=0.0)
        {
         reason="ATR is invalid for stop calculation.";
         return(false);
        }

      double ask=SymbolInfoDouble(m_symbol,SYMBOL_ASK);
      double bid=SymbolInfoDouble(m_symbol,SYMBOL_BID);
      if(ask<=0.0 || bid<=0.0)
        {
         reason="Bid or ask price is unavailable.";
         return(false);
        }

      double min_distance=m_risk.MinimumStopDistance();
      double stop_distance=MathMax(signal.atr*MathMax(0.1,atr_stop_multiplier),min_distance);
      double target_distance=0.0;
      if(atr_take_profit_multiplier>0.0)
         target_distance=MathMax(signal.atr*atr_take_profit_multiplier,min_distance);

      double entry=0.0;
      double stop_loss=0.0;
      double take_profit=0.0;
      ENUM_ORDER_TYPE order_type=ORDER_TYPE_BUY;

      if(signal.direction==SIGNAL_BUY)
        {
         entry=ask;
         stop_loss=entry-stop_distance;
         if(target_distance>0.0)
            take_profit=entry+target_distance;
         order_type=ORDER_TYPE_BUY;
        }
      else
        {
         entry=bid;
         stop_loss=entry+stop_distance;
         if(target_distance>0.0)
            take_profit=entry-target_distance;
         order_type=ORDER_TYPE_SELL;
        }

      entry=m_risk.NormalizePrice(entry);
      stop_loss=m_risk.NormalizePrice(stop_loss);
      if(take_profit>0.0)
         take_profit=m_risk.NormalizePrice(take_profit);

      if(!m_risk.ValidateStopDistances(signal.direction,entry,stop_loss,take_profit,reason))
         return(false);

      double volume=m_risk.CalculatePositionSize(entry,stop_loss,reason);
      if(volume<=0.0)
         return(false);

      if(!m_risk.CheckMargin(order_type,volume,entry,reason))
         return(false);

      bool sent=false;
      if(signal.direction==SIGNAL_BUY)
         sent=m_trade.Buy(volume,m_symbol,0.0,stop_loss,take_profit,m_comment);
      else
         sent=m_trade.Sell(volume,m_symbol,0.0,stop_loss,take_profit,m_comment);

      if(!sent)
        {
         reason=StringFormat("Trade request failed. retcode=%u, description=%s",
                             m_trade.ResultRetcode(),m_trade.ResultRetcodeDescription());
         return(false);
        }

      reason=StringFormat("%s order submitted. volume=%.2f, sl=%.5f, tp=%.5f, retcode=%u",
                          SignalDirectionToText(signal.direction),volume,stop_loss,take_profit,
                          m_trade.ResultRetcode());
      return(true);
     }
  };

#endif
