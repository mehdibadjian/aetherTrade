# Deep Dive: FPGA Fast Path

The "Fast Path" is responsible for all logic executed within the FPGA fabric. This section details the RTL and HLS implementation.

## 10GbE Network Interface
The system uses the **UltraScale+ Integrated 100G Ethernet Subsystem** (configured for 10GbE).
*   **MAC/PCS**: Handles framing and clock recovery.
*   **User Interface**: Data is presented as an AXI-Stream bus (`axis_mac_tdata`).

## Feed Handler (Parser)
Implemented in hand-coded Verilog to ensure cycle-exact decoding of binary protocols.
*   **NASDAQ ITCH Support**: Parsed using a state-machine that processes 64 bits per cycle.
*   **Zero-Copy**: The parser directly updates the Hardware Order Book.

## Hardware Order Book
Stored in **UltraRAM (URAM)** for maximum density and low latency.
*   **Structure**: A sorted array of Price-Level structures.
*   **Complexity**: Updates occur in $O(1)$ time by using parallel comparators for top-of-book levels.

## Pre-Trade Risk Engine (HLS)
The risk core is implemented in C++ and compiled with Vitis HLS.

```mermaid
graph LR
    In[Parsed Order] --> Qty[Qty Check]
    In --> Price[Price Check]
    In --> Pos[Position Check]
    
    Qty --> AND[Decision Logic]
    Price --> AND
    Pos --> AND
    
    AND --> Out[Approve/Reject]
```

### HLS Optimization Directives
We use the following pragmas in `hls/risk_check_core.cpp`:
*   `#pragma HLS PIPELINE II=1`: Force the compiler to process a new order every clock cycle.
*   `#pragma HLS INTERFACE axis`: Use standard streaming interfaces for easy RTL integration.

## UltraFast Methodology Compliance
To achieve 322MHz timing closure on the Alveo U55C, we follow **UG949** guidelines:
*   **Registering Boundaries**: Every AXI-Stream interface has a registered output to break long combinational paths.
*   **Resource Balancing**: Heavy arithmetic (position calculations) is mapped to DSP48 slices using `#pragma HLS bind_op`.
