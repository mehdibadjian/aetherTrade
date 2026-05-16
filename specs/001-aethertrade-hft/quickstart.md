# Quickstart: AetherTrade HFT

## Prerequisites
- Vivado/Vitis 2023.2+
- Linux Host with PCIe Gen3 x8+ slot
- `uv` and `python3` for verification scripts

## Build Instructions
1. `make hardware` - Synthesize RTL and export XSA.
2. `make software` - Compile host strategy engine.

## Testing
1. Run `python3 scripts/verify_pcap.py` to simulate market data.
2. Open `ui/index.html` to monitor output.
