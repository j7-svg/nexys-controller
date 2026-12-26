//`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 24.12.2026 19:12:09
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


module letters(
    input  wire [2:0] code,     // which letter?
    output reg  [6:0] seg       // {g,f,e,d,c,b,a}, 0 = lit
);
    always @(*) begin
        case (code)
            3'd1:    seg = 7'b1000111;   // L
            3'd2:    seg = 7'b1000000;   // O
            3'd3:    seg = 7'b0001000;   // A
            3'd4:    seg = 7'b0100001;   // d
            default: seg = 7'b1111111;   // blank: every segment off      
        endcase
    end

endmodule