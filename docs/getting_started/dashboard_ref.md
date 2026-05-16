# Dashboard Quick Reference

The AetherTrade Dashboard (`ui/index.html`) provides a real-time window into the hardware's state and execution performance.

## Key Metrics

### 1. Tick-to-Trade Latency
*   **Location**: Header Status Badge.
*   **Description**: The end-to-end time from a packet entering the FPGA to an order exiting the FPGA.
*   **Target**: < 1.0μs.

### 2. Daily PnL
*   **Description**: Cumulative profit and loss for the current trading session.
*   **Color Coding**: Green for positive, Red for negative.

### 3. Hardware Order Book Flux
*   **Description**: A visualization of market depth as maintained in the FPGA's URAM.
*   **Interpreting**: High flux indicates high volatility or "iceberg" order detection.

## UI Navigation

```mermaid
mindmap
  root((Dashboard))
    Performance
      Tick-to-Trade
      Success Rate
      Risk Rejections
    Trading
      Daily PnL
      Open Positions
      Recent Signals
    Visualization
      Order Book Flux
      Latency Heatmap
```

## Running the Dashboard
Since the dashboard is built with modern CSS and glassmorphism, it is best viewed in a Chromium-based browser (Chrome, Edge).

To run locally:
```bash
# Using a simple python server
python3 -m http.server 8000
```
Then navigate to `http://localhost:8000/ui/index.html`.

## Aesthetic Philosophy
The dashboard uses **Glassmorphism**:
*   **Translucency**: Cards are semi-transparent (`rgba(16, 24, 39, 0.7)`).
*   **Blur**: `backdrop-filter: blur(12px)` for a frosted-glass effect.
*   **Vibrant Accents**: Neon blue and green for "live" data.
