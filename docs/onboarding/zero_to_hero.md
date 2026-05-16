# Zero-to-Hero Learning Path

Welcome to AetherTrade! This guide will take you from a newcomer to a contributor in three progressive stages.

## Part I: Foundations (FPGA vs. Software)

If you are coming from a traditional software background (Python, Java), hardware design requires a mental shift from *sequential* execution to *spatial* execution.

| Concept | Software (Python/C++) | Hardware (Verilog/HLS) |
| :--- | :--- | :--- |
| **Execution** | Line-by-line (Sequential) | All at once (Parallel) |
| **Latency** | Microseconds (μs) | Nanoseconds (ns) |
| **Data Flow** | Function calls | Streaming (AXI-Stream) |
| **Safety** | Unit tests / Exceptions | Design Rule Checks (DRC) |

## Part II: The "Tick-to-Trade" Pipeline

The goal of AetherTrade is to react to a market "tick" and send a "trade" in the shortest time possible.

### Pipeline Flow

```mermaid
sequenceDiagram
    participant Ex as Exchange
    participant MAC as 10GbE MAC
    participant FH as Feed Handler
    participant RC as Risk Check (HLS)
    participant OG as Order Generator
    
    Ex->>MAC: Ethernet Frame
    MAC->>FH: L2/L3 Packet
    FH->>RC: Parsed Tick (AXI-S)
    Note over RC: Approve in 1 cycle
    RC->>OG: Decision
    OG->>MAC: FIX/Binary Order
    MAC->>Ex: Response
```

## Part III: Your First Contribution

To start contributing, follow these steps:
1.  **Build the HLS core**: Run Vitis HLS on `hls/risk_check_core.cpp` and review the latency report.
2.  **Simulation**: Open the testbench (coming soon) to see how the Feed Handler decodes a NASDAQ ITCH packet.
3.  **Dashboard**: Run a local server for `ui/index.html` to visualize the system state.

## Appendices

### Term Glossary
*   **Tick**: A single price or volume update from the exchange.
*   **WNS (Worst Negative Slack)**: A timing metric in Vivado. If WNS < 0, your design is too slow for the clock.
*   **Kernel Bypass**: Techniques (like DPDK or Solarflare EFVI) to send data from the NIC to software without touching the OS kernel.
*   **AXI-Stream**: The standard protocol for moving data between FPGA modules.

### Key Files
*   `hdl/hft_top.v`: The hardware blueprint.
*   `src/strategy_engine.cpp`: The brain of the software side.
