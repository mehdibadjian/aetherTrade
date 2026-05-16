# Key File Reference

This reference provides a quick guide to the most important files in the AetherTrade repository and their functions.

## Hardware (HDL/HLS)
| File | Role | Key Location |
| :--- | :--- | :--- |
| `hdl/hft_top.v` | FPGA Top-Level | Clock/Reset, MAC integration |
| `hls/risk_check_core.cpp` | Risk Engine | Compliance logic, AXI-S ports |

## Software (C++)
| File | Role | Key Location |
| :--- | :--- | :--- |
| `src/strategy_engine.cpp` | Alpha Engine | CPU pinning, Polling loop |
| `docs/wiki_plan.json` | Doc Structure | Hierarchical documentation map |

## User Interface (UI)
| File | Role | Key Location |
| :--- | :--- | :--- |
| `ui/index.html` | Dashboard | PnL display, Heatmaps, CSS variables |

## Documentation
| File | Role | Key Location |
| :--- | :--- | :--- |
| `docs/README.md` | Wiki Home | Main navigation and TOC |
| `docs/onboarding/principal_guide.md` | Architecture | Principal-level design insights |

---

## Navigation Tip
To quickly find where the risk engine is integrated into the top level, search for `risk_check_core_0` in `hdl/hft_top.v`.
To find the CPU pinning logic, search for `pthread_setaffinity_np` in `src/strategy_engine.cpp`.
