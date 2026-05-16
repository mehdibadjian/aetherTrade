`timescale 1ns / 1ps

/**
 * @module itch_header_parser
 * @brief Parses the length and type from a NASDAQ ITCH 5.0 message stream.
 */
module itch_header_parser (
    input  wire         clk,
    input  wire         rst_n,
    
    // AXI-Stream Input (Market Data)
    input  wire [511:0] s_axis_tdata,
    input  wire         s_axis_tvalid,
    
    // Parsed Header
    output reg          m_axis_header_valid,
    output reg  [15:0]  message_length,
    output reg  [7:0]   message_type
);

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            m_axis_header_valid <= 1'b0;
            message_length <= 16'h0;
            message_type <= 8'h0;
        end else begin
            if (s_axis_tvalid) begin
                // ITCH 5.0: Byte 0-1 (Length), Byte 2 (Type)
                // Assuming AXI-Stream mapping Byte 0 to bits [7:0]
                message_length <= s_axis_tdata[15:0];
                message_type   <= s_axis_tdata[23:16];
                m_axis_header_valid <= 1'b1;
            end else begin
                m_axis_header_valid <= 1'b0;
            end
        end
    end

endmodule
