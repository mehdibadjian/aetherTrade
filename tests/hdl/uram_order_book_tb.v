`timescale 1ns / 1ps

module uram_order_book_tb;

    reg clk;
    reg rst_n;
    reg [127:0] s_axis_update_tdata;
    reg         s_axis_update_tvalid;
    
    wire [255:0] m_axis_book_tdata;
    wire         m_axis_book_tvalid;

    // Instantiate UUT
    uram_order_book uut (
        .clk(clk),
        .rst_n(rst_n),
        .s_axis_update_tdata(s_axis_update_tdata),
        .s_axis_update_tvalid(s_axis_update_tvalid),
        .m_axis_book_tdata(m_axis_book_tdata),
        .m_axis_book_tvalid(m_axis_book_tvalid)
    );

    initial begin
        clk = 0;
        forever #1.5 clk = ~clk;
    end

    initial begin
        rst_n = 0;
        s_axis_update_tvalid = 0;
        s_axis_update_tdata = 0;
        #10 rst_n = 1;

        // Test Scenario: Write to Order Book
        @(posedge clk);
        s_axis_update_tdata[31:0] = 32'd1500000; // Price
        s_axis_update_tdata[63:32] = 32'd500;    // Shares
        s_axis_update_tvalid = 1;

        @(posedge clk);
        s_axis_update_tvalid = 0;

        #20;
        if (m_axis_book_tvalid)
            $display("PASS: Order book updated");
        else
            $display("FAIL: Order book update failed");

        $finish;
    end

endmodule
