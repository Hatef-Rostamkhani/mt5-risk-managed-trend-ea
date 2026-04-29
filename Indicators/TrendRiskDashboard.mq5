#property copyright "Portfolio sample project"
#property link      "https://www.mql5.com"
#property version   "1.00"
#property strict
#property indicator_chart_window
#property indicator_buffers 2
#property indicator_plots   2
#property indicator_label1  "Fast EMA"
#property indicator_type1   DRAW_LINE
#property indicator_color1  clrDodgerBlue
#property indicator_width1  2
#property indicator_label2  "Slow EMA"
#property indicator_type2   DRAW_LINE
#property indicator_color2  clrOrangeRed
#property indicator_width2  2

input int             InpFastEmaPeriod = 50;
input int             InpSlowEmaPeriod = 200;
input int             InpRsiPeriod     = 14;
input int             InpAtrPeriod     = 14;
input bool            InpShowDashboard = true;
input int             InpDashboardX    = 12;
input int             InpDashboardY    = 20;

double                FastEmaBuffer[];
double                SlowEmaBuffer[];
int                   FastHandle=INVALID_HANDLE;
int                   SlowHandle=INVALID_HANDLE;
int                   RsiHandle=INVALID_HANDLE;
int                   AtrHandle=INVALID_HANDLE;
string                LabelPrefix="TrendRiskDashboard_";

void SetDashboardLabel(const string suffix,const int row,const string text,const color label_color)
  {
   string name=LabelPrefix+suffix;
   if(ObjectFind(0,name)<0)
     {
      ObjectCreate(0,name,OBJ_LABEL,0,0,0);
      ObjectSetInteger(0,name,OBJPROP_CORNER,CORNER_LEFT_UPPER);
      ObjectSetInteger(0,name,OBJPROP_FONTSIZE,9);
      ObjectSetString(0,name,OBJPROP_FONT,"Consolas");
     }

   ObjectSetInteger(0,name,OBJPROP_XDISTANCE,InpDashboardX);
   ObjectSetInteger(0,name,OBJPROP_YDISTANCE,InpDashboardY+row*16);
   ObjectSetInteger(0,name,OBJPROP_COLOR,label_color);
   ObjectSetString(0,name,OBJPROP_TEXT,text);
  }

bool ReadIndicatorValue(const int handle,const int shift,double &value)
  {
   double data[];
   ArraySetAsSeries(data,true);
   if(CopyBuffer(handle,0,shift,1,data)!=1)
      return(false);
   value=data[0];
   return(true);
  }

void UpdateDashboard(void)
  {
   if(!InpShowDashboard)
      return;

   double fast=0.0;
   double slow=0.0;
   double rsi=0.0;
   double atr=0.0;
   if(!ReadIndicatorValue(FastHandle,1,fast) ||
      !ReadIndicatorValue(SlowHandle,1,slow) ||
      !ReadIndicatorValue(RsiHandle,1,rsi) ||
      !ReadIndicatorValue(AtrHandle,1,atr))
      return;

   string bias="Neutral";
   color bias_color=clrSilver;
   if(fast>slow && rsi>=52.0)
     {
      bias="Bullish";
      bias_color=clrLimeGreen;
     }
   else if(fast<slow && rsi<=48.0)
     {
      bias="Bearish";
      bias_color=clrTomato;
     }

   SetDashboardLabel("Title",0,"Trend Risk Dashboard",clrWhite);
   SetDashboardLabel("Bias",1,"Bias: "+bias,bias_color);
   SetDashboardLabel("Fast",2,StringFormat("Fast EMA: %.*f",_Digits,fast),clrDodgerBlue);
   SetDashboardLabel("Slow",3,StringFormat("Slow EMA: %.*f",_Digits,slow),clrOrangeRed);
   SetDashboardLabel("Rsi",4,StringFormat("RSI: %.2f",rsi),clrWhite);
   SetDashboardLabel("Atr",5,StringFormat("ATR: %.*f",_Digits,atr),clrWhite);
  }

int OnInit(void)
  {
   if(InpFastEmaPeriod<2 || InpSlowEmaPeriod<=InpFastEmaPeriod ||
      InpRsiPeriod<2 || InpAtrPeriod<2)
      return(INIT_PARAMETERS_INCORRECT);

   SetIndexBuffer(0,FastEmaBuffer,INDICATOR_DATA);
   SetIndexBuffer(1,SlowEmaBuffer,INDICATOR_DATA);
   ArraySetAsSeries(FastEmaBuffer,true);
   ArraySetAsSeries(SlowEmaBuffer,true);

   IndicatorSetString(INDICATOR_SHORTNAME,"Trend Risk Dashboard");
   IndicatorSetInteger(INDICATOR_DIGITS,_Digits);

   FastHandle=iMA(_Symbol,_Period,InpFastEmaPeriod,0,MODE_EMA,PRICE_CLOSE);
   SlowHandle=iMA(_Symbol,_Period,InpSlowEmaPeriod,0,MODE_EMA,PRICE_CLOSE);
   RsiHandle=iRSI(_Symbol,_Period,InpRsiPeriod,PRICE_CLOSE);
   AtrHandle=iATR(_Symbol,_Period,InpAtrPeriod);

   if(FastHandle==INVALID_HANDLE || SlowHandle==INVALID_HANDLE ||
      RsiHandle==INVALID_HANDLE || AtrHandle==INVALID_HANDLE)
      return(INIT_FAILED);

   return(INIT_SUCCEEDED);
  }

void OnDeinit(const int reason)
  {
   if(FastHandle!=INVALID_HANDLE)
      IndicatorRelease(FastHandle);
   if(SlowHandle!=INVALID_HANDLE)
      IndicatorRelease(SlowHandle);
   if(RsiHandle!=INVALID_HANDLE)
      IndicatorRelease(RsiHandle);
   if(AtrHandle!=INVALID_HANDLE)
      IndicatorRelease(AtrHandle);

   ObjectDelete(0,LabelPrefix+"Title");
   ObjectDelete(0,LabelPrefix+"Bias");
   ObjectDelete(0,LabelPrefix+"Fast");
   ObjectDelete(0,LabelPrefix+"Slow");
   ObjectDelete(0,LabelPrefix+"Rsi");
   ObjectDelete(0,LabelPrefix+"Atr");
  }

int OnCalculate(const int rates_total,
                const int prev_calculated,
                const datetime &time[],
                const double &open[],
                const double &high[],
                const double &low[],
                const double &close[],
                const long &tick_volume[],
                const long &volume[],
                const int &spread[])
  {
   if(rates_total<=InpSlowEmaPeriod+2)
      return(0);

   int to_copy=rates_total;
   if(prev_calculated>0)
      to_copy=rates_total-prev_calculated+2;

   if(CopyBuffer(FastHandle,0,0,to_copy,FastEmaBuffer)<=0)
      return(prev_calculated);
   if(CopyBuffer(SlowHandle,0,0,to_copy,SlowEmaBuffer)<=0)
      return(prev_calculated);

   UpdateDashboard();
   return(rates_total);
  }
