`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 24.12.2026 16:47:13
// Design Name: 
// Module Name: testBench_clk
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


module testBench_clk;
    reg clk = 0;
    wire [1:0] led;

    always #5 clk = ~clk;                 // half of a 10 ns period

    top #(.HALF(5)) uut (.CLK100MHZ(clk), .LED(led));   // tiny HALF for simulation

    initial #500 $finish;                 // stop after 500 ns
endmodule
