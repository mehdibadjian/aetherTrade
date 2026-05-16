# Deep Dive: Software Control Path

The "Control Path" runs on the host CPU and manages complex alpha logic, order tracking, and UI telemetry.

## Alpha Strategy Engine (C++)
The engine is a single-threaded, lock-free loop that processes hardware signals and market data.

### Deterministic Execution
To eliminate "jitter" (unexpected latency spikes), we use three key techniques:
1.  **CPU Pinning**: Using `pthread_setaffinity_np` to lock the trading thread to a specific physical core.
2.  **Core Isolation**: Using the `isolcpus` Linux kernel parameter to prevent the OS from scheduling other tasks on the trading core.
3.  **Busy-Wait Polling**: We never `sleep()` or `wait()`. We poll the DMA ring buffer continuously to minimize wakeup latency.

```mermaid
graph TD
    subgraph "Trading Thread (Core 1)"
        Poll[Poll DMA Buffer] --> Detect[Signal Detected?]
        Detect -->|Yes| Alpha[Execute Alpha Model]
        Alpha --> Signal[Send PCIe Signal]
        Signal --> Poll
        Detect -->|No| Poll
    end
    
    subgraph "Management Thread (Core 2)"
        Log[Log to Disk]
        UI[Update UI Metrics]
        EOD[End-of-Day Exit]
    end

    Poll -.->|L3 Cache| Alpha
```

## PCIe Communication Layer
We utilize the **AMD XDMA** driver for data movement.
*   **H2C (Host to Card)**: Used for updating risk limits and sending alpha signals.
*   **C2H (Card to Host)**: Used for streaming parsed market data ticks to the Alpha engine.
*   **Performance**: PCIe Gen4 x16 provides ~31.5 GB/s throughput with sub-microsecond latency for small transfers.

## Alpha Logic Implementation
Strategy logic is modularized in `src/strategy_engine.cpp`.
*   **State Machine**: Tracks the current inventory and PnL.
*   **Signals**: Hardware-derived signals (e.g., Book Imbalance) are merged with software-derived signals (e.g., Statistical Arbitrage).

## Data Logging
All trades and raw market data are logged in binary format for post-trade analysis.
*   **Format**: Custom binary format to minimize I/O overhead.
*   **Storage**: NVMe-backed write buffer.
