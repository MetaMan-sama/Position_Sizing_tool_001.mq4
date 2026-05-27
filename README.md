# 📏 Advanced Position Sizing Calculator — `Position_Sizing_tool_001.mq4`

> **MQL4 Script for MetaTrader 4**  
> Calculates the optimal lot size for any trade based on account balance, risk percentage, stop loss distance, and optional ATR-based volatility adjustment — with full broker constraint compliance and margin validation.

---

## Overview

Proper position sizing is the cornerstone of professional risk management. This script takes the guesswork out of lot size calculation by computing the mathematically correct position size for any given risk tolerance and stop loss distance, then validating the result against your broker's minimum/maximum lot constraints and available margin.

It supports two modes:

- **Standard mode** — fixed risk percentage and stop loss in pips
- **Volatility-adjusted mode** — ATR-based adjustment that scales position size with current market volatility

All results are output to the MT4 Experts log for full transparency.

---

## How It Works

**Core Calculation:**

```
riskAmount     = (RiskPercentage / 100) × AccountBalance
stopLossValue  = StopLossPips × Point × atrMultiplier
lotSize        = riskAmount / (stopLossValue / tickValue)
```

**Broker Constraint Normalization:**

```
lotSize = floor(lotSize / lotStep) × lotStep
lotSize = clamp(lotSize, minLot, maxLot)
```

**ATR Volatility Adjustment (optional):**

```
atrMultiplier = ATR(D1, 14) / StopLossPips
```

When `ConsiderVolatility = true`, the ATR multiplier scales the effective stop loss value, naturally reducing lot size during high-volatility conditions.

**Margin Validation:**

```
requiredMargin = lotSize × marginRequiredPerLot
if requiredMargin > AccountFreeMargin() → Warning logged
```

---

## Input Parameters

| Parameter | Default | Type | Description |
|---|---|---|---|
| `RiskPercentage` | `1.0` | double | Percentage of account balance to risk per trade |
| `StopLossPips` | `50` | double | Stop loss distance in pips |
| `Leverage` | `100` | double | Account leverage (used for reference) |
| `TargetSymbol` | `""` | string | Symbol to calculate for (empty = current chart) |
| `ConsiderVolatility` | `false` | bool | Enable ATR-based lot size adjustment |

---

## Example Output

```
Position Sizing Tool Results:
Symbol: EURUSD
Account Balance: 10000.00
Risk Percentage: 1.0%
Stop Loss (Pips): 50
Tick Value: 1.00
Lot Step: 0.01
Minimum Lot: 0.01
Maximum Lot: 100.00
Calculated Lot Size: 0.20
Margin Required for Trade: 200.00
```

If margin is insufficient:
```
Warning: Not enough free margin to open this trade.
```

---

## Installation

1. Copy `Position_Sizing_tool_001.mq4` to:
   ```
   MetaTrader 4/MQL4/Scripts/
   ```
2. Restart MT4 or right-click **Navigator** → **Refresh**
3. Drag onto the chart of the instrument you want to trade
4. Enter your risk parameters and click **OK**
5. Read the calculated lot size from the Experts log

---

## Risk Management Guide

| Account Size | Risk % | Result |
|---|---|---|
| $1,000 | 1% | Risk $10 per trade |
| $5,000 | 1% | Risk $50 per trade |
| $10,000 | 2% | Risk $200 per trade |
| $50,000 | 0.5% | Risk $250 per trade |

**Professional standard:** Most institutional traders risk 0.5%–2% per trade. Exceeding 3% per trade significantly increases the probability of account drawdown.

---

## Volatility Adjustment Mode

When `ConsiderVolatility = true`, the script fetches the 14-period ATR from the D1 chart and computes a multiplier:

```
ATR = 0.0080 (80 pips equivalent)
StopLossPips = 50
atrMultiplier = 0.0080 / 50 = 0.00016
```

This reduces lot size in high-volatility environments, preventing oversized positions when markets are ranging widely.

**Best for:** Commodity pairs, JPY crosses, and instruments with variable daily ranges.

---

## Broker Constraint Details

The script automatically retrieves and enforces:

| Constraint | MT4 Function |
|---|---|
| Lot step | `MarketInfo(MODE_LOTSTEP)` |
| Minimum lot | `MarketInfo(MODE_MINLOT)` |
| Maximum lot | `MarketInfo(MODE_MAXLOT)` |
| Tick value | `MarketInfo(MODE_TICKVALUE)` |
| Margin per lot | `MarketInfo(MODE_MARGINREQUIRED)` |

---

## Requirements

- MetaTrader 4 (Build 600+)
- `#property strict` compliance (enforced)
- Valid account balance (live or demo)
- Symbol must be available and have market data

---

## Disclaimer

This script is provided for **educational and informational purposes only**. Position sizing calculations depend on broker-specific tick values and margin requirements which vary across instruments and account types. Always verify the output before placing a live trade. The author accepts no responsibility for trading losses.

---

## License

MIT License — free to use, modify, and distribute with attribution.
