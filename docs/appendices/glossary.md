# Glossary of Terms

This glossary provides definitions for industry-specific and project-specific terms used throughout the AetherTrade documentation.

## HFT & Trading Terms
*   **Tick**: The smallest measurable unit of price change or a single market event (quote/trade).
*   **Order Book**: A real-time list of buy and sell orders for a specific security.
*   **PnL (Profit and Loss)**: The financial result of trading activities.
*   **L2/L3 Feed**: Market data depth. L2 shows price aggregates; L3 shows individual orders.
*   **Slippage**: The difference between the expected price of a trade and the actual price.
*   **Book Imbalance**: A signal derived from the difference between the volume of buy orders and sell orders.

## FPGA & Hardware Terms
*   **HDL (Hardware Description Language)**: Code that describes hardware gates (e.g., Verilog, VHDL).
*   **HLS (High-Level Synthesis)**: Technology that compiles C++ into RTL (hardware).
*   **URAM (UltraRAM)**: High-density memory blocks in AMD FPGAs used for large order books.
*   **DSP (Digital Signal Processor)**: Hardware blocks optimized for mathematical operations.
*   **WNS (Worst Negative Slack)**: The amount of time by which the worst-case path fails its timing constraint. Must be positive for a valid design.
*   **CDC (Clock Domain Crossing)**: Passing signals between different clock regions. Requires safety synchronization.

## Software & Systems Terms
*   **Kernel Bypass**: Bypassing the OS network stack to reduce latency (e.g., using DPDK).
*   **CPU Pinning**: Restricting a process or thread to run on a specific CPU core.
*   **Zero-Copy**: A data transfer method that avoids redundant memory copies between buffers.
*   **Jitter**: Variability in latency over time. In HFT, we strive for "zero jitter."
*   **DMA (Direct Memory Access)**: Allowing hardware components to access host memory directly without CPU involvement.
*   **PCAP**: A file format for capturing network traffic, used in AetherTrade for backtesting and simulation replay.
