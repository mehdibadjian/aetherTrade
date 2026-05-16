# Environment Setup

To build and run AetherTrade, you need a specialized environment for both hardware and software development.

## Hardware Requirements
*   **Target Card**: AMD Alveo U50, U55C, or U250.
*   **Server**: Host machine with PCIe Gen4/Gen5 support and at least 64GB RAM.
*   **Networking**: Low-latency 10GbE or 25GbE switch.

## Software Prerequisites

### 1. AMD Vivado & Vitis HLS
Used for compiling the RTL and HLS cores.
*   **Version**: 2023.2 or later recommended.
*   **Licenses**: Ensure you have the Alveo accelerator license.

### 2. C++ Development Suite
Used for the Alpha Engine and driver communication.
*   **Compiler**: GCC 12+ or Clang 15+ (for C++20 support).
*   **Libraries**: `pthread`, `zeromq` (optional for UI communication).

### 3. Drivers (XRT / XDMA)
Download and install from the [AMD Support Site](https://www.xilinx.com/support/download.html).
*   **XRT**: Xilinx Runtime for Alveo.
*   **XDMA/QDMA**: PCIe DMA drivers for host-FPGA communication.

## Setup Flowchart

```mermaid
flowchart TD
    Start[Install Ubuntu 22.04 LTS] --> Vitis[Install Vivado & Vitis HLS]
    Vitis --> XRT[Install XRT & Alveo Shell]
    XRT --> BuildHLS[Compile HLS: risk_check_core.cpp]
    BuildHLS --> BuildCPP[Compile C++: strategy_engine.cpp]
    BuildCPP --> Ready[System Ready for Benchmarking]
```

## Quick Check
Run the following command to verify your FPGA card is detected:
```bash
xbutil examine
```
You should see your Alveo card listed with status `READY`.
