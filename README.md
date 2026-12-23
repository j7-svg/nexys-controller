# nexys-controller

## What I did
- Created an RTL project for xc7a100tcsg324-1 in Vivado 2026.1
- Wrote top.v: 16 switches drive 16 LEDs (assign LED = SW)
- Uncommented the SW and LED lines in Nexys-A7-100T-Master.xdc

## What I changed from the book's code (and why)
- Listing 4.6 targets the Basys 3; I used the Nexys A7 part and pin file

## Problems and fixes
| Problem | Cause | Fix |
| --- | --- | --- |
| "Failed to create the directory" | Project folder on the Desktop was blocked by Windows | Moved the project to C:\FPGA\Nexys_A7 |

## Result
- Done when: each switch lights the LED above it
- Utilization: __ LUTs, __ flip-flops, __ I/O pins
