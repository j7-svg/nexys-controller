// letters.v: turns a letter code into the 7 segments that draw it

module letters (                              // start the part
    input  wire [3:0] code,                   // letter number coming in, 4 bits = 0 to 15
    output reg  [6:0] seg                     // segments going out {g,f,e,d,c,b,a}, 0 = lit
);                                            // end of the list of ports

    always @(*) begin                         // plain logic: update whenever code changes
        case (code)                           // look at the letter number
            4'd1:    seg = 7'b1000111;        // 1 = L: lights d, e, f
            4'd2:    seg = 7'b1000000;        // 2 = O: lights a, b, c, d, e, f
            4'd3:    seg = 7'b0001000;        // 3 = A: lights a, b, c, e, f, g
            4'd4:    seg = 7'b0100001;        // 4 = d: lights b, c, d, e, g
            4'd5:    seg = 7'b0000110;        // 5 = E: lights a, d, e, f, g
            4'd6:    seg = 7'b1000010;        // 6 = G: lights a, c, d, e, f
            4'd7:    seg = 7'b0101111;        // 7 = r: lights e, g
            4'd8:    seg = 7'b0010001;        // 8 = Y: lights b, c, d, f, g
            default: seg = 7'b1111111;        // 0 or any other number = blank
        endcase                               // end of the choices
    end                                       // end of the logic

endmodule                                     // end of letters.v
