#property copyright "Portfolio sample project"
#property link      "https://www.mql5.com"
#property version   "1.00"
#property strict
#property description "Risk-managed trend-following Expert Advisor for MetaTrader 5."
#property description "Default portfolio setup targets EURUSD on H1 with EMA, RSI, ATR, and risk controls."

#include <Trade\Trade.mqh>
#include "..\Include\RiskManagedTrendEA\Logger.mqh"
#include "..\Include\RiskManagedTrendEA\MarketFilters.mqh"
#include "..\Include\RiskManagedTrendEA\PositionManager.mqh"
#include "..\Include\RiskManagedTrendEA\SignalEngine.mqh"
#include "..\Include\RiskManagedTrendEA\TradeManager.mqh"

input group "Core"
input string          InpTradeSymbol              = "EURUSD";
input ENUM_TIMEFRAMES InpSignalTimeframe          = PERIOD_H1;
input ulong           InpMagicNumber              = 50721001;
input bool            InpAllowNewTrades           = true;
input int             InpMaxOpenPositions         = 1;
input bool            InpVerboseLogs              = true;

input group "Signal"
input int             InpFastEmaPeriod            = 50;
input int             InpSlowEmaPeriod            = 200;
input int             InpRsiPeriod                = 14;
input double          InpBuyRsiMin                = 52.0;
input double          InpSellRsiMax               = 48.0;
input int             InpAtrPeriod                = 14;

input group "Risk"
input double          InpRiskPercent              = 1.0;
input double          InpMaxVolume                = 2.0;
input double          InpAtrStopMultiplier        = 2.0;
input double          InpAtrTakeProfitMultiplier  = 3.0;
input bool            InpUseBreakEven             = true;
input double          InpBreakEvenTriggerR        = 1.0;
input int             InpBreakEvenOffsetPoints    = 2;
input bool            InpUseTrailingStop          = true;
input double          InpTrailingAtrMultiplier    = 2.0;

input group "Filters"
input int             InpMaxSpreadPoints          = 20;
input int             InpSlippagePoints           = 10;
input bool            InpUseSessionFilter         = false;
input int             InpSessionStartHour         = 7;
input int             InpSessionEndHour           = 20;
input bool            InpUseDailyLossGuard        = true;
input double          InpDailyLossLimitPercent    = 3.0;

string                g_symbol="";
datetime              g_last_bar_time=0;
bool                  g_ready=false;
CTrade                g_trade;
CPortfolioLogger      g_log;
CMarketFilters        g_filters;
CSignalEngine         g_signal_engine;
CTradeExecutor        g_trade_executor;
CPositionManager      g_position_manager;

bool ValidateInputs(void)
  {
   if(InpFastEmaPeriod<2)
     {
      g_log.Error("Fast EMA period must be greater than one.");
      return(false);
     }
   if(InpSlowEmaPeriod<=InpFastEmaPeriod)
     {
      g_log.Error("Slow EMA period must be greater than Fast EMA period.");
      return(false);
     }
   if(InpRiskPercent<=0.0 || InpRiskPercent>10.0)
     {
      g_log.Error("Risk percent must be greater than zero and no more than 10.");
      return(false);
     }
   if(InpAtrStopMultiplier<=0.0)
     {
      g_log.Error("ATR stop multiplier must be greater than zero.");
      return(false);
     }
   if(InpMaxOpenPositions<1)
     {
      g_log.Error("Max open positions must be at least one.");
      return(false);
     }
   return(true);
  }

bool IsNewSignalBar(void)
  {
   datetime current_bar_time=iTime(g_symbol,InpSignalTimeframe,0);
   if(current_bar_time==0)
      return(false);

   if(g_last_bar_time==0)
     {
      g_last_bar_time=current_bar_time;
      return(false);
     }

   if(current_bar_time!=g_last_bar_time)
     {
      g_last_bar_time=current_bar_time;
      return(true);
     }

   return(false);
  }

int OnInit(void)
  {
   g_symbol=(StringLen(InpTradeSymbol)>0) ? InpTradeSymbol : _Symbol;
   g_log.Configure("RiskManagedTrendEA",InpVerboseLogs);

   if(!ValidateInputs())
      return(INIT_PARAMETERS_INCORRECT);

   if(!SymbolSelect(g_symbol,true))
     {
      g_log.Error("Failed to select trade symbol.",GetLastError());
      return(INIT_FAILED);
     }

   string reason="";
   if(!g_signal_engine.Configure(g_symbol,InpSignalTimeframe,InpFastEmaPeriod,InpSlowEmaPeriod,
                                 InpRsiPeriod,InpAtrPeriod,InpBuyRsiMin,InpSellRsiMax,reason))
     {
      g_log.Error(reason);
      return(INIT_FAILED);
     }

   g_filters.Configure(g_symbol,InpMaxSpreadPoints,InpUseSessionFilter,InpSessionStartHour,
                       InpSessionEndHour,InpUseDailyLossGuard,InpDailyLossLimitPercent);

   g_trade.SetExpertMagicNumber(InpMagicNumber);
   g_trade.SetDeviationInPoints((ulong)MathMax(0,InpSlippagePoints));
   g_trade.SetTypeFillingBySymbol(g_symbol);
   g_trade.SetMarginMode();

   g_trade_executor.Configure(g_symbol,InpMagicNumber,InpSlippagePoints,InpRiskPercent,
                              InpMaxVolume,"RiskManagedTrendEA");

   g_last_bar_time=iTime(g_symbol,InpSignalTimeframe,0);
   g_ready=true;
   g_log.Info(StringFormat("Initialized. symbol=%s, timeframe=%s, magic=%I64u",
                           g_symbol,EnumToString(InpSignalTimeframe),InpMagicNumber));
   return(INIT_SUCCEEDED);
  }

void OnDeinit(const int reason)
  {
   g_signal_engine.Release();
   g_ready=false;
   g_log.Info(StringFormat("Deinitialized. reason=%d",reason));
  }

void OnTick(void)
  {
   if(!g_ready)
      return;

   double atr=0.0;
   string reason="";
   if(g_signal_engine.GetAtr(1,atr,reason))
      g_position_manager.ManageStops(g_symbol,InpMagicNumber,g_trade,atr,InpUseBreakEven,
                                     InpBreakEvenTriggerR,InpBreakEvenOffsetPoints,
                                     InpUseTrailingStop,InpTrailingAtrMultiplier);

   if(!InpAllowNewTrades)
      return;

   if(!IsNewSignalBar())
      return;

   if(!g_filters.CanOpenNewTrade(reason))
     {
      g_log.Info("New trade blocked: "+reason);
      return;
     }

   int open_positions=g_position_manager.CountManagedPositions(g_symbol,InpMagicNumber);
   if(open_positions>=InpMaxOpenPositions)
     {
      g_log.Info(StringFormat("New trade blocked: max open positions reached. open=%d, max=%d",
                              open_positions,InpMaxOpenPositions));
      return;
     }

   StrategySignal signal;
   if(!g_signal_engine.Evaluate(signal,reason))
     {
      g_log.Warn("Signal evaluation failed: "+reason);
      return;
     }

   if(signal.direction==SIGNAL_NONE)
     {
      g_log.Info(signal.reason);
      return;
     }

   if(g_trade_executor.OpenSignal(signal,InpAtrStopMultiplier,InpAtrTakeProfitMultiplier,reason))
      g_log.Info(reason);
   else
      g_log.Warn("Order rejected: "+reason);
  }
