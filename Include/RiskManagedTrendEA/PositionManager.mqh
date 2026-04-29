#ifndef RISK_MANAGED_TREND_POSITION_MANAGER_MQH
#define RISK_MANAGED_TREND_POSITION_MANAGER_MQH

#include <Trade\Trade.mqh>

class CPositionManager
  {
private:
   double            NormalizePrice(const string symbol,const double price) const
     {
      int digits=(int)SymbolInfoInteger(symbol,SYMBOL_DIGITS);
      return(NormalizeDouble(price,digits));
     }

   double            MinimumStopDistance(const string symbol) const
     {
      double point=SymbolInfoDouble(symbol,SYMBOL_POINT);
      long stops_level=SymbolInfoInteger(symbol,SYMBOL_TRADE_STOPS_LEVEL);
      long freeze_level=SymbolInfoInteger(symbol,SYMBOL_TRADE_FREEZE_LEVEL);
      long required_points=MathMax(stops_level,freeze_level)+1;
      return((double)MathMax(required_points,1)*point);
     }

public:
   int               CountManagedPositions(const string symbol,const ulong magic) const
     {
      int count=0;
      for(int index=PositionsTotal()-1; index>=0; index--)
        {
         ulong ticket=PositionGetTicket(index);
         if(ticket==0 || !PositionSelectByTicket(ticket))
            continue;

         if(PositionGetString(POSITION_SYMBOL)==symbol &&
            (ulong)PositionGetInteger(POSITION_MAGIC)==magic)
            count++;
        }
      return(count);
     }

   void              ManageStops(const string symbol,
                                 const ulong magic,
                                 CTrade &trade,
                                 const double atr,
                                 const bool use_break_even,
                                 const double break_even_trigger_r,
                                 const int break_even_offset_points,
                                 const bool use_trailing_stop,
                                 const double trailing_atr_multiplier)
     {
      if(atr<=0.0 || (!use_break_even && !use_trailing_stop))
         return;

      double bid=SymbolInfoDouble(symbol,SYMBOL_BID);
      double ask=SymbolInfoDouble(symbol,SYMBOL_ASK);
      double point=SymbolInfoDouble(symbol,SYMBOL_POINT);
      double min_distance=MinimumStopDistance(symbol);

      for(int index=PositionsTotal()-1; index>=0; index--)
        {
         ulong ticket=PositionGetTicket(index);
         if(ticket==0 || !PositionSelectByTicket(ticket))
            continue;

         if(PositionGetString(POSITION_SYMBOL)!=symbol ||
            (ulong)PositionGetInteger(POSITION_MAGIC)!=magic)
            continue;

         ENUM_POSITION_TYPE type=(ENUM_POSITION_TYPE)PositionGetInteger(POSITION_TYPE);
         double open_price=PositionGetDouble(POSITION_PRICE_OPEN);
         double current_sl=PositionGetDouble(POSITION_SL);
         double current_tp=PositionGetDouble(POSITION_TP);
         double next_sl=current_sl;

         if(type==POSITION_TYPE_BUY)
           {
            double initial_risk=(current_sl>0.0 && current_sl<open_price) ? open_price-current_sl : atr;
            double profit_distance=bid-open_price;

            if(use_break_even && initial_risk>0.0 &&
               profit_distance>=MathMax(0.1,break_even_trigger_r)*initial_risk)
              {
               double candidate=open_price+MathMax(0,break_even_offset_points)*point;
               double max_allowed=bid-min_distance;
               candidate=MathMin(candidate,max_allowed);
               if(candidate>0.0 && (next_sl==0.0 || candidate>next_sl+point))
                  next_sl=candidate;
              }

            if(use_trailing_stop && trailing_atr_multiplier>0.0)
              {
               double candidate=bid-trailing_atr_multiplier*atr;
               double max_allowed=bid-min_distance;
               candidate=MathMin(candidate,max_allowed);
               if(candidate>0.0 && (next_sl==0.0 || candidate>next_sl+point))
                  next_sl=candidate;
              }
           }
         else if(type==POSITION_TYPE_SELL)
           {
            double initial_risk=(current_sl>0.0 && current_sl>open_price) ? current_sl-open_price : atr;
            double profit_distance=open_price-ask;

            if(use_break_even && initial_risk>0.0 &&
               profit_distance>=MathMax(0.1,break_even_trigger_r)*initial_risk)
              {
               double candidate=open_price-MathMax(0,break_even_offset_points)*point;
               double min_allowed=ask+min_distance;
               candidate=MathMax(candidate,min_allowed);
               if(candidate>0.0 && (next_sl==0.0 || candidate<next_sl-point))
                  next_sl=candidate;
              }

            if(use_trailing_stop && trailing_atr_multiplier>0.0)
              {
               double candidate=ask+trailing_atr_multiplier*atr;
               double min_allowed=ask+min_distance;
               candidate=MathMax(candidate,min_allowed);
               if(candidate>0.0 && (next_sl==0.0 || candidate<next_sl-point))
                  next_sl=candidate;
              }
           }

         next_sl=NormalizePrice(symbol,next_sl);
         if(next_sl>0.0 && MathAbs(next_sl-current_sl)>=point)
            trade.PositionModify(ticket,next_sl,current_tp);
        }
     }
  };

#endif
