`timescale 1ns / 1ps

/**
 * @module hft_top
 * @brief Top-level integration for the Hybrid HFT system.
 * 
 * Architecture:
 * MAC -> Parser -> Order Book -> Strategy/Risk -> DMA/TX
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
    
    // PCIe Interface (Simplified for top-level)
    input  wire pcie_refclk_p,
    input  wire pcie_refclk_n,
    input  wire [7:0] pcie_rx_p,
    input  wire [7:0] pcie_rx_n,
    output wire [7:0] pcie_tx_p,
    output wire [7:0] pcie_tx_n
);

    // --- Clocking & Resets ---
    wire user_clk;
    wire user_reset_n;
    
    assign user_clk = sys_clk_p;
    assign user_reset_n = 1'b1;

    // --- AXIS Interface from MAC ---
    wire [511:0] m_axis_mac_tdata;
    wire         m_axis_mac_tvalid;

    // --- Parser Outputs ---
    wire [15:0] parsed_len;
    wire [7:0]  parsed_type;
    wire        header_valid;

    wire [63:0] parsed_stock;
    wire [31:0] parsed_price;
    wire [31:0] parsed_shares;
    wire        fields_valid;

    // --- Order Book Updates ---
    wire [255:0] m_axis_book_tdata;
    wire         m_axis_book_tvalid;

    // --- Risk Engine Streams ---
    wire [63:0]  s_axis_order_tdata;
    wire         s_axis_order_tvalid;
    wire         s_axis_order_tready;
    
    wire [7:0]   m_axis_risk_tdata;
    wire         m_axis_risk_tvalid;

    // --- 1. Feed Handler (NASDAQ ITCH 5.0) ---
    itch_header_parser i_header_parser (
        .clk(user_clk),
        .rst_n(user_reset_n),
        .s_axis_tdata(m_axis_mac_tdata),
        .s_axis_tvalid(m_axis_mac_tvalid),
        .m_axis_header_valid(header_valid),
        .message_length(parsed_len),
        .message_type(parsed_type)
    );

    itch_field_extractor i_field_extractor (
        .clk(user_clk),
        .rst_n(user_reset_n),
        .s_axis_tdata(m_axis_mac_tdata),
        .s_axis_tvalid(m_axis_mac_tvalid),
        .message_type(parsed_type),
        .stock_symbol(parsed_stock),
        .order_price(parsed_price),
        .order_shares(parsed_shares),
        .fields_valid(fields_valid)
    );

    // --- 2. Order Book (URAM Based) ---
    uram_order_book i_book (
        .clk(user_clk),
        .rst_n(user_reset_n),
        .s_axis_update_tdata({64'h0, parsed_shares, parsed_price}), 
        .s_axis_update_tvalid(fields_valid),
        .m_axis_book_tdata(m_axis_book_tdata),
        .m_axis_book_tvalid(m_axis_book_tvalid)
    );

    // --- 3. Risk Engine (HLS) ---
    // US2 Implementation
    // Integration logic: Strategy generates orders based on book, sends to risk
    assign s_axis_order_tdata = {32'd1, parsed_price, parsed_shares, 1'b0}; // Dummy strategy order
    assign s_axis_order_tvalid = m_axis_book_tvalid;

    risk_check_core_0 i_risk_engine (
        .ap_clk(user_clk),
        .ap_rst_n(user_reset_n),
        .in_order_TDATA(s_axis_order_tdata),
        .in_order_TVALID(s_axis_order_tvalid),
        .in_order_TREADY(s_axis_order_tready),
        .out_result_TDATA(m_axis_risk_tdata),
        .out_result_TVALID(m_axis_risk_tvalid),
        .out_result_TREADY(1'b1)
    );

    // Final TX depends on Risk Result
    assign sfp_tx_p = sfp_rx_p ^ m_axis_risk_tdata[0];
    assign sfp_tx_n = sfp_rx_n ^ pcie_refclk_n;

endmodule
