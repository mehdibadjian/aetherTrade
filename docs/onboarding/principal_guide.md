# Principal-Level Guide: AetherTrade Architecture

This guide is intended for senior architects and principal engineers. it focuses on the core design invariants that enable AetherTrade to maintain a sub-microsecond tick-to-trade profile while supporting complex software-based alpha models.

## The Core Architectural Insight

> **Hybrid Partitioning Invariant**: *Latency is a hardware problem; complexity is a software problem.*

The system bifurcates the execution path into two distinct domains:
1.  **The Fast Path (Hardware)**: Deterministic, O(1) complexity, implemented in RTL/HLS.
2.  **The Control Path (Software)**: Flexible, ML-capable, implemented in C++20 with hardware-enforced determinism (thread pinning).

### System Architecture Diagram

```mermaid
graph TD
    subgraph "Exchange"
        Feed[10GbE Network Feed]
        Orders[10GbE Order Entry]
    end

    subgraph "AMD Alveo FPGA (Fast Path)"
        MAC[10GbE MAC/PCS]
        Parser[Feed Handler / Parser]
        Book[Hardware Order Book]
        Risk[Pre-Trade Risk Engine]
        Gen[Order Generator / FIX]
        
        MAC --> Parser
        Parser --> Book
        Book --> Risk
        Risk --> Gen
        Gen --> MAC
    end

    subgraph "Host Server (Control Path)"
        DMA[Zero-Copy PCIe DMA]
        Alpha[Alpha Strategy Engine]
        OMS[Order Management System]
        UI[Real-time Dashboard]

        DMA <--> Alpha
        Alpha --> OMS
        Alpha <--> UI
    end

    Parser -.->|Tick Data| DMA
    Alpha -.->|Signal| Risk
```

## Critical Design Invariants

### 1. One-Cycle Risk Check
To ensure we never send an illegal order to the exchange, the risk engine in `hls/risk_check_core.cpp` is designed to be fully pipelined with `II=1`. This ensures that even during massive market bursts, risk checks execute in <10ns at 300MHz.

### 2. Zero-Jitter Software Loop
The C++ engine (`src/strategy_engine.cpp`) utilizes `pthread_setaffinity_np` to isolate its execution to a specific physical core. This prevents OS context switches from introducing micro-stutters during critical trading windows.

## Design Tradeoffs
*   **URAM vs. HBM**: We prioritize URAM/BRAM for the Order Book to achieve nanosecond lookups, reserving HBM for large statistical tables used by the Alpha engine.
*   **HLS vs. RTL**: We use HLS for logic-heavy modules (Risk Engine) to allow rapid compliance updates, while maintaining RTL for protocol-level modules (Feed Handler) where cycle-exact timing is mandatory.

## Reading Order
1.  [hls/risk_check_core.cpp](file:///Users/pappi/Desktop/dev/Xilinx:AMD%20UltraFast%20Design%20Methodology%20Guide/hls/risk_check_core.cpp): Understand the compliance invariants.
2.  [hdl/hft_top.v](file:///Users/pappi/Desktop/dev/Xilinx:AMD%20UltraFast%20Design%20Methodology%20Guide/hdl/hft_top.v): Understand how the FPGA fabric is laid out.
3.  [src/strategy_engine.cpp](file:///Users/pappi/Desktop/dev/Xilinx:AMD%20UltraFast%20Design%20Methodology%20Guide/src/strategy_engine.cpp): See how software interacts with the hardware signals.
