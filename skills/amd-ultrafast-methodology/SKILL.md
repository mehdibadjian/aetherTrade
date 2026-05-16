---
name: amd-ultrafast-methodology
description: "Use when you need to reference the AMD UltraFast Design Methodology Guide for FPGAs and SoCs (UG949). This skill provides structured access to the guide with embedded images."
category: reference
risk: low
source: workspace
date_added: "2026-05-16"
---

# AMD UltraFast Design Methodology Guide (UG949)

This skill provides a structured, machine-readable version of the UltraFast Design Methodology Guide. It is designed to be easily referenced during design tasks, including RTL coding, timing closure, and power optimization.

## When to Use
- **Design Planning**: During initial architecture and device selection.
- **RTL Design**: When following best practices for synchronous design and control sets.
- **Timing Closure**: When analyzing and resolving timing violations using Vivado.
- **Power Optimization**: When estimating and reducing power consumption.
- **Vivado Flow**: For guidance on synthesis, placement, and routing strategies.

## How to Reference
The guide is stored in `resources/guide.json` as a structured list of sections, including:
- **Headings**: Document structure and topics.
- **Paragraphs/Text**: Detailed methodology guidance.
- **Images**: Base64 encoded diagrams and flowcharts for visual reference.

## Content Overview
1. **Introduction**: About the methodology and resources.
2. **Understanding Concepts**: RTL, clock, pin, and PCB planning.
3. **Design Creation**: RTL coding styles, constraints, and IP integration.
4. **Implementation**: Synthesis, placement, and routing techniques.
5. **Design Closure**: Timing, power, and DRC closure.
6. **Configuration and Debug**: ILA/VIO usage and hardware debugging.

## Key Triggers
- "How do I close timing on a Xilinx FPGA?"
- "What are the best practices for clock domain crossing in Vivado?"
- "UltraFast Design Methodology recommendations for RTL."
- "UG949 timing closure checklist."
