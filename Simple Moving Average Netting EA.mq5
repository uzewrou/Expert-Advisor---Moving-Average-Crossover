//+------------------------------------------------------------------+
//|                             Simple Moving Average Hedging EA.mq5 |
//|                                  Copyright 2025, MetaQuotes Ltd. |
//|                                             https://www.mql5.com |
//+------------------------------------------------------------------+


#include "currDirectoryTradingFunctions.mqh"
#property copyright "Copyright 2025, MetaQuotes Ltd."
#property link      "https://www.mql5.com"
#property version   "1.00"
#property description "Moving Average Expert Advisor provided as template as part of algo trading course"
input bool UseFillingPolicy = true;
input ENUM_ORDER_TYPE_FILLING FillingPolicy = ORDER_FILLING_IOC;

// Expert Notes

// EA Enumerations

// Input & Global Variables

sinput group                                        "EA GENERAL SETTINGS"
input ulong                                          Magicnumber = 101;

sinput group                                        "MOVING AVERAGE SETTINGS"
input int                                            MAPeriod = 30;
input                                                ENUM_MA_METHOD MAMethod = MODE_SMA;
input int                                            MAShift = 0;
input                                                ENUM_APPLIED_PRICE MAPrice = PRICE_CLOSE;

sinput group                                        "MONEY MANAGEMENT"
input double                                         FixedVolume = 0.01;

sinput group                                        "POSITION MANAGEMENT"
input ushort                                         SLFixedPoints = 0;
input ushort                                         SLFixedPointsMA = 0;
input ushort                                         TPFixedPoints = 0;
input ushort                                         TSLFixedPoints = 0;
input ushort                                         BEFixedPoints = 0;

datetime gltimebaropen;
int MAHandle;

// Event Handlers
int OnInit()
{
  gltimebaropen = D'1971.01.01 00:00';
  
  MAHandle = MA_Init(MAPeriod, MAShift,MAMethod,MAPrice);
  if(MAHandle == -1){
     return(INIT_FAILED);
  }
  
  return(INIT_SUCCEEDED);
}
  
  
void OnDeinit(const int reason)
{
    Print("Expert removed");
}
  
  
void OnTick()
{
  // New Bar
  bool newbar = false;
  
  //Check for new bar
  if(gltimebaropen != iTime(_Symbol,PERIOD_CURRENT,0))
  {
   newbar = true;
   gltimebaropen = iTime(_Symbol,PERIOD_CURRENT,0);
  }
  
  if(newbar ==true)
  {
      Print("New Bar Opened: ", newbar);  
  
  // Price indicators

  // Price
  double close1 = Close(1);
  double close2 = Close(2);
  
 
  //Normalization of close price to tick size
  double tickSize = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_SIZE);
  close1 = round(close1/tickSize) * tickSize;
  close2 = round(close2/tickSize) * tickSize;
  
  //Moving Average
  double ma1 = ma(MAHandle, 1);
  double ma2 = ma(MAHandle, 2);
  // Trade Exit
  
//Exit Signals & Close Trades Execution
  string exitSignal = MA_ExitSignal(close1, close2, ma1, ma2);
   
  if(exitSignal == "EXIT_LONG" || exitSignal == "EXIT_SHORT"){
      CloseTrades(exitSignal);
  }
  
  Sleep(1000);
// Trade Placement 
  
  
  //Entry Signals & Order Placement Execution
  string entrySignal = MA_EntrySignal(close1, close2, ma1, ma2);
  Comment("EA #", Magicnumber, " | ", exitSignal, " | ", entrySignal, "SIGNALS DETECTED");
  
  if((entrySignal == "LONG" || entrySignal == "SHORT" ) && CheckPlacedPositions() == false)
     {
      bool result = OpenTrades(entrySignal, FixedVolume);
      
      //SL & TP Trade Modifications
      if(result == true)
      {
           double stopLoss = CalculateStopLoss(entrySignal, SLFixedPoints, SLFixedPointsMA, ma1);  
           double takeProfit = CalculateTakeProfit(entrySignal, TPFixedPoints);
           TradeModification(stopLoss, takeProfit);
      }
     }
     
  // Position Management
  
  if(TSLFixedPoints > 0) TrailingStopLoss(TSLFixedPoints);
  if(BEFixedPoints > 0 ) BreakEven( BEFixedPoints);
   
  }
}