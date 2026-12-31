// display.v: shows any word of up to 8 letters, one digit at a time

module display #(parameter TICKS = 100_000) ( // start the part; TICKS = ticks in 1 ms
    input  wire        clk,                   // the 100 MHz clock coming in
    input  wire [31:0] text,                  // the word: 8 letters x 4 bits each
    output wire [6:0]  seg,                   // the 7 segments, shared by all digits
    output wire [7:0]  an                     // which digit is on, 0 = on
);                                            // end of the list of ports

    reg [16:0] count = 0;                     // 17-bit counter for the 1 ms wait
    reg [2:0]  digit = 0;                     // which digit is on, 0 = right, 7 = left
    always @(posedge clk) begin               // do this at every rising clock edge
        if (count == TICKS - 1) begin         // is this digit's 1 ms finished?
            count <= 0;                       // yes: start timing again
            digit <= digit + 1;               // and move to the next digit (7 goes back to 0)
        end else begin                        // not finished yet
            count <= count + 1;               // one more tick
        end                                   // end of the if
    end                                       // end of the clocked part

    wire [3:0] code = text[digit*4 +: 4];     // take the 4 bits for this digit out of the word
    letters u_letters (.code(code), .seg(seg)); // letters.v turns that code into segments
    assign an = ~(8'b0000_0001 << digit);     // slide a 1 to this digit, then flip: one 0 left

endmodule                                     // end of display.v
