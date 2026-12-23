`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 23.12.2026 19:21:24
// Design Name: 
// Module Name: top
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


module top(
    input wire [15:0] SW, //enable all switches 16 bus wires & its an input type 
    output wire [15:0] LED //enable all leds 16  bus wires & its an output type.
    );
    
    assign LED = SW; //make the action of the switch equal to the LED
    
endmodule
