# Research findings: AetherTrade HFT

## Decision: Hardware NASDAQ ITCH 5.0 Parser
- **Rationale**: Software parsing adds 5-10μs of jitter. Hardware implementation ensures deterministic latency.
- **Alternatives considered**: Vendor Feed Handler IPs (Rejected due to cost and licensing latency).

## Decision: PCIe XDMA Driver
- **Rationale**: XDMA is standard for UltraScale+ and provides robust DMA-to-Host transfers.
- **Alternatives considered**: Custom DMA IP (Rejected for initial phase due to complexity).
