`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 24.12.2026 19:31:36
// Design Name: 
// Module Name: tp_top
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module tp_top;

    reg  clk = 0;
    wire [6:0] seg;
    wire       dp;
    wire [7:0] an;

    always #5 clk = ~clk;               // 10 ns period

    top #(.TICKS(4)) uut (              // use 4, a tiny number
        .CLK100MHZ(clk), .DP(dp), .AN(an),
        .CA(seg[0]), .CB(seg[1]), .CC(seg[2]), .CD(seg[3]),
        .CE(seg[4]), .CF(seg[5]), .CG(seg[6])
    );

    initial #700 $finish;                // about two full loops
endmodule
