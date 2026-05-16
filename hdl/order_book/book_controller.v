`timescale 1ns / 1ps

/**
 * @module uram_order_book
 * @brief Manages top-of-book levels in UltraRAM for ultra-low latency access.
 */
module uram_order_book (
    input  wire         clk,
    input  wire         rst_n,
    
    // Updates from Parser
    input  wire [127:0] s_axis_update_tdata,
    input  wire         s_axis_update_tvalid,
    
    // Book Snapshot/Signal for Strategy
    output reg  [255:0] m_axis_book_tdata,
    output reg          m_axis_book_tvalid
);

    // UltraRAM instantiation would go here using XPM_MEMORY or direct primitives
    // For now, implementing a simplified behavioral model
    reg [63:0] book_mem [0:4095]; // 4K levels

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            m_axis_book_tdata <= 256'h0;
            m_axis_book_tvalid <= 1'b0;
        end else begin
            if (s_axis_update_tvalid) begin
                // Simple hash based on price for example
                book_mem[s_axis_update_tdata[11:0]] <= s_axis_update_tdata[63:0];
                m_axis_book_tdata[63:0] <= s_axis_update_tdata[63:0];
                m_axis_book_tvalid <= 1'b1;
            end else begin
                m_axis_book_tvalid <= 1'b0;
            end
        end
    end

endmodule
