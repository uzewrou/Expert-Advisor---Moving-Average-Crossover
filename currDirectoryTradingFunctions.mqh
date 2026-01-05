//+------------------------------------------------------------------+
//|                                 stdDirectoryTradingFunctions.mqh |
//|                                  Copyright 2025, MetaQuotes Ltd. |
//|                                             https://www.mql5.com |
//+------------------------------------------------------------------+
#property copyright "Copyright 2025, MetaQuotes Ltd."
#property link      "https://www.mql5.com"

//EA Functions

// Price Functions

double Close(int pShift)
{
   MqlRates bar[];      //it creates an object array of MqlRates structures
   ArraySetAsSeries(bar,true); //it sets our array as a series array (so current bar is position 0, previous bar is 1..)
   CopyRates(_Symbol,PERIOD_CURRENT,0,3,bar); //it copies the bar price information of bars position 0, 1, and 2 our array "bar"
   return bar[pShift].close;

}

double Open(int pShift)
{
   MqlRates bar[];      //it creates an object array of MqlRates structures
   ArraySetAsSeries(bar,true); //it sets our array as a series array (so current bar is position 0, previous bar is 1..)
   CopyRates(_Symbol,PERIOD_CURRENT,0,3,bar); //it copies the bar price information of bars position 0, 1, and 2 our array "bar"    
   return bar[pShift].open;   

}


// Moving Average Functions

int MA_Init(int pMAPeriod, int pMAShift, ENUM_MA_METHOD pMAMethod, ENUM_APPLIED_PRICE pMAPrice)
{
   //In case of error when initializing the MA, GetLastError() will get the error code and store it in _lastError
   //ResetLastError will change _lastError variable to 0
   ResetLastError();
   
   //A unique identifier for the indicator. Used for all actions related to the indicator, such as copying data and removing the indcator   
   int Handle = iMA(_Symbol, PERIOD_CURRENT, pMAPeriod, pMAShift, pMAMethod, pMAPrice);
   
   if(Handle == INVALID_HANDLE)
   {
      return -1;
      Print("There was an error creating the MA indicator Handle: ", GetLastError());      
   }
   
   Print("MA Indicator handle initialized succesfully");
   
   return Handle;
}

double ma(int pMAHandle, int pShift)
{
   ResetLastError();
   
   //We create and fill an array with MA values
   double ma[];
   ArraySetAsSeries(ma, true);
   
   //We fill the array with the 3 most recent ma values
   bool fillResult = CopyBuffer(pMAHandle, 0, 0,3,ma);
   if (fillResult == false){
      Print("FILL_ERROR: ", GetLastError());}
   
   //We ask for the ma value stored in pShift
   double maValue = ma[pShift];
   
   //We normalize the maValue to our symbols digits and return it
   maValue = NormalizeDouble(maValue, _Digits);
   
   return maValue;
   
}

string MA_EntrySignal(double pPrice1, double pPrice2, double pMA1, double pMA2)
{
   string str = "";
   string indicatorValues;
   
   if(pPrice1 > pMA1 && pPrice2 <= pMA2) {str = "LONG";}
   else if(pPrice1 < pMA1 && pPrice2 >= pMA2) {str = "SHORT";}
   else{str = "NO_TRADE";}
   
   StringConcatenate(indicatorValues, "MA 1: ", DoubleToString(pMA1, _Digits), " | ",  "MA 2: ", DoubleToString(pMA2, _Digits), " | ",  "Close 1: ", DoubleToString(pPrice1, _Digits),  "Close 2: ", DoubleToString(pPrice2, _Digits));
   Print("Indicator Values: ", indicatorValues);
   
   return str;
   
}


string MA_ExitSignal(double pPrice1, double pPrice2, double pMA1, double pMA2)
{
   string str = "";
   string indicatorValues;
   
   if(pPrice1 > pMA1 && pPrice2 <= pMA2) {str = "EXIT_SHORT";}
   else if(pPrice1 < pMA1 && pPrice2 >= pMA2) {str = "EXIT_LONG";}
   else{str = "NO_EXIT";}
   
   StringConcatenate(indicatorValues, "MA 1: ", DoubleToString(pMA1, _Digits), " | ",  "MA 2: ", DoubleToString(pMA2, _Digits), " | ",  "Close 1: ", DoubleToString(pPrice1, _Digits),  "Close 2: ", DoubleToString(pPrice2, _Digits));
   Print("Indicator Values: ", indicatorValues);
   
   return str;
   
}





// Bollinger Bands Functions

int BB_Init(int pBBPeriod, int pBBShift, double pBBDeviation, ENUM_APPLIED_PRICE pBBPrice)
{
   //In case of error when initializing the BB, GetLastError() will get the error code and store it in _lastError
   //ResetLastError will change _lastError variable to 0
   ResetLastError();
   
   //A unique identifier for the indicator. Used for all actions related to the indicator, such as copying data and removing the indcator   
   int Handle = iBands(_Symbol, PERIOD_CURRENT, pBBPeriod, pBBShift, pBBDeviation, pBBPrice);
   
   if(Handle == INVALID_HANDLE)
   {
      return -1;
      Print("There was an error creating the BB indicator Handle: ", GetLastError());      
   }
   
   Print("BB Indicator handle initialized succesfully");
   
   return Handle;
}

double BB(int pBBHandle, int pBBLineBuffer, int pShift)
{
   ResetLastError();
   
   //We create and fill an array with MA values
   double BB[];
   ArraySetAsSeries(BB, true);
   
   //We fill the array with the 3 most recent ma values
   bool fillResult = CopyBuffer(pBBHandle, pBBLineBuffer, 0,3,BB);
   if (fillResult == false){
      Print("FILL_ERROR: ", GetLastError());}
   
   //We ask for the ma value stored in pShift
   double BBValue = BB[pShift];
   
   //We normalize the maValue to our symbols digits and return it
   BBValue = NormalizeDouble(BBValue, _Digits);
   
   return BBValue;
   
}

// Order Placement Functions

//NETTING
ulong OpenTrades(string pEntrySignal, double pFixedVol)
{
   double askPrice = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
   double bidPrice = SymbolInfoDouble(_Symbol, SYMBOL_BID);
   double tickSize = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_SIZE);
   
   askPrice = NormalizeDouble(round(askPrice/tickSize) * tickSize, _Digits);
   bidPrice = NormalizeDouble(round(bidPrice/tickSize) * tickSize, _Digits);
   
   string comment = pEntrySignal + " | " + _Symbol;
   
   MqlTradeRequest request;
   ZeroMemory(request);
   MqlTradeResult result;
   ZeroMemory(result);
   
   request.action = TRADE_ACTION_DEAL;
   request.symbol = _Symbol;
   request.volume = pFixedVol;
   request.deviation = 10;
   request.magic = 123456;  // Set your EA magic number
   request.comment = comment;
   request.type_time = ORDER_TIME_GTC;
   
   // Auto-detect filling mode
   ENUM_ORDER_TYPE_FILLING filling_mode = ORDER_FILLING_FOK;
   uint filling = (uint)SymbolInfoInteger(_Symbol, SYMBOL_FILLING_MODE);
   if((filling & SYMBOL_FILLING_FOK) == SYMBOL_FILLING_FOK) filling_mode = ORDER_FILLING_FOK;
   else if((filling & SYMBOL_FILLING_IOC) == SYMBOL_FILLING_IOC) filling_mode = ORDER_FILLING_IOC;
   else filling_mode = ORDER_FILLING_RETURN;
   request.type_filling = filling_mode;
   
   if(pEntrySignal == "LONG")
   {
      request.type = ORDER_TYPE_BUY;
      request.price = askPrice;
   }
   else if(pEntrySignal == "SHORT")
   {
      request.type = ORDER_TYPE_SELL;
      request.price = bidPrice;
   }
   else return false;  // Invalid signal
   
   // Pre-check
   MqlTradeCheckResult check;
   if(!OrderCheck(request, check))
   {
      Print("OrderCheck failed: ", check.retcode, " - ", check.comment);
      return false;
   }
   
   // Send
   if(OrderSend(request, result))
   {
      Print("Opened ", _Symbol, " ", pEntrySignal, " #", result.order, " retcode:", result.retcode, 
            " vol:", result.volume, " price:", DoubleToString(request.price, _Digits));
      
      if(result.retcode == TRADE_RETCODE_DONE || result.retcode == TRADE_RETCODE_DONE_PARTIAL)
         return result.order;  // Return ticket on success
   }
   else
   {
      Print("OrderSend failed: ", GetLastError());
   }
   
   return 0;  // Failure (0 invalid ticket)
}


//Netting
void TradeModification(double pSLPrice, double pTPPrice)
{
   double tickSize = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_SIZE);
   
   MqlTradeRequest request  = {};
   MqlTradeResult result = {};
   
   request.action = TRADE_ACTION_SLTP;
   request.symbol = _Symbol;
   request.sl = round(pSLPrice/tickSize)*tickSize;
   request.tp = round(pTPPrice/tickSize)*tickSize;
   request.comment = "MOD." + " | " + _Symbol + " , SL: " + DoubleToString(request.sl, _Digits) + " , TP: " +DoubleToString(request.tp, _Digits);
   
   if(request.sl > 0 || request.tp > 0)
   {
      Sleep(1000);
      bool sent = OrderSend(request,result);
      Print(result.comment);
      
      if(!sent)
      {
         Print("OrderSend Modification error: ", GetLastError());
         Sleep(3000);
         
         sent = OrderSend(request,result);
         Print(result.comment);   
         if(!sent) Print("OrderSend 2nd Try Modification error: ", GetLastError());
      }
   }
}

//NETTING 
bool CheckPlacedPositions()
{
   bool placedPositions = false;
   
   for(int i = PositionsTotal() - 1; i >=0; i--)
   {
      ulong positionTicket = PositionGetTicket(i);
      PositionSelectByTicket(i);
      PositionSelectByTicket(positionTicket);
      
      string posSymbol = PositionGetString(POSITION_SYMBOL);      
      if(posSymbol == _Symbol)
      {
         placedPositions = true;
         break;  
      }
   }
   
   return placedPositions;
}

void CloseTrades(string pExitSignal)
{
   //Request and Result Declaration and Initialization
   MqlTradeRequest request = {};
   MqlTradeResult result = {};
   
   for(int i = PositionsTotal() - 1; i >=0; i--)
   {
      //Reset of request and result values 
      ZeroMemory(request);
      ZeroMemory(result);
      
      ulong positionTicket = PositionGetTicket(i);
      PositionSelectByTicket(i);
      PositionSelectByTicket(positionTicket);
      
      string posSymbol = PositionGetString(POSITION_SYMBOL);
      ulong posType = PositionGetInteger(POSITION_TYPE);
      
      if(posSymbol == _Symbol && pExitSignal == "EXIT_LONG" && posType == ORDER_TYPE_BUY)
      {
         request.action = TRADE_ACTION_DEAL;
         request.type = ORDER_TYPE_SELL;
         request.symbol = _Symbol;
         request.volume = PositionGetDouble(POSITION_VOLUME);
         request.price = SymbolInfoDouble(_Symbol, SYMBOL_BID);
         request.deviation = 10;
         
         bool sent = OrderSend(request, result);
         if(sent == true) {Print("Position #", positionTicket, " closed");}
      }
      
      else if(posSymbol == _Symbol && pExitSignal == "EXIT_SHORT" && posType == ORDER_TYPE_SELL)
      {
         request.action = TRADE_ACTION_DEAL;
         request.type = ORDER_TYPE_BUY;
         request.symbol = _Symbol;
         request.volume = PositionGetDouble(POSITION_VOLUME);
         request.price = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
         request.deviation = 10;
         
         bool sent = OrderSend(request,result);
         if(sent == true) {Print("Position #", positionTicket, " closed");}      }
   }
}

// Position Management Functions

double CalculateStopLoss(string pEntrySignal, int pSLFixedPoints, int pSLFixedPointsMA, double pMA)
{ //
   double stopLoss = 0.0;
   double askPrice = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
   double bidPrice = SymbolInfoDouble(_Symbol, SYMBOL_BID);
   double tickSize= SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_SIZE);
   
   if(pEntrySignal == "LONG")
   { //
      if(pSLFixedPoints > 0){ //
         stopLoss = bidPrice - (pSLFixedPoints * _Point);}//    //1.11125 - (100 *0.00001)
      else if(pSLFixedPointsMA > 0){ //
         stopLoss = pMA - (pSLFixedPointsMA* _Point);} //
         
      if(stopLoss > 0) stopLoss = AdjustBelowStopLevel(bidPrice, stopLoss);
   } //
   else if(pEntrySignal == "SHORT")
   {//
      if(pSLFixedPoints > 0){  //
         stopLoss = askPrice + (pSLFixedPoints * _Point);} // //1.11125 - (100 *0.00001)
      else if(pSLFixedPointsMA > 0){ //
         stopLoss = pMA + (pSLFixedPointsMA* _Point);}   //
         
      if(stopLoss > 0) stopLoss = AdjustAboveStopLevel(askPrice, stopLoss);
   }//
   
   stopLoss = round(stopLoss/tickSize)*tickSize;
   return stopLoss;
} //

double CalculateTakeProfit(string pEntrySignal, int pTPFixedPoints)
{ //
   double takeProfit = 0.0;
   double askPrice = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
   double bidPrice = SymbolInfoDouble(_Symbol, SYMBOL_BID);
   double tickSize= SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_SIZE);
   
   if(pEntrySignal == "LONG")
   { //
      if(pTPFixedPoints > 0){ //
         takeProfit = bidPrice + (pTPFixedPoints * _Point);}//    //1.11125 - (100 *0.00001)
      
      if(takeProfit > 0) takeProfit = AdjustAboveStopLevel(bidPrice, takeProfit);
   } //
   else if(pEntrySignal == "SHORT")
   {//
      if(pTPFixedPoints> 0){  //
         takeProfit = askPrice - (pTPFixedPoints * _Point);} // //1.11125 - (100 *0.00001)
         
      if(takeProfit > 0) takeProfit = AdjustBelowStopLevel(askPrice, takeProfit);
   }//
   
   takeProfit = round(takeProfit/tickSize)*tickSize;
   return takeProfit;
} //

//NETTING
void TrailingStopLoss(int pTSLFixedPoints)
{
   //Request and Result Declaration and Initialization
   MqlTradeRequest request = {};
   MqlTradeResult result = {};
   
   for(int i= PositionsTotal() -1; i >= 0; i--)
   {
      //Reset of request and result values
      ZeroMemory(request);
      ZeroMemory(result);
      
      ulong positionTicket = PositionGetTicket(i);
      PositionSelectByTicket(positionTicket);
      
      string posSymbol = PositionGetString(POSITION_SYMBOL);
      ulong posType = PositionGetInteger(POSITION_TYPE);
      double currentStopLoss = PositionGetDouble(POSITION_SL);
      double tickSize= SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_SIZE);
      double newStopLoss;
      
      if(posSymbol == _Symbol && posType == ORDER_TYPE_BUY)
      {
         double bidPrice = SymbolInfoDouble(_Symbol, SYMBOL_BID);
         newStopLoss = bidPrice - (pTSLFixedPoints * _Point);
         newStopLoss = AdjustBelowStopLevel(bidPrice, newStopLoss);
         newStopLoss = round(newStopLoss/tickSize) * tickSize;
         
         if(newStopLoss > currentStopLoss)
         {
            request.action = TRADE_ACTION_SLTP;
            request.symbol= _Symbol;
            request.comment = "TSL. " + " | " + _Symbol;
            request.sl = newStopLoss;
            
            bool  sent = OrderSend(request,result);
            if(!sent) Print("OrderSend TSL error: ", GetLastError());
         }
      }
      
      
      else if(posSymbol == _Symbol && posType == ORDER_TYPE_SELL)
      {
         double askPrice = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
         newStopLoss = askPrice + (pTSLFixedPoints * _Point);
         newStopLoss = AdjustAboveStopLevel(askPrice, newStopLoss);
         newStopLoss = round(newStopLoss/tickSize) * tickSize;
         
         if(newStopLoss < currentStopLoss)
         {
            request.action = TRADE_ACTION_SLTP;
            request.symbol = _Symbol;
            request.comment = "TSL. " + " | " + _Symbol;
            request.sl = newStopLoss;
            
            bool  sent = OrderSend(request,result);
            if(!sent) Print("OrderSend TSL error: ", GetLastError());
         }
      } 
   }
}


//NETTING Breakeven
void BreakEven(int pBEFixedPoints)
{
   //Request and Result Declaration and Initialization
   MqlTradeRequest request = {};
   MqlTradeResult result = {};
   
   for(int i= PositionsTotal() -1; i >= 0; i--)
   {
      //Reset of request and result values
      ZeroMemory(request);
      ZeroMemory(result);
      
      ulong positionTicket = PositionGetTicket(i);
      PositionSelectByTicket(positionTicket);
      
      string posSymbol = PositionGetString(POSITION_SYMBOL);
      ulong posType = PositionGetInteger(POSITION_TYPE);
      double currentStopLoss = PositionGetDouble(POSITION_SL);
      double tickSize= SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_SIZE);
      double openPrice = PositionGetDouble(POSITION_PRICE_OPEN);
      double newStopLoss = round(openPrice/tickSize)*tickSize;
      
      if(posSymbol == _Symbol  && posType == ORDER_TYPE_BUY)
      {
         double bidPrice = SymbolInfoDouble(_Symbol, SYMBOL_BID);
         double BEThreshold = openPrice + (pBEFixedPoints*_Point);
          
         if(newStopLoss > currentStopLoss && bidPrice > BEThreshold)
         {
            request.action = TRADE_ACTION_SLTP;
            request.symbol = _Symbol;
            request.comment = "BE. " + " | " + _Symbol;
            request.sl = newStopLoss;
            
            bool  sent = OrderSend(request,result);
            if(!sent) Print("OrderSend BE error: ", GetLastError());
         }
      }
      
      
      else if(posSymbol == _Symbol && posType == ORDER_TYPE_SELL)
      {
         double askPrice = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
         double BEThreshold = openPrice - (pBEFixedPoints*_Point);
          
         if(newStopLoss < currentStopLoss && askPrice < BEThreshold)
         {
            request.action = TRADE_ACTION_SLTP;
            request.symbol = _Symbol;
            request.comment = "BE. " + " | " + _Symbol;
            request.sl = newStopLoss;
            
            bool  sent = OrderSend(request,result);
            if(!sent) Print("OrderSend BE error: ", GetLastError());
         }
      }
  }
}

double AdjustAboveStopLevel(double pCurrentPrice, double pPriceToAdjust, int pPointsToAdd = 10)
{
   double adjustedPrice = pPriceToAdjust;
   
   double point = SymbolInfoDouble(_Symbol, SYMBOL_POINT);
   long stopsLevel = SymbolInfoInteger(_Symbol, SYMBOL_TRADE_STOPS_LEVEL);
   
   if(stopsLevel > 0)
   {
      double stopsLevelPrice = stopsLevel * point; //stops level points in price 
      stopsLevelPrice = pCurrentPrice + stopsLevelPrice; //stops price level - distance from bid or ask
      
      double addPoints = pPointsToAdd * point; //Points that will be added/substraced to stop level price to make sure we respect the distance fixed by stops level
      
      if(adjustedPrice <= stopsLevelPrice + addPoints)
      {
         adjustedPrice = stopsLevelPrice + addPoints;
         Print("Price adjust above stop level to " + string(adjustedPrice));
      }
         
   }
   
   return adjustedPrice;
   
}


double AdjustBelowStopLevel(double pCurrentPrice, double pPriceToAdjust, int pPointsToAdd = 10)
{
   double adjustedPrice = pPriceToAdjust;
   
   double point = SymbolInfoDouble(_Symbol, SYMBOL_POINT);
   long stopsLevel = SymbolInfoInteger(_Symbol, SYMBOL_TRADE_STOPS_LEVEL);
   
   if(stopsLevel > 0)
   {
      double stopsLevelPrice = stopsLevel * point; //stops level points in price 
      stopsLevelPrice = pCurrentPrice - stopsLevelPrice; //stops price level - distance from bid or ask
      
      double addPoints = pPointsToAdd * point; //Points that will be added/substraced to stop level price to make sure we respect the distance fixed by stops level
      
      if(adjustedPrice >= stopsLevelPrice - addPoints)
      {
         adjustedPrice = stopsLevelPrice - addPoints;
         Print("Price adjust below stop level to " + string(adjustedPrice));
      }
         
   }
   return adjustedPrice;
   
}