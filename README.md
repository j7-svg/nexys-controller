# Nexys A7 Controller

A controller built in Verilog on the Nexys A7-100T, one stage at a time.

- **Board:** Digilent Nexys A7-100T (`xc7a100tcsg324-1`)
- **Tool:** Vivado 2026.1

| Stage | What it does | Full details |
| --- | --- | --- |
| 0 | Board and project setup | [Open Stage 0](stage0_fpga_setup/README.md) |
| 1 | Switches turn on LEDs | [Open Stage 1](stage1_upload/README.md) |
| 2 | Blinks an LED once per second | [Open Stage 2](stage2_clock_divider/README.md) |
| 3 | Shows LOAd on the 7-segment display | [Open Stage 3](stage3_7segement/README.md) |
| 4 | Button changes LOAd to LOAdEd | [Open Stage 4](stage4_Button_%26_FSM/README.md) |

---

## Stage 0: Board and project setup

Gets the board and an empty Vivado project ready.

![System design](stage0_fpga_setup/01-system-design.png)

---

## Stage 1: Switches to LEDs

Each of the 16 switches turns on the LED above it.

![Board with all 16 LEDs on](stage1_upload/board-labelled.jpg)

---

## Stage 2: Clock divider

Counts the 100 MHz clock to blink LED0 once per second.

![Clock divider schematic](stage2_clock_divider/clock_divider_schematic.png)

https://github.com/user-attachments/assets/871c4b57-5464-479e-98cc-7de5283584fa

---

## Stage 3: 7-segment display

Lights one digit at a time, so fast that the word LOAd looks steady.

![Display circuit schematic](stage3_7segement/schematic-labelled.png)
## Result on the board

![Nexys A7 showing LOAd on the right-hand four digits, with labels](stage3_7segement/board-labelled.jpg)
---

## Next step
Stage 4: use the centre button (BTNC) and a state machine to change the word.

## Stage 4: Button and state machine

The switches pick a word, and the centre button (BTNC) sends it.

![State diagram: IDLE, SEND, WAIT, SHOW](stage4_Button_%26_FSM/images/state-diagram.png)

**On the board:** put SW0 up to show LOAd. Press BTNC, and after 1 second it changes to LOAdEd.

![Board demo in five numbered steps](stage4_Button_%26_FSM/images/board-demo.jpg)

---

## Next step

Stage 5: send the command to a second board over SPI, and read the reply.
