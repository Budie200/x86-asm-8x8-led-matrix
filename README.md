# Memory-Mapped 8×8 LED Display Simulator (8086 ASM)

A 16-bit Intel 8086 assembly simulator that renders scrolling text and individual pixels on a memory-mapped 8×8 LED matrix.

## Features
* **Scrolling text** rendered using an 8×8 bitmap font table
* **Set / clear individual pixels** by row (`0–7`) and column (`0–7`)
* **Interactive CLI menu** built with DOS `INT 21h` calls

## How to Run
1. Open **emu8086** (online 8086 simulators are not supported).
2. Copy and paste the contents of the `.asm` file (or open it directly in emu8086).
3. Click **ASSEMBLE** → **RUN**.

## Run Examples
| Main Menu | Scrolling Text (`YO`) | Set Pixel `(0, 1)` |
| :---: | :---: | :---: |
| ![Main Menu](./docs/RunImages/Menu.png) | ![Scrolling Text](./docs/RunImages/TextDisplay.png) | ![Set Pixel](./docs/RunImages/SetPixel.png)

## Project Info
* **Course:** Microprocessor Design
* **Team:** Abdullah Khataan, Omar Mahmoud  
