# AetherTrade Documentation Wiki

Welcome to the AetherTrade Hybrid HFT system documentation. This wiki is designed to guide both senior architects and new contributors through the system's hardware-accelerated "Fast Path" and high-performance software "Control Path".

---

## 🚀 Onboarding

### [Principal-Level Guide](onboarding/principal_guide.md)
*   **The Core Insight**: Hybrid FPGA-Host partitioning for sub-microsecond determinism.
*   **Key Invariants**: One-cycle risk checks and hardware thread pinning.
*   **Reading Order**: Logic flow from the wire to the strategy engine.

### [Zero-to-Hero Learning Path](onboarding/zero_to_hero.md)
*   **Part I**: Foundations of FPGA/HLS vs. Software.
*   **Part II**: The "Tick-to-Trade" pipeline architecture.
*   **Part III**: Building and deploying your first HLS core.

---

## 🛠 Getting Started

### [Project Overview](getting_started/overview.md)
A high-level map of the repository structure (`hdl`, `hls`, `src`, `ui`).

### [Environment Setup](getting_started/setup.md)
Prerequisites for Vitis HLS, C++20, and Alveo card drivers.

### [Dashboard Reference](getting_started/dashboard_ref.md)
How to use the real-time monitoring interface.

---

## 🔍 Deep Dives

### [FPGA Fast Path (HDL/HLS)](deep_dive/hardware.md)
*   **AXI-Stream Integration**: High-throughput data movement.
*   **Pre-Trade Risk Engine**: Compliance logic in nanoseconds.
*   **10GbE MAC Integration**: Low-latency networking.

### [Software Control Path (C++)](deep_dive/software.md)
*   **Alpha Strategy Logic**: Implementing low-latency trading models.
*   **Thread Management**: Zero-jitter execution via pthread affinity.
*   **PCIe Communication**: Zero-copy DMA transfers.

---

## 📚 Appendices
*   [Glossary of Terms](appendices/glossary.md): Tick, WNS, Kernel Bypass, etc.
*   [Key File Reference](appendices/files.md): Navigation guide for core files.
