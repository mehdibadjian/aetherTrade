# Implementation Plan: AetherTrade Hybrid HFT

**Branch**: `001-aethertrade-hft` | **Date**: 2026-05-16 | **Spec**: [specs/001-aethertrade-hft/spec.md]

## Summary

The AetherTrade system aims to deliver sub-microsecond tick-to-trade latency by implementing a hybrid hardware/software architecture. The "Fast Path" is accelerated on Xilinx UltraScale+ FPGAs using 10GbE MAC, custom protocol parsers, and URAM-based order books, while the "Control Path" runs on high-performance host CPU cores with zero-copy DMA and lock-free logging.

## Technical Context

**Language/Version**: Verilog (HDL), C++ (HLS & Software), Python (Verification)

**Primary Dependencies**: Xilinx Vivado/Vitis, XDMA/QDMA Drivers, ZeroMQ/WebSockets for UI.

**Storage**: URAM for hardware order book, binary logs for host data.

**Testing**: SystemVerilog PCAP testbench, C++ unit tests, benchmark profiling.

**Target Platform**: Xilinx UltraScale+ FPGA + Linux Host (with CPU pinning).

**Project Type**: Hybrid Hardware/Software System

**Performance Goals**: < 0.8μs Tick-to-Trade latency, 10Gbps line rate parsing.

**Constraints**: Hardware risk checks < 50ns, sub-10μs software jitter.

**Scale/Scope**: Full hardware parsing/matching path, integrated software alpha engine.

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

- [x] **Latency First**: All design decisions prioritize minimum cycle counts.
- [x] **Hardware/Software Co-design**: Explicit partitioning between FPGA and Host.
- [x] **Zero-Copy Data Flow**: No unnecessary copies in the critical path.

## Project Structure

### Documentation (this feature)

```text
specs/001-aethertrade-hft/
├── spec.md              # Functional specification
├── plan.md              # This file
├── research.md          # Hardware/software partitioning and latency research
├── data-model.md        # Hardware URAM schemas and Host memory layouts
├── quickstart.md        # Environment setup for FPGA builds and Host testing
├── contracts/           # DMA register maps and API schemas
└── tasks.md             # Implementation tasks
```

### Source Code (repository root)

```text
hdl/
├── hft_top.v            # Top-level FPGA integration
└── parser/              # NASDAQ ITCH 5.0 logic
hls/
└── risk_check_core.cpp  # HLS Risk Engine
src/
├── strategy_engine.cpp  # Host CPU Strategy Logic
└── dma/                 # XDMA/QDMA Integration
ui/
└── index.html           # Monitoring Dashboard
```

**Structure Decision**: Hybrid structure with separate folders for Verilog (HDL), High-Level Synthesis (HLS), and Host Source (src).

## Complexity Tracking

| Violation | Why Needed | Simpler Alternative Rejected Because |
|-----------|------------|-------------------------------------|
| Custom 10GbE Parser | Standard IP cores are often too generic/latent | Vendor IP adds 200ns+ jitter for protocol-specific parsing. |
| URAM Order Book | Need single-cycle access to depth | BRAM/DDR has insufficient density or too high latency. |
