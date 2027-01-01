# Stage 4: Button and state machine

The switches pick a word. One press of the centre button (BTNC) changes **LOAd** to **LOAdEd** after 1 second. Another press goes back.

This is the brain of the controller. In Stage 5, the same button press will send a real command over SPI.

- **Board:** Nexys A7-100T (`xc7a100tcsg324-1`)
- **Tool:** Vivado 2026.1
- **Language:** Verilog

## Contents

1. [What it does](#what-it-does)
2. [How to use it](#how-to-use-it)
3. [How it works](#how-it-works)
4. [The files](#the-files)
5. [The maths](#the-maths)
6. [The button code](#the-button-code)
7. [The circuit](#the-circuit)
8. [The simulation](#the-simulation)
9. [Errors and what I learned](#errors-and-what-i-learned)
10. [Inside the FPGA](#inside-the-fpga)
11. [Result on the board](#result-on-the-board)
12. [Design notes](#design-notes)
13. [How to build this yourself](#how-to-build-this-yourself)
14. [What I changed from the book](#what-i-changed-from-the-book)
15. [Next step](#next-step)
16. [Reference and help](#reference-and-help)

## What it does

| Action | Display |
| --- | --- |
| All switches down | Blank |
| SW0 up | LOAd |
| Press BTNC | LOAd for 1 second, then LOAdEd |
| Press BTNC again | Back to LOAd |
| SW0 down, SW1 up | GrEY |

## How to use it

There are three steps: build the design on the PC, load it onto the board, then use it.

![Three steps: build top.bit, load it until DONE lights, then use the board](images/build-load-use.png)

### Step 1: Build the bitstream (on the PC)

The bitstream is the file that turns the FPGA into this circuit.

1. Open the project in Vivado. First time only: follow [How to build this yourself](#how-to-build-this-yourself).
2. Click **Run Synthesis**, then **OK**, and wait for it to finish.
3. Click **Generate Bitstream**, then **Yes**, then **OK**. Wait a few minutes.
4. When it finishes, choose **Open Hardware Manager** and click **OK**.

Run synthesis again after every change to the code. If you do not, the board can keep showing the old design (see Error 7).

Vivado saves the file as `top.bit`, inside the project folder: `stage4_button_fsm.runs\impl_1\top.bit`.

### Step 2: Load it onto the board (over USB)

First set up the board like this:

![Nexys A7 setup: JP1 on JTAG, USB in PROG UART, JP3 on USB, power on, JP2 left alone](images/board-setup.jpg)

Then, in Vivado's Hardware Manager:

1. Click **Open Target**, then **Auto Connect**. The chip `xc7a100t_0` appears.
2. Click **Program Device**. Check that the file is `top.bit`.
3. Click **Program**.
4. The green **DONE** light comes on. The design is now running on the board.

The board forgets the design when the power goes off. To use it again, repeat Step 2. You do not need to build it again.

### Step 3: Demo it (on the board)

Follow the numbers 1 to 5.

![Board demo: 1 power light, 2 DONE light, 3 SW0 up, 4 LOAd on the display, 5 press BTNC](images/board-demo.jpg)

*This photo is from Stage 3, so SW0 is still down in it. In Stage 4, LOAd only appears when SW0 is up.*

| No. | Do this | You should see | If not |
| --- | --- | --- | --- |
| 1 | Look at the power light | Red | Check the USB cable, JP3 on USB, and the power switch |
| 2 | Look at DONE | Green | The design is not loaded. Repeat Step 2 |
| 3 | Put all switches down, then only **SW0** up (towards the display) | The display is blank until SW0 is up | Check that no other switch is up |
| 4 | Look at the right-hand four digits | **LOAd** | Check that `top.bit` came from this project, then load it again |
| 5 | Press **BTNC** once and wait 1 second | **LOAdEd** | Check that it is the middle button of the five |

Then finish the demo:

1. Press **BTNC** again. The display goes back to **LOAd**.
2. Put **SW0** down and **SW1** up. The display shows **GrEY**.

**If DONE is green, SW0 is up and the display is still dark:** load the Stage 3 `top.bit`. It shows LOAd with no switches. If Stage 3 works, the fault is in the Stage 4 build. If it is dark too, check the board and its setup.

### Good to know

| If you do this | This happens | Why |
| --- | --- | --- |
| Put SW0 and SW1 up together | Blank | Only one switch at a time is a command |
| Press BTNC with no word showing | Nothing | There is no command to send |
| Move a switch after pressing | The word does not change | The command was saved at the press. Press BTNC to go back, then choose again |
| Press BTNC during the 1 second wait | Nothing | The WAIT step ignores the button |
| Hold BTNC down | It moves only once | One press gives one pulse |

SW2 and SW3 are connected but have no word yet, so they show blank.

## How it works

A state machine is a list of steps. It is always in exactly one step, and it moves on when something happens.

![State diagram: IDLE, SEND, WAIT, SHOW](images/state-diagram.png)

| State | What it does | Moves on when |
| --- | --- | --- |
| IDLE | Shows the word picked by the switches | BTNC is pressed |
| SEND | Clears the timer. Stage 5 will send the SPI byte here | The next clock tick |
| WAIT | Counts 1 second | The timer is finished |
| SHOW | Shows LOAdEd | BTNC is pressed again |

The button cannot go straight into the state machine. It has to be cleaned first:

| Step | Signal | Why it is needed |
| --- | --- | --- |
| 1 | `btn` | The raw button. Its metal contacts bounce, so one press looks like many |
| 2 | `s1`, `s2` | Two flip-flops that bring the button into step with the clock |
| 3 | `clean` | Changes only after the button has been steady for 6.5 ms |
| 4 | `press` | 1 for a single clock tick, so one press moves one step |

## The files

The code and the pin file are in the `FPGA_Code` folder.

| File | Job |
| --- | --- |
| `top.v` | Main design: the state machine, and which word to show |
| `button.v` | Cleans the button and gives one pulse per press |
| `display.v` | Shows any 8-letter word (from Stage 3) |
| `letters.v` | Turns a letter code into 7 segments |
| `tb_top.v` | Testbench with a bouncy button |
| `Nexys-A7-100T-Master.xdc` | Pin file: clock, SW0 to SW3, display and BTNC |
| `stage4-button-fsm.gif` and `.mp4` | Animation of the design inside the FPGA |

```text
top
 |- u_button   (button.v)
 |- u_display  (display.v)
      |- u_letters  (letters.v)
```

## The maths

One clock tick at 100 MHz is 10 ns.

| Time | Ticks | Bits needed |
| --- | --- | --- |
| Debounce, 6.5 ms | 650,000 | 20, because 2^20 = 1,048,576 |
| Wait, 1 s | 100,000,000 | 27, because 2^27 = 134,217,728 |
| One digit, 1 ms | 100,000 | 17, because 2^17 = 131,072 |

## The button code

This is `button.v` after the fixes.

```verilog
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
```

## The circuit

This is the Vivado schematic of `top.v`. Each coloured box is one job. The signal travels from left to right: button, state machine, word, display.

![Schematic of top.v with nine numbered sections](images/schematic-overview.png)

### Left half: the button and the state machine

![Close-up of sections 1 to 5](images/schematic-part1.png)

| No. | Section | Blocks in Vivado | What it does | Code that made it |
| --- | --- | --- | --- | --- |
| 1 | Inputs | BTNC, CLK100MHZ, SW[3:0] | Signals coming from the board | `input wire ...` |
| 2 | `button.v` | `u_button` | Turns a bouncy press into one clean pulse, `press` | `button #(...) u_button (...)` |
| 3 | 1 second timer | `timer_reg`, `timer0_i` (+), `timer_i` | Goes to 0 in SEND, then adds 1 every tick in WAIT | `timer <= 0;` and `timer <= timer + 1;` |
| 4 | Can we move on? | `state_i__0`, `cmd1_i` (!=), `cmd0_i` (AND) | Top: has the timer finished? Bottom: is it pressed, and is the word not blank? | `timer == WAIT_TICKS - 1` and `press && text != BLANK` |
| 5 | State memory | `state_reg`, `state_i`, `state_i__1` | Remembers the step, and picks the next one | `case (state)` and `state <= ...` |

### Right half: the word and the display

![Close-up of sections 6 to 9](images/schematic-part2.png)

| No. | Section | Blocks in Vivado | What it does | Code that made it |
| --- | --- | --- | --- | --- |
| 6 | Saved switches | `cmd_reg`, `cmd_i` | Keeps the switches from the moment of the press | `cmd <= SW;` |
| 7 | Word picker | `shown_i`, `text0_i`, `text_i` | Uses the live or saved switches to choose the word | `wire [3:0] shown = ...` and `case (shown)` |
| 8 | `display.v` | `u_display` | Lights one digit at a time. `letters.v` is inside it | `display #(...) u_display (...)` |
| 9 | Display pins | CA to CG, DP, AN[7:0] | Go to the real display | `assign {CG, ... CA} = seg;` |

### How to read the blocks

| Block name | What it is |
| --- | --- |
| RTL_REG | Memory (flip-flops). It has a clock input, C |
| RTL_MUX | A chooser. The S input decides which input goes through |
| RTL_ADD | An adder, from `+ 1` |
| RTL_NEQ | "Not equal", from `!=` |
| RTL_AND | Both must be true, from `&&` |
| RTL_ROM | Here, Vivado's way of drawing "is it this exact number?", from `==` |

### Three things to notice

1. **My words are in the schematic.** Section 7 shows `001234` (LOAd), `123454` (LOAdEd) and `006758` (GrEY).
2. **There are three memories in this view:** `timer_reg` (27 bits), `state_reg` (2 bits) and `cmd_reg` (4 bits), so 33 flip-flops. The rest are inside `u_button` and `u_display`.
3. **DP is tied to 1**, so the dot is always off.

## The simulation

The testbench uses tiny numbers, so the whole test takes about 1000 ns: 4 ticks per digit, 5 ticks for debounce and 20 ticks for the wait.

| Time | What should happen | `state` |
| --- | --- | --- |
| 100 ns | `btn` bounces for 20 ns. This is ignored | 0 |
| 205 ns | One `press` pulse | 0 |
| 215 ns | SEND, for one tick | 1 |
| 225 ns | WAIT, for 20 ticks | 2 |
| 425 ns | SHOW: LOAdEd | 3 |
| 705 ns | Second `press` pulse | 3 |
| 715 ns | Back to IDLE | 0 |
| 940 ns | The switch changes, so GrEY shows | 0 |

This is the working result, after all the fixes below. It matches the table.

![Working waveform with labels](images/waveform-after-fix.png)

## Errors and what I learned

| No. | What I saw | Cause | Fix |
| --- | --- | --- | --- |
| 1 | `press` stayed at 0 and `state` never changed | `s2` copied `press` instead of `s1` | `s2 <= s1;` |
| 2 | Red underlines in Part B | Nothing was written after `==` | `count == DELAY - 1` |
| 3 | `button` and `display` were not under `top` | `top.v` did not use them yet | Added the `u_button` and `u_display` lines |
| 4 | `press` turned red (X) in simulation | A blank was left in the button line, so it was not connected | `.btn(BTNC)` |
| 5 | The code for GrEY spelled EGrY | The letter codes were in the wrong order | `32'h0000_6758` |
| 6 | GrEY showed as GrE, with no Y | `code` in `letters.v` had only 3 bits | `[3:0] code` |
| 7 | I fixed the code, but the board still showed GrE | Synthesis had not run again, so the new `top.bit` held the old design | Ran synthesis, implementation and bitstream again |

Errors 1 and 2 were in the same file:

![button.v with both mistakes marked](images/button-code-errors.png)

### Error 1: the button did nothing

**What I saw.** The simulation ran with no error message, but `press` was flat at 0 and `state` never left 0.

![Waveform before the fix](images/error1-waveform-before-fix.png)

*Some rows of the waveform are hidden to keep the picture small.*

**How I found it.**

1. The clock and `an` were moving, so the simulation itself was fine.
2. `btn` was going up and down, so the test was fine.
3. `state` only moves when `press` is 1, and `press` was always 0. So the fault was before the state machine.
4. `press` is made in `button.v`, so I followed the signal through that file, one line at a time.

**The cause.** I had written the wrong name on one line.

![Signal path before and after the fix](images/error1-signal-path.png)

`press` is the last signal in the chain and `s2` is near the start. Joining them made a loop that began at 0 and could never change. The real button stopped at `s1`.

**The fix.**

```verilog
s2 <= press;   // wrong
s2 <= s1;      // right
```

**What I learned.**

- No red underline only means the grammar is right. It does not mean the design is right.
- Simulate before building. This took minutes to find in simulation. On the board I would only have seen a button that did nothing.
- To find a fault, start at the signal that is wrong and work backwards to the last one that is right.

### Error 2: red underlines in the debounce code

**What I saw.** Vivado underlined two lines: `end else if (count == ) begin` and the `end else begin` below it.

**The cause.** I left a blank after `==`, so there was nothing to compare with. The second underline was caused by the first mistake.

**The fix.**

```verilog
end else if (count == ) begin            // wrong
end else if (count == DELAY - 1) begin   // right
```

It is `DELAY - 1` because counting starts at 0: from 0 to 649,999 is 650,000 ticks.

**What I learned.** Fix the first red underline first. The ones below it often disappear with it.

### Error 3: the files were not under top

**What I saw.** In the Sources panel, `button` and `display` were beside `top` instead of inside it.

![Sources panel before top.v was finished](images/error3-hierarchy.png)

**The cause.** Vivado builds this tree by reading the code. A file only moves under `top` when `top.v` has a line that uses it.

**The fix.** These two lines in `top.v` place the parts:

```verilog
button  #(.DELAY(DELAY)) u_button  (.clk(CLK100MHZ), .btn(BTNC), .press(press));
display #(.TICKS(TICKS)) u_display (.clk(CLK100MHZ), .text(text), .seg(seg), .an(AN));
```

**What I learned.** The Sources tree is a quick check. If a file is not where I expect it, the line that uses it is missing or has a mistake.

Errors 4 and 5 were both in `top.v`:

![top.v with both mistakes marked](images/top-code-errors.png)

### Error 4: press turned red

**What I saw.** After I fixed Error 1, `press` was no longer flat at 0. It turned red at 65 ns and stayed red.

![Waveform with press shown as X](images/error4-waveform-x.png)

**What red means.** X means unknown. The simulator cannot tell if the signal is 0 or 1. The usual cause is a wire that is not connected to anything.

**The cause.** I left a blank in the line that places the button, `.btn(____)`. Vivado gave no error, because `____` is a legal name in Verilog. It made a new wire with that name, and nothing was driving it.

**Why I did not see it sooner.** With Error 1, the button signal was never used, so nothing showed that it was missing. Fixing one mistake uncovered the next.

**The fix.**

```verilog
.btn(____)   // wrong: an empty wire
.btn(BTNC)   // right: the real button
```

The name after the dot belongs to `button.v`. The name in brackets belongs to `top.v`.

**What I learned.**

- Flat at 0 and X are different clues. 0 means the signal has a value, and the logic keeps it at 0. X means the value is unknown, so check the connections first.
- Search every file for `__` before running, to find blanks I forgot.

### Error 5: GrEY was spelled wrong

**What I saw.** With SW1 selected, `text` was `00005678`.

**The cause.** Each hex digit is one letter: 5 = E, 6 = G, 7 = r, 8 = Y. I typed the codes in number order, which spells E G r Y.

**The fix.**

```verilog
localparam GREY = 32'h0000_5678;   // wrong: E G r Y
localparam GREY = 32'h0000_6758;   // right: G r E Y
```

**What I learned.** The simulator cannot know what I meant to spell. It showed the wrong word with no error, so I have to compare the result with what I expect.

### Error 6: the Y was missing from GrEY

**What I saw.** On the board, SW1 showed **GrE** and then a blank digit. A second simulation, which read the segment pins, showed the same.

**The cause.** In `letters.v`, the input `code` was still 3 bits wide from Stage 3. Three bits can only hold 0 to 7, and Y is code 8. In binary, 8 is `1000`. Keeping only the last 3 bits gives `000`, which is blank.

**The fix.**

```verilog
input  wire [2:0] code,   // wrong: 0 to 7
input  wire [3:0] code,   // right: 0 to 15
```

**What I learned.**

- When I add more values, I must check that every signal carrying them is wide enough.
- My first simulation showed the right `text`, so it looked finished. The fault was after that, on the way to the segments. I should check the final output, not only the signals inside.

### Error 7: the fix did not reach the board

**What I saw.** I corrected `letters.v`, clicked Generate Bitstream and programmed the board. It still showed GrE.

**The cause.** Only the last step had run again. The file times showed it:

![Build steps before and after: at first only the bitstream was new, then every step was new](images/error7-old-build.png)

Vivado had also given two warnings when it first built the design:

```text
[Synth 8-151] case item 4'b1000 is unreachable
[Synth 8-689] width (4) of port connection 'code' does not match port width (3) of module 'letters'
```

`1000` is 8, the code for Y. The second warning names the exact signal that was too narrow.

**The fix.** I ran synthesis again, then implementation, then the bitstream. The two warnings were gone, and the board showed GrEY.

**What I learned.**

- Saving a file changes only the text. Synthesis is the step that turns the text into hardware, so it must run after every change to the code.
- If the board does not change after a fix, check when synthesis last ran.
- Read the warnings. Vivado had found Error 6 before I did.

## Inside the FPGA

One bouncy press becomes one clean pulse, and the state machine moves through its steps.

![Animation of a button press moving the state machine](stage4-button-fsm.gif)

[Watch the full-quality video](stage4-button-fsm.mp4)

## Result on the board

Everything works on the real board.

| Test | Expected | Result |
| --- | --- | --- |
| SW0 up | LOAd | Works |
| Press BTNC | LOAdEd after 1 second | Works |
| Press BTNC again | LOAd | Works |
| SW1 up only | GrEY | Works |
| Hold BTNC for 3 seconds | Moves only once | Works |

These numbers are from Vivado's reports, after the final build:

| Measure | Result | What it means |
| --- | --- | --- |
| LUTs | 44 of 63,400 | The logic uses less than 0.1% of the chip |
| Flip-flops | 77 of 126,800 | The same as I worked out by hand (below) |
| Timing (WNS) | 5.214 ns | Above 0, so the design is fast enough for the 100 MHz clock |

**Where the 77 flip-flops come from**

| Part | Flip-flops | Total |
| --- | --- | --- |
| `button.v` | `s1` 1, `s2` 1, `count` 20, `clean` 1, `old` 1 | 24 |
| `display.v` | `count` 17, `digit` 3 | 20 |
| `top.v` | `state` 2, `cmd` 4, `timer` 27 | 33 |

## Design notes

**Why the button needs an edge detector.** Code that uses `posedge` on a button can pass simulation but fail on the real board, because Vivado expects a `posedge` signal to be a clock [1]. So every `always @(posedge ...)` here uses the 100 MHz clock, and the button is only read as data.

**Only D flip-flops.** The only type of flip-flop in the Artix-7 is the D flip-flop [1]. The book says this about the Basys 3 chip (XC7A35T). The Nexys A7 uses the XC7A100T from the same family.

**Why the switches are saved.** `cmd` stores the switches at the moment of the press. If a switch moves during the 1 second wait, the command does not change.

## How to build this yourself

1. Finish Stage 3 first. This stage reuses its display code.
2. Create a new RTL project for `xc7a100tcsg324-1`.
3. Add `letters.v`, `display.v`, `button.v` and `top.v`. Check the Sources tree matches the one in "The files".
4. Add the pin file and switch on 23 lines: 2 clock, 4 switches, 16 display and 1 button.
5. Add `tb_top.v` as a simulation source and run it. Compare it with the table in "The simulation".
6. Run synthesis, implementation and the bitstream, then program the board. After any change to the code, start again from synthesis.

**If the button does nothing, check these in order:**

1. In simulation, does `btn` move?
2. Is anything red (X)? If so, look for a blank or a wrong name in the brackets of the line that places that part.
3. Does `s2` follow `btn` two clock ticks later?
4. Does `clean` go to 1 after the debounce time?
5. Does `press` pulse once?
6. If all of that works in simulation but not on the board, is the BTNC line switched on in the `.xdc`?

## What I changed from the book

- Listing 9.20 (debounce): I added two flip-flops before it, to bring the button into step with the clock.
- Listing 10.33 (edge detector): the book uses 5 bits. Mine uses one saved bit, because the signal is already clean.
- Listing 10.2 (states in Verilog): the same `case (state)` style, with my own states.

## Next step

Stage 5: send the command over SPI and read the reply.

## Reference and help

[1] C. Ünsalan and B. Tar, *Digital System Design with FPGA: Implementation Using Verilog and VHDL*. New York, NY, USA: McGraw-Hill Education, 2017.

I used Claude (AI) for guidance, to help write this page, to draw and label the pictures, and to make the animation.
