// button.v: turns one real, bouncy button press into one clean pulse

module button #(parameter DELAY = 650_000) (  // start the part; DELAY = ticks in 6.5 ms
    input  wire clk,                          // the 100 MHz clock coming in
    input  wire btn,                          // the raw button coming in, it bounces
    output wire press                         // the answer going out: 1 for one tick per press
);                                            // end of the list of ports

    // Part A: bring the button into step with the clock
    reg s1 = 0, s2 = 0;                       // two 1-bit memories, both start at 0
    always @(posedge clk) begin               // do this at every rising clock edge
        s1 <= btn;                            // first copy of the button
        s2 <= s1;                             // second copy, one tick later, safe to use
    end                                       // end of Part A

    // Part B: debounce, wait until the button is steady
    reg [19:0] count = 0;                     // 20-bit counter: how long has it been different?
    reg        clean = 0;                     // the last button value we trusted
    always @(posedge clk) begin               // do this at every rising clock edge
        if (s2 == clean) begin                // is the button the same as before?
            count <= 0;                       // yes: nothing new, so restart the timing
        end else if (count == DELAY - 1) begin // no: has it been different for 6.5 ms?
            clean <= s2;                      // yes: it is real, so accept the new value
            count <= 0;                       // get the counter ready for next time
        end else begin                        // different, but not for long enough yet
            count <= count + 1;               // keep timing
        end                                   // end of the if
    end                                       // end of Part B

    // Part C: edge detector, one press gives one pulse
    reg old = 0;                              // remembers what clean was one tick ago
    always @(posedge clk) old <= clean;       // save clean at every tick
    assign press = clean & ~old;              // 1 only if pressed now AND not pressed before

endmodule                                     // end of button.v
