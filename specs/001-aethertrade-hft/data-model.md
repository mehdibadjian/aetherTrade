# Data Model: AetherTrade HFT

## Hardware Entities (URAM Layout)

### OrderBookEntry (64-bit)
- `Price`: 32-bit unsigned
- `Quantity`: 24-bit unsigned
- `Side`: 1-bit (Buy/Sell)
- `Reserved`: 7-bit

## Software Entities (Host Memory)

### StrategyState
- `CurrentPosition`: int64
- `RealizedPnL`: float64
- `AlphaSignal`: float32
