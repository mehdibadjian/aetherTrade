`timescale 1ns / 1ps

module itch_header_parser_tb;

    reg clk;
    reg rst_n;
    reg [511:0] s_axis_tdata;
    reg         s_axis_tvalid;
    wire        m_axis_header_valid;
    wire [15:0] message_length;
    wire [7:0]  message_type;

    // Instantiate Unit Under Test (UUT)
    itch_header_parser uut (
        .clk(clk),
        .rst_n(rst_n),
        .s_axis_tdata(s_axis_tdata),
        .s_axis_tvalid(s_axis_tvalid),
        .m_axis_header_valid(m_axis_header_valid),
        .message_length(message_length),
        .message_type(message_type)
    );

    initial begin
        clk = 0;
        forever #1.5 clk = ~clk; // ~333MHz
    end

    initial begin
        rst_n = 0;
        s_axis_tvalid = 0;
        s_axis_tdata = 0;
        #10 rst_n = 1;

        // Test Scenario: NASDAQ ITCH 5.0 Header (Length: 2 bytes, Type: 1 byte)
        // Example: Add Order Message (Type 'A')
        // Data is usually big-endian on the wire, but let's assume AXI-Stream layout
        @(posedge clk);
        s_axis_tdata[15:0] = 16'h0024; // Length 36
        s_axis_tdata[23:16] = 8'h41;   // Type 'A' (Add Order)
        s_axis_tvalid = 1;
        
        @(posedge clk);
        s_axis_tvalid = 0;

        #20;
        if (m_axis_header_valid && message_type == 8'h41)
            $display("PASS: Header correctly identified");
        else
            $display("FAIL: Header not identified");

        $finish;
    end

endmodule
