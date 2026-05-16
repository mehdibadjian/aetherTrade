`timescale 1ns / 1ps

module itch_field_extractor_tb;

    reg clk;
    reg rst_n;
    reg [511:0] s_axis_tdata;
    reg         s_axis_tvalid;
    reg [7:0]   message_type;
    
    wire [63:0] stock_symbol;
    wire [31:0] order_price;
    wire [31:0] order_shares;
    wire        fields_valid;

    // Instantiate UUT
    itch_field_extractor uut (
        .clk(clk),
        .rst_n(rst_n),
        .s_axis_tdata(s_axis_tdata),
        .s_axis_tvalid(s_axis_tvalid),
        .message_type(message_type),
        .stock_symbol(stock_symbol),
        .order_price(order_price),
        .order_shares(order_shares),
        .fields_valid(fields_valid)
    );

    initial begin
        clk = 0;
        forever #1.5 clk = ~clk;
    end

    initial begin
        rst_n = 0;
        s_axis_tvalid = 0;
        message_type = 0;
        s_axis_tdata = 0;
        #10 rst_n = 1;

        // Test Scenario: Add Order Message ('A')
        @(posedge clk);
        message_type = 8'h41; // 'A'
        // Assuming offsets for 'A' message:
        // Stock: Bytes 11-18 (bits 88-191) -> "AAPL    "
        // Shares: Bytes 19-22 (bits 152-183)
        // Price: Bytes 32-35 (bits 256-287)
        s_axis_tdata[191:88] = 64'h4141504c20202020; // AAPL
        s_axis_tdata[183:152] = 32'd100;             // 100 shares
        s_axis_tdata[287:256] = 32'd1500000;         // 150.0000
        s_axis_tvalid = 1;

        @(posedge clk);
        s_axis_tvalid = 0;

        #20;
        if (fields_valid && stock_symbol == 64'h4141504c20202020)
            $display("PASS: Fields correctly extracted");
        else
            $display("FAIL: Field extraction failed");

        $finish;
    end

endmodule
