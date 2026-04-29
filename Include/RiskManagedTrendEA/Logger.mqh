#ifndef RISK_MANAGED_TREND_LOGGER_MQH
#define RISK_MANAGED_TREND_LOGGER_MQH

class CPortfolioLogger
  {
private:
   bool              m_verbose;
   string            m_prefix;

public:
                     CPortfolioLogger(void)
     {
      m_verbose=true;
      m_prefix="RiskManagedTrendEA";
     }

   void              Configure(const string prefix,const bool verbose)
     {
      m_prefix=prefix;
      m_verbose=verbose;
     }

   void              Info(const string message) const
     {
      if(m_verbose)
         Print(m_prefix,": ",message);
     }

   void              Warn(const string message) const
     {
      Print(m_prefix," WARNING: ",message);
     }

   void              Error(const string message,const int code=0) const
     {
      if(code==0)
         Print(m_prefix," ERROR: ",message);
      else
         Print(m_prefix," ERROR: ",message," code=",IntegerToString(code));
     }
  };

#endif
