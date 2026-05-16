`timescale 1ns / 1ps

/**
 * @module itch_field_extractor
 * @brief Extracts specific fields from NASDAQ ITCH 5.0 Add Order messages.
 */
module itch_field_extractor (
    input  wire         clk,
    input  wire         rst_n,
    
    input  wire [511:0] s_axis_tdata,
    input  wire         s_axis_tvalid,
    input  wire [7:0]   message_type,
    
    output reg  [63:0]  stock_symbol,
    output reg  [31:0]  order_price,
    output reg  [31:0]  order_shares,
    output reg          fields_valid
);

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            stock_symbol <= 64'h0;
            order_price  <= 32'h0;
            order_shares <= 32'h0;
            fields_valid <= 1'b0;
        end else begin
            if (s_axis_tvalid && message_type == 8'h41) begin
                // ITCH 5.0 'A' Message Offsets (simplified for example)
                stock_symbol <= s_axis_tdata[191:128];
                order_shares <= s_axis_tdata[183:152];
                order_price  <= s_axis_tdata[287:256];
                fields_valid <= 1'b1;
            end else begin
                fields_valid <= 1'b0;
            end
        end
    end

endmodule
