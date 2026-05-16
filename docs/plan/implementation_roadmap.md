# Implementation Roadmap: AetherTrade Hybrid HFT

This roadmap tracks the development of the AetherTrade system, from hardware acceleration to the high-performance software engine.

## System Architecture

```mermaid
graph TD
    subgraph "Hardware (FPGA)"
        MAC[10GbE MAC]
        Parse[Feed Handler]
        Book[Order Book]
        Risk[Risk Core]
        MAC --> Parse --> Book --> Risk
    end

    subgraph "Software (Host)"
        DMA[PCIe DMA]
        Alpha[Alpha Engine]
        OMS[OMS/PnL]
        DMA <--> Alpha --> OMS
    end

    Risk <--> DMA
```

## Implementation Status Tracker

### 🏗️ Foundation & Scaffolding
- [x] **Project Structure**: Directories and boilerplate created.
- [x] **Top-Level RTL**: `hft_top.v` integrated with placeholder logic.
- [x] **HLS Core**: `risk_check_core.cpp` implemented for basic compliance.
- [x] **Strategy Engine**: `strategy_engine.cpp` with cross-platform thread pinning (macOS/Linux).
- [x] **Premium UI**: `ui/index.html` with glassmorphism dashboard.

### ⚡ Hardware "Fast Path"
- [ ] **10GbE Parser**: Implement NASDAQ ITCH 5.0 binary protocol handler.
- [ ] **URAM Order Book**: High-density L2 book implementation.
- [ ] **Risk Engine Refinement**: Add price-band and wash-trade prevention.
- [ ] **FIX/Binary Generator**: Direct wire-level order formatting.

### 🧠 Software "Control Path"
- [ ] **PCIe DMA Layer**: Integrate XDMA/QDMA driver for zero-copy transfers.
- [ ] **Alpha Logic**: Implement Mean Reversion and Volume Imbalance models.
- [ ] **Logging Engine**: Binary-formatted lock-free logger for market data.
- [ ] **UI Integration**: Connect dashboard to live engine signals via ZeroMQ/WebSockets.

### 🧪 Verification & Benchmarking
- [ ] **SystemVerilog Testbench**: PCAP-based simulation for feed handlers.
- [ ] **Hardware Timestamping**: PTP/IEEE-1588 synchronization for profiling.
- [ ] **Shadow Trading**: Live exchange connectivity in non-executing mode.

---

## Strategic Direction
Our goal is to reach **0.8μs Tick-to-Trade** latency by the end of the Hardware Phase. We will prioritize the **NASDAQ ITCH** feed handler as our first market gateway.
