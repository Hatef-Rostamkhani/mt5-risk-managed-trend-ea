#ifndef RISK_MANAGED_TREND_MARKET_FILTERS_MQH
#define RISK_MANAGED_TREND_MARKET_FILTERS_MQH

class CMarketFilters
  {
private:
   string            m_symbol;
   int               m_max_spread_points;
   bool              m_use_session_filter;
   int               m_session_start_hour;
   int               m_session_end_hour;
   bool              m_use_daily_loss_guard;
   double            m_daily_loss_limit_percent;
   datetime          m_day_start;
   double            m_day_start_equity;

   datetime          DateStart(const datetime value) const
     {
      MqlDateTime parts;
      TimeToStruct(value,parts);
      parts.hour=0;
      parts.min=0;
      parts.sec=0;
      return(StructToTime(parts));
     }

   void              RefreshDailyBaseline(void)
     {
      datetime now=TimeCurrent();
      datetime today=DateStart(now);
      if(m_day_start!=today || m_day_start_equity<=0.0)
        {
         m_day_start=today;
         m_day_start_equity=AccountInfoDouble(ACCOUNT_EQUITY);
        }
     }

public:
                     CMarketFilters(void)
     {
      m_symbol="";
      m_max_spread_points=20;
      m_use_session_filter=false;
      m_session_start_hour=7;
      m_session_end_hour=20;
      m_use_daily_loss_guard=true;
      m_daily_loss_limit_percent=3.0;
      m_day_start=0;
      m_day_start_equity=0.0;
     }

   void              Configure(const string symbol,
                               const int max_spread_points,
                               const bool use_session_filter,
                               const int session_start_hour,
                               const int session_end_hour,
                               const bool use_daily_loss_guard,
                               const double daily_loss_limit_percent)
     {
      m_symbol=symbol;
      m_max_spread_points=max_spread_points;
      m_use_session_filter=use_session_filter;
      m_session_start_hour=MathMax(0,MathMin(23,session_start_hour));
      m_session_end_hour=MathMax(0,MathMin(23,session_end_hour));
      m_use_daily_loss_guard=use_daily_loss_guard;
      m_daily_loss_limit_percent=MathMax(0.0,daily_loss_limit_percent);
      RefreshDailyBaseline();
     }

   bool              IsTradingEnvironmentAllowed(string &reason)
     {
      if(!TerminalInfoInteger(TERMINAL_TRADE_ALLOWED))
        {
         reason="Terminal auto-trading is disabled.";
         return(false);
        }

      if(!MQLInfoInteger(MQL_TRADE_ALLOWED))
        {
         reason="Expert Advisor trading is disabled in MQL settings.";
         return(false);
        }

      if(!AccountInfoInteger(ACCOUNT_TRADE_ALLOWED))
        {
         reason="The trading account does not allow automated trading.";
         return(false);
        }

      long trade_mode=SymbolInfoInteger(m_symbol,SYMBOL_TRADE_MODE);
      if(trade_mode==SYMBOL_TRADE_MODE_DISABLED)
        {
         reason="The selected symbol is disabled for trading.";
         return(false);
        }

      return(true);
     }

   bool              IsSpreadAllowed(string &reason) const
     {
      if(m_max_spread_points<=0)
         return(true);

      long spread_points=SymbolInfoInteger(m_symbol,SYMBOL_SPREAD);
      if(spread_points>m_max_spread_points)
        {
         reason=StringFormat("Spread filter blocked trading. spread=%d points, max=%d points",
                             (int)spread_points,m_max_spread_points);
         return(false);
        }

      return(true);
     }

   bool              IsSessionAllowed(string &reason) const
     {
      if(!m_use_session_filter)
         return(true);

      MqlDateTime parts;
      TimeToStruct(TimeCurrent(),parts);
      int hour=parts.hour;
      bool allowed=false;

      if(m_session_start_hour==m_session_end_hour)
         allowed=true;
      else if(m_session_start_hour<m_session_end_hour)
         allowed=(hour>=m_session_start_hour && hour<m_session_end_hour);
      else
         allowed=(hour>=m_session_start_hour || hour<m_session_end_hour);

      if(!allowed)
        {
         reason=StringFormat("Session filter blocked trading. server_hour=%d, allowed=%02d:00-%02d:00",
                             hour,m_session_start_hour,m_session_end_hour);
         return(false);
        }

      return(true);
     }

   bool              IsDailyLossLimitClear(string &reason)
     {
      if(!m_use_daily_loss_guard || m_daily_loss_limit_percent<=0.0)
         return(true);

      RefreshDailyBaseline();
      double equity=AccountInfoDouble(ACCOUNT_EQUITY);
      double limit_equity=m_day_start_equity*(1.0-m_daily_loss_limit_percent/100.0);
      if(equity<=limit_equity)
        {
         reason=StringFormat("Daily loss guard blocked trading. start_equity=%.2f, current_equity=%.2f, limit=%.2f",
                             m_day_start_equity,equity,limit_equity);
         return(false);
        }

      return(true);
     }

   bool              CanOpenNewTrade(string &reason)
     {
      if(!IsTradingEnvironmentAllowed(reason))
         return(false);
      if(!IsSpreadAllowed(reason))
         return(false);
      if(!IsSessionAllowed(reason))
         return(false);
      if(!IsDailyLossLimitClear(reason))
         return(false);

      reason="";
      return(true);
     }
  };

#endif
