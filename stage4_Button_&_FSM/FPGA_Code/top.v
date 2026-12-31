// top.v: the main design. It connects the parts and holds the state machine

// Part A: ports, button and words
module top #(parameter TICKS = 100_000,       // start the design; ticks per digit = 1 ms
             DELAY = 650_000,                 // debounce time = 6.5 ms
             WAIT_TICKS = 100_000_000) (      // the wait after a press = 1 second
    input  wire       CLK100MHZ,              // 100 MHz clock, pin E3
    input  wire       BTNC,                   // centre button, pin N17
    input  wire [3:0] SW,                     // switches 3 to 0, they pick the word
    output wire       CA, CB, CC, CD, CE, CF, CG, DP, // the 7 segments and the dot
    output wire [7:0] AN                      // which digit is on, 0 = on
);                                            // end of the list of ports

    wire press;                               // carries the clean pulse from button.v
    button #(.DELAY(DELAY)) u_button (.clk(CLK100MHZ), .btn(BTNC), .press(press)); // place button.v and connect it

    // the words: one hex digit per letter
    // 1=L 2=O 3=A 4=d 5=E 6=G 7=r 8=Y 0=blank
    localparam BLANK  = 32'h0000_0000;        // all 8 digits dark
    localparam LOAD   = 32'h0000_1234;        // L O A d
    localparam GREY   = 32'h0000_6758;        // G r E Y
    localparam LOADED = 32'h0012_3454;        // L O A d E d

    // Part B: the state machine
    localparam IDLE = 2'd0, SEND = 2'd1, WAIT = 2'd2, SHOW = 2'd3; // names for the 4 steps
    reg [1:0]  state = IDLE;                  // remembers which step we are on
    reg [3:0]  cmd   = 0;                     // remembers the switches when you pressed
    reg [26:0] timer = 0;                     // 27-bit counter for the 1 second wait
    reg [31:0] text;                          // the word to show (plain logic, not memory)

    always @(posedge CLK100MHZ) begin         // do this at every rising clock edge
        case (state)                          // which step are we on?
            IDLE: if (press && text != BLANK) begin // pressed, and a real word is picked?
                      cmd   <= SW;            // save the switches
                      state <= SEND;          // go to SEND
                  end                         // end of IDLE
            SEND: begin                       // lasts one tick (Stage 5 sends SPI here)
                      timer <= 0;             // clear the timer
                      state <= WAIT;          // go to WAIT
                  end                         // end of SEND
            WAIT: if (timer == WAIT_TICKS - 1) state <= SHOW; // 1 second finished: go to SHOW
                  else timer <= timer + 1;    // not finished: one more tick
            SHOW: if (press) state <= IDLE;   // pressed again: go back to the start
        endcase                               // end of the steps
    end                                       // end of the state machine

    // Part C: pick the word and show it
    wire [3:0] shown = (state == IDLE) ? SW : cmd; // IDLE: live switches. After a press: saved ones
    always @(*) begin                         // plain logic: update whenever an input changes
        case (shown)                          // which switch is up?
            4'b0001: text = (state == SHOW) ? LOADED : LOAD; // SW0: LOAdEd in SHOW, otherwise LOAd
            4'b0010: text = GREY;             // SW1: GrEY
            default: text = BLANK;            // no switch, or more than one: blank
        endcase                               // end of the choices
    end                                       // end of the word picker

    wire [6:0] seg;                           // carries the segments back from display.v
    display #(.TICKS(TICKS)) u_display (.clk(CLK100MHZ), .text(text), .seg(seg), .an(AN)); // place display.v and connect it
    assign {CG, CF, CE, CD, CC, CB, CA} = seg; // join the 7 segments to the real pins
    assign DP = 1'b1;                         // dot off, 1 = off

endmodule                                     // end of top.v
