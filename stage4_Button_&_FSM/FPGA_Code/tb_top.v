`timescale 1ns / 1ps                          // #1 means 1 ns, rounded to 1 ps
// tb_top.v: simulation only. It pretends to be the board and your finger

module tb_top;                                // no ports: nothing is outside the testbench
    reg        clk = 0;                       // pretend clock, starts at 0
    reg        btn = 0;                       // pretend button, starts not pressed
    reg  [3:0] sw  = 4'b0001;                 // pretend switches: SW0 up, so LOAd
    wire [7:0] an;                            // watch which digit is on

    always #5 clk = ~clk;                     // flip every 5 ns = a 10 ns clock = 100 MHz

    top #(.TICKS(4), .DELAY(5), .WAIT_TICKS(20)) uut ( // place the design with tiny times
        .CLK100MHZ(clk), .BTNC(btn), .SW(sw), .AN(an)  // connect our pretend signals to it
    );                                        // end of the connections

    wire        press = uut.press;            // look inside: the clean pulse
    wire [1:0]  state = uut.state;            // look inside: the current step
    wire [31:0] text  = uut.text;             // look inside: the word being shown

    initial begin                             // the test script, runs once from top to bottom
        #100 btn = 1;                         // at 100 ns: the button touches
        #20  btn = 0;                         // 20 ns later: it bounces off
        #20  btn = 1;                         // 20 ns later: now a real press
        #200 btn = 0;                         // hold for 200 ns, then let go
        #300 btn = 1;                         // 300 ns later: second press
        #200 btn = 0;                         // hold for 200 ns, then let go
        #100 sw = 4'b0010;                    // move the switches: SW1 up, so GrEY
        #100 $finish;                         // wait 100 ns, then stop the simulation
    end                                       // end of the script
endmodule                                     // end of tb_top.v
