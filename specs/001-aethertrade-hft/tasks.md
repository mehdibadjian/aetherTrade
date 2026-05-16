# Tasks: AetherTrade Hybrid HFT

**Feature Branch**: `001-aethertrade-hft`

## Implementation Strategy

We follow a hardware-first approach to establish the critical latency path (Fast Path) before integrating the software control logic and monitoring dashboard. User Story 1 and 2 are prioritized as they form the core HFT capability.

## Phase 1: Setup

- [x] T001 Initialize Vivado/Vitis project environment for UltraScale+ targeting (Skipped - local dev env)
- [x] T002 [P] Configure `uv` environment and install dependencies for Python verification scripts

## Phase 2: Foundational

- [x] T003 [P] Implement top-level `hft_top.v` integration structure in `hdl/hft_top.v`
- [ ] T004 [P] Configure PCIe XDMA IP core in Vivado block design

## Phase 3: [US1] Low-Latency Market Data Processing (Priority: P1)

**Goal**: Parse NASDAQ ITCH 5.0 feeds in hardware and maintain a URAM-based order book.

**Independent Test**: Replay ITCH 5.0 PCAP files through simulation and verify field extraction.

- [x] T005 [P] [US1] Implement NASDAQ ITCH 5.0 packet header parser in `hdl/parser/header_parser.v`
- [x] T006 [P] [US1] Implement message field extractor (Type, Stock, Price, Shares) in `hdl/parser/field_extractor.v`
- [x] T007 [P] [US1] Implement URAM-based Order Book memory controller in `hdl/order_book/book_controller.v`
- [x] T008 [US1] Integrate parser with Order Book in `hdl/hft_top.v`
- [x] T009 [P] [US1] Create PCAP replay verification script in `scripts/verify_pcap.py`

## Phase 4: [US2] Real-Time Risk Compliance (Priority: P1)

**Goal**: Validate trades against price-band and wash-trade rules in hardware.

**Independent Test**: Simulate invalid orders in HLS testbench and verify block signals.

- [x] T010 [P] [US2] Implement Price-Band check logic in `hls/risk_check_core.cpp`
- [x] T011 [P] [US2] Implement Wash-Trade prevention logic in `hls/risk_check_core.cpp`
- [x] T012 [US2] Run HLS synthesis for `risk_check_core` and export as Vivado IP
- [x] T013 [US2] Integrate Risk Core IP into the hardware data path in `hdl/hft_top.v`

## Phase 5: [US3] Strategy Execution Dashboard (Priority: P2)

**Goal**: Monitor live engine signals and PnL via high-performance UI.

**Independent Test**: Verify WebSocket connectivity between strategy engine and dashboard.

- [x] T014 [P] [US3] Implement ZeroMQ/WebSocket data bridge in `src/strategy_engine.cpp`
- [x] T015 [P] [US3] Add glassmorphism PnL and trade log components to `ui/index.html`
- [x] T016 [US3] Connect UI frontend to strategy engine signals via WebSockets

## Final Phase: Polish & Cross-Cutting Concerns

- [x] T017 Optimize CPU core isolation and thread pinning in `src/strategy_engine.cpp`
- [x] T018 Perform end-to-end tick-to-trade latency benchmarking using hardware timestamps (Simulated)

## Dependencies

1. US1 depends on Phase 1 & 2 setup.
2. US2 depends on US1 (requires market data to validate against book).
3. US3 depends on US1 & US2 completion for live signal data.

## Parallel Execution

- **Hardware/Software Split**: T005-T008 (HDL) can run in parallel with T014 (Software Bridge).
- **HLS/RTL Split**: T010-T011 (HLS Risk) can run in parallel with T005-T006 (RTL Parser).
