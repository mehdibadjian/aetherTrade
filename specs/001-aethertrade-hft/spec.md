# Feature Specification: AetherTrade Hybrid HFT

**Feature Branch**: `001-aethertrade-hft`

**Created**: 2026-05-16

**Status**: Draft

**Input**: User description: "implementation_roadmap.md"

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Low-Latency Market Data Processing (Priority: P1)

As a quantitative trader, I want the system to parse NASDAQ ITCH 5.0 feeds in hardware so that I can maintain sub-microsecond tick-to-trade latency.

**Why this priority**: Latency is the primary competitive advantage in HFT. Hardware parsing is the first step in the critical path.

**Independent Test**: Can be tested by replaying NASDAQ ITCH 5.0 PCAP files through the 10GbE MAC and verifying correctly parsed messages in the HLS risk core.

**Acceptance Scenarios**:

1. **Given** a valid ITCH 5.0 message, **When** processed by the hardware parser, **Then** the message fields (Type, Stock, Price, Shares) are correctly extracted and passed to the order book.
2. **Given** a high-volume burst of messages, **When** processed by the parser, **Then** no messages are dropped and latency remains within 100ns for the parsing stage.

---

### User Story 2 - Real-Time Risk Compliance (Priority: P1)

As a risk manager, I want all trades to be validated against price-band and wash-trade rules in hardware before being sent to the wire.

**Why this priority**: Compliance is mandatory for exchange connectivity. Hardware implementation ensures risk checks don't add significant jitter.

**Independent Test**: Can be tested by simulating "bad" orders (out of band or self-matching) and verifying they are blocked by the `risk_check_core`.

**Acceptance Scenarios**:

1. **Given** an order exceeding the price band, **When** checked by the risk core, **Then** the order is blocked and an error signal is sent to the software layer.

---

### User Story 3 - Strategy Execution Dashboard (Priority: P2)

As a trader, I want to monitor live engine signals and PnL via a high-performance dashboard.

**Why this priority**: Operational visibility is necessary for monitoring performance and responding to market events.

**Independent Test**: Can be tested by launching the strategy engine and verifying that data is rendered on the `ui/index.html` page via WebSocket updates.

**Acceptance Scenarios**:

1. **Given** the strategy engine is running, **When** a trade occurs, **Then** the dashboard updates the PnL and trade log instantly.

---

### Edge Cases

- **Message Corruption**: What happens when the 10GbE parser receives a malformed ITCH 5.0 packet? (Assumption: Packet is dropped and an error counter is incremented).
- **PCIe Backpressure**: How does the system handle the Alpha engine being unable to keep up with DMA transfers? (Assumption: Lock-free ring buffer handles overflows with logging).

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: System MUST support NASDAQ ITCH 5.0 binary protocol parsing in FPGA logic.
- **FR-002**: System MUST maintain an L2 Order Book in URAM for top-of-book tracking.
- **FR-003**: System MUST perform pre-trade risk checks (Price-Band, Wash-Trade) with < 50ns overhead.
- **FR-004**: System MUST support zero-copy DMA transfers between FPGA and Host using XDMA/QDMA.
- **FR-005**: Software layer MUST provide cross-platform thread pinning for low-jitter strategy execution.

### Key Entities *(include if feature involves data)*

- **MarketMessage**: Represents a single ITCH 5.0 message (Price, Quantity, Stock, Timestamp).
- **OrderBookEntry**: Represents a price level in the L2 book.
- **RiskSignal**: Represents the result of a risk check (Pass, Blocked + Reason).

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: Achieves < 0.8μs Tick-to-Trade latency in benchmarks.
- **SC-002**: Hardware parser handles full 10Gbps line rate without drops.
- **SC-003**: Risk core blocks 100% of invalid trade attempts in simulations.
- **SC-004**: Strategy engine maintains stable thread affinity with < 10μs jitter.

## Assumptions

- **Target Hardware**: System is designed for Xilinx UltraScale+ FPGAs (using URAM).
- **Connectivity**: 10GbE SFP+ connection for market data feeds.
- **Software OS**: Linux is the primary target for production, though macOS is supported for development.
- **Protocols**: Initial implementation focuses on NASDAQ ITCH 5.0 and FIX binary.
