`timescale 1ns / 1ps

/**
 * @module hft_top
 * @brief Top-level integration for the Hybrid HFT system.
 * 
 * Follows AMD UltraFast Methodology (UG949) guidelines:
 * - Registering data paths at logical boundaries.
 * - Clock domain crossing (CDC) safety.
 * - Pipelining for high-frequency operation (300MHz+).
 */
module hft_top (
    // Differential System Clock
    input  wire sys_clk_p,
    input  wire sys_clk_n,
    
    // 10GbE SFP+ Interface
    input  wire sfp_rx_p,
    input  wire sfp_rx_n,
    output wire sfp_tx_p,
    output wire sfp_tx_n,
    
    // PCIe Gen4 x16 Interface
    input  wire [15:0] pcie_rx_p,
    input  wire [15:0] pcie_rx_n,
    output wire [15:0] pcie_tx_p,
    output wire [15:0] pcie_tx_n
);

    // --- Internal Clocking ---
    wire user_clk; // 322.265 MHz for 10GbE or 250MHz for PCIe
    wire reset_n;

    // --- Market Data Feed Handler (Simplified) ---
    // Decodes ITCH/SBE directly from MAC
    wire [511:0] axis_mac_tdata;
    wire         axis_mac_tvalid;
    
    // --- Risk Engine Streams ---
    wire [63:0]  order_stream_tdata;
    wire         order_stream_tvalid;
    wire         order_stream_tready;
    
    wire [7:0]   risk_result_tdata;
    wire         risk_result_tvalid;

    /**
     * FPGA Risk Engine Instance (HLS Exported)
     * latency: 1-2 cycles
     */
    risk_check_core_0 i_risk_engine (
        .ap_clk(user_clk),
        .ap_rst_n(reset_n),
        .in_order_TDATA(order_stream_tdata),
        .in_order_TVALID(order_stream_tvalid),
        .in_order_TREADY(order_stream_tready),
        .out_result_TDATA(risk_result_tdata),
        .out_result_TVALID(risk_result_tvalid),
        .out_result_TREADY(1'b1) // Always ready for results
    );

    // --- UltraFast Methodology: Pipelining ---
    // Insert pipeline registers between major logic blocks to improve WNS (Worst Negative Slack)
    reg [7:0] risk_result_reg;
    always @(posedge user_clk) begin
        if (risk_result_tvalid)
            risk_result_reg <= risk_result_tdata;
    end

    // --- Order Generator ---
    // If approved, send to wire immediately
    assign sfp_tx_p = (risk_result_reg[0]) ? 1'b1 : 1'b0; // Dummy logic

endmodule
