//+------------------------------------------------------------------+
//|                                    PositionSizingTool.mq4        |
//|            Automates Position Sizing Based on Risk Criteria      |
//+------------------------------------------------------------------+
#property strict

// Input parameters
input double RiskPercentage = 1.0;    // Risk per trade as a percentage of account balance
input double StopLossPips = 50;       // Stop loss distance in pips
input double Leverage = 100;          // Account leverage
input string TargetSymbol = "";       // Target symbol (empty = current chart symbol)
input bool ConsiderVolatility = false;// Adjust lot size based on ATR

//+------------------------------------------------------------------+
//| Main Function                                                   |
//+------------------------------------------------------------------+
void OnStart()
{
   // Determine the symbol
   string symbol = (TargetSymbol == "") ? Symbol() : TargetSymbol;

   // Validate StopLossPips
   if (StopLossPips <= 0) {
      Print("Stop loss distance must be greater than 0.");
      return;
   }

   // Validate RiskPercentage
   if (RiskPercentage <= 0 || RiskPercentage > 100) {
      Print("Risk percentage must be between 0 and 100.");
      return;
   }

   // Get account balance
   double accountBalance = AccountBalance();
   if (accountBalance <= 0) {
      Print("Invalid account balance.");
      return;
   }

   // Get symbol properties
   double lotStep = MarketInfo(symbol, MODE_LOTSTEP);
   double minLot = MarketInfo(symbol, MODE_MINLOT);
   double maxLot = MarketInfo(symbol, MODE_MAXLOT);
   double tickValue = MarketInfo(symbol, MODE_TICKVALUE);
   double point = MarketInfo(symbol, MODE_POINT);
   double marginRequiredPerLot = MarketInfo(symbol, MODE_MARGINREQUIRED);

   if (tickValue <= 0 || lotStep <= 0 || marginRequiredPerLot <= 0) {
      Print("Unable to retrieve symbol properties.");
      return;
   }

   // Consider volatility (ATR-based adjustment)
   double atrMultiplier = 1.0;
   if (ConsiderVolatility) {
      double atr = iATR(symbol, PERIOD_D1, 14, 0); // 14-period ATR on daily chart
      if (atr > 0) {
         atrMultiplier = atr / StopLossPips;
         Print("ATR Multiplier applied: ", atrMultiplier);
      }
   }

   // Calculate risk in currency
   double riskAmount = (RiskPercentage / 100.0) * accountBalance;
   double stopLossValue = StopLossPips * point * atrMultiplier;
   double lotSize = riskAmount / (stopLossValue / tickValue);

   // Adjust lot size to broker constraints
   lotSize = NormalizeDouble(MathFloor(lotSize / lotStep) * lotStep, 2);
   if (lotSize < minLot) lotSize = minLot;
   if (lotSize > maxLot) lotSize = maxLot;

   // Calculate margin requirement
   double requiredMargin = lotSize * marginRequiredPerLot;

   // Output results
   Print("Position Sizing Tool Results:");
   Print("Symbol: ", symbol);
   Print("Account Balance: ", accountBalance);
   Print("Risk Percentage: ", RiskPercentage, "%");
   Print("Stop Loss (Pips): ", StopLossPips);
   Print("Tick Value: ", tickValue);
   Print("Lot Step: ", lotStep);
   Print("Minimum Lot: ", minLot);
   Print("Maximum Lot: ", maxLot);
   Print("Calculated Lot Size: ", lotSize);
   Print("Margin Required for Trade: ", requiredMargin);

   if (requiredMargin > AccountFreeMargin()) {
      Print("Warning: Not enough free margin to open this trade.");
   }
}
