`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 24.12.2026 13:45:17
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


module top #(parameter HALF = 50_000_000) (   // ticks in half a blink
    input  wire CLK100MHZ,    // 100 x 10^6 = 100 million ticks a second
    output reg  [1:0] LED = 2'b00   // 2 LEDs, both start off
    //The LED must remember if it's on or off between ticks as we are using reg instead of wire. 
    );
    
    reg [25:0] count = 0;//this is the counter, starting at 0, the memory that holds the current count. 

    always @(posedge CLK100MHZ) begin
        if (count == HALF - 1) begin
            count  <= 0;                  // start counting again
            LED[0] <= ~LED[0];            // toggle the LED
        end else begin
            count  <= count + 1;          // one more tick
        end
    end

endmodule 
