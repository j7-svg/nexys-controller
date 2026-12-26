`timescale 1ns / 1ps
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

//Part A: ports, counter and digit number
module top #(parameter TICKS = 100_000) (      // ticks in 1 ms
    input  wire       CLK100MHZ,
    output wire       CA, CB, CC, CD, CE, CF, CG, DP,
    output wire [7:0] AN
);
    reg [16:0] count = 0;
    reg [2:0]  digit = 0;                       // 0 = right-hand digit

    always @(posedge CLK100MHZ) begin
        if (count == TICKS-1) begin
            count <= 0;                      // start again
            digit <= digit + 1;              // move to the next digit
        end else begin
            count <= count + 1;              // one more tick
        end
    end

//Part B: which letter goes on this digit?    
reg [2:0] code;
    always @(*) begin
        case (digit)
            3'd3:    code = 3'd1;   // L
            3'd2:    code = 3'd2;   // O
            3'd1:    code = 3'd3;   // A
            3'd0:    code = 3'd4;   // d
            default: code = 3'd0;    // blank
        endcase
    end
    
//Part C: connect to the display    
    wire [6:0] seg;
    letters u_letters (.code(code), .seg(seg));

    assign {CG, CF, CE, CD, CC, CB, CA} = seg;
    assign DP = 1'b1;                          // decimal point off
    assign AN = ~(8'b0000_0001 << digit);       // one 0 picks one digit
    
endmodule
