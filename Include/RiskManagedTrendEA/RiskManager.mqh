#ifndef RISK_MANAGED_TREND_RISK_MANAGER_MQH
#define RISK_MANAGED_TREND_RISK_MANAGER_MQH

#include "Types.mqh"

class CRiskManager
  {
private:
   string            m_symbol;
   double            m_risk_percent;
   double            m_max_volume;

   int               VolumeDigits(const double step) const
     {
      if(step<=0.0)
         return(2);

      double value=step;
      int digits=0;
      while(digits<8 && MathAbs(value-MathRound(value))>0.00000001)
        {
         value*=10.0;
         digits++;
        }
      return(digits);
     }

public:
                     CRiskManager(void)
     {
      m_symbol="";
      m_risk_percent=1.0;
      m_max_volume=1.0;
     }

   void              Configure(const string symbol,const double risk_percent,const double max_volume)
     {
      m_symbol=symbol;
      m_risk_percent=MathMax(0.0,risk_percent);
      m_max_volume=MathMax(0.0,max_volume);
     }

   double            MinimumStopDistance(void) const
     {
      double point=SymbolInfoDouble(m_symbol,SYMBOL_POINT);
      long stops_level=SymbolInfoInteger(m_symbol,SYMBOL_TRADE_STOPS_LEVEL);
      long freeze_level=SymbolInfoInteger(m_symbol,SYMBOL_TRADE_FREEZE_LEVEL);
      long required_points=MathMax(stops_level,freeze_level)+1;
      return((double)MathMax(required_points,1)*point);
     }

   double            NormalizePrice(const double price) const
     {
      int digits=(int)SymbolInfoInteger(m_symbol,SYMBOL_DIGITS);
      return(NormalizeDouble(price,digits));
     }

   double            NormalizeVolume(const double requested_volume) const
     {
      double min_volume=SymbolInfoDouble(m_symbol,SYMBOL_VOLUME_MIN);
      double max_volume=SymbolInfoDouble(m_symbol,SYMBOL_VOLUME_MAX);
      double step=SymbolInfoDouble(m_symbol,SYMBOL_VOLUME_STEP);

      if(min_volume<=0.0)
         min_volume=0.01;
      if(step<=0.0)
         step=min_volume;
      if(max_volume<=0.0)
         max_volume=m_max_volume;
      if(m_max_volume>0.0)
         max_volume=MathMin(max_volume,m_max_volume);

      if(requested_volume<min_volume)
         return(0.0);

      double volume=MathMin(requested_volume,max_volume);
      volume=MathFloor((volume+0.000000001)/step)*step;
      volume=NormalizeDouble(volume,VolumeDigits(step));

      if(volume<min_volume)
         return(0.0);
      return(volume);
     }

   double            CalculatePositionSize(const double entry_price,const double stop_loss,string &reason) const
     {
      if(m_risk_percent<=0.0)
        {
         reason="Risk percent must be greater than zero.";
         return(0.0);
        }

      double stop_distance=MathAbs(entry_price-stop_loss);
      if(stop_distance<=0.0)
        {
         reason="Stop-loss distance is zero.";
         return(0.0);
        }

      double tick_size=SymbolInfoDouble(m_symbol,SYMBOL_TRADE_TICK_SIZE);
      double tick_value=SymbolInfoDouble(m_symbol,SYMBOL_TRADE_TICK_VALUE);
      if(tick_size<=0.0 || tick_value<=0.0)
        {
         reason="Symbol tick size or tick value is unavailable.";
         return(0.0);
        }

      double equity=AccountInfoDouble(ACCOUNT_EQUITY);
      double cash_risk=equity*m_risk_percent/100.0;
      double loss_per_lot=(stop_distance/tick_size)*tick_value;
      if(loss_per_lot<=0.0)
        {
         reason="Calculated loss per lot is invalid.";
         return(0.0);
        }

      double volume=NormalizeVolume(cash_risk/loss_per_lot);
      if(volume<=0.0)
        {
         reason=StringFormat("Risk size is below the broker minimum volume. cash_risk=%.2f, loss_per_lot=%.2f",
                             cash_risk,loss_per_lot);
         return(0.0);
        }

      reason="";
      return(volume);
     }

   bool              ValidateStopDistances(const ENUM_SIGNAL_DIRECTION direction,
                                           const double entry_price,
                                           const double stop_loss,
                                           const double take_profit,
                                           string &reason) const
     {
      double min_distance=MinimumStopDistance();

      if(direction==SIGNAL_BUY)
        {
         if(entry_price-stop_loss<min_distance)
           {
            reason="Buy stop-loss is closer than the broker minimum stop distance.";
            return(false);
           }
         if(take_profit>0.0 && take_profit-entry_price<min_distance)
           {
            reason="Buy take-profit is closer than the broker minimum stop distance.";
            return(false);
           }
        }
      else if(direction==SIGNAL_SELL)
        {
         if(stop_loss-entry_price<min_distance)
           {
            reason="Sell stop-loss is closer than the broker minimum stop distance.";
            return(false);
           }
         if(take_profit>0.0 && entry_price-take_profit<min_distance)
           {
            reason="Sell take-profit is closer than the broker minimum stop distance.";
            return(false);
           }
        }
      else
        {
         reason="No trade direction was supplied.";
         return(false);
        }

      reason="";
      return(true);
     }

   bool              CheckMargin(const ENUM_ORDER_TYPE order_type,
                                 const double volume,
                                 const double price,
                                 string &reason) const
     {
      double margin=0.0;
      if(!OrderCalcMargin(order_type,m_symbol,volume,price,margin))
        {
         reason="OrderCalcMargin failed for the requested trade.";
         return(false);
        }

      double free_margin=AccountInfoDouble(ACCOUNT_MARGIN_FREE);
      if(margin>free_margin*0.95)
        {
         reason=StringFormat("Insufficient free margin. required=%.2f, free=%.2f",margin,free_margin);
         return(false);
        }

      reason="";
      return(true);
     }
  };

#endif
