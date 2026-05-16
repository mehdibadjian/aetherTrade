# Project Overview: AetherTrade

AetherTrade is a state-of-the-art hybrid HFT system designed to minimize tick-to-trade latency using AMD Alveo FPGAs and high-performance C++.

## Project Goals
1.  **Deterministic Latency**: Achieve sub-microsecond tick-to-trade with zero-jitter execution.
2.  **Hardware-Software Co-Design**: Offload protocol parsing and risk checks to hardware while keeping alpha models flexible in software.
3.  **Modern Aesthetics**: Provide a premium real-time monitoring interface for traders and developers.

## Repository Structure

```mermaid
graph LR
    Root[AetherTrade Root]
    Root --> HDL[hdl/]
    Root --> HLS[hls/]
    Root --> SRC[src/]
    Root --> UI[ui/]
    Root --> DOCS[docs/]

    HDL -->|Verilog| Top[hft_top.v]
    HLS -->|C++| Risk[risk_check_core.cpp]
    SRC -->|C++| Engine[strategy_engine.cpp]
    UI -->|HTML/CSS| Dashboard[index.html]
    DOCS -->|Markdown| Wiki[Wiki/README.md]
```

### Directory Descriptions

*   **`hdl/`**: Contains the top-level Verilog modules and infrastructure for the FPGA fabric (MACs, DMA, Interconnect).
*   **`hls/`**: Contains Vitis HLS cores. This is where high-level logic is compiled into optimized hardware gates.
*   **`src/`**: The C++ software suite. This includes the strategy engine, driver wrappers, and management utilities.
*   **`ui/`**: The modern dashboard for real-time visualization of book depth, latency, and risk status.
*   **`docs/`**: Technical documentation and onboarding guides (this wiki).
*   **`skills/`**: Reference materials and AI-assisted methodology guides (e.g., AMD UltraFast).
