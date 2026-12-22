# Assignment 2. Register and Memory Operations Analyzer

## A. Project overview

I used NASM and SASM to check how registers and memory work in x86-64. My program loads numbers, reads an array and saves the results in memory. I also checked how the flags change after addition and subtraction and how four bitwise operations work.

## B. Register organization

RAX, RBX, RCX and RDX are general-purpose registers. I used them to store numbers, addresses and an array index.

First I loaded 100 into RAX, 250 into RBX and 500 into RCX. Then I put 0x3A into AL. RAX changed from 100 to 58 because AL is the last byte of RAX. I also loaded 0x1234 into DX.

[First values](docs/screenshots/3_registerRaxRbxRcx.png) and [AL and DX](docs/screenshots/4_RaxAlDx.png)

One register has different names for its parts. RAX is 64 bits, EAX is the lower 32 bits and AX is the lower 16 bits. AH and AL are the high and low bytes of AX. The other registers work the same way.

- RBX, EBX, BX, BH, BL
- RCX, ECX, CX, CH, CL
- RDX, EDX, DX, DH, DL

I started with [RAX = 0x123456789ABCDEF0](docs/screenshots/5_raxInitials.png). EAX was 0x9ABCDEF0, AX was 0xDEF0, AH was 0xDE and AL was 0xF0.

1. I changed [AL to 0x55](docs/screenshots/6_modifyAl.png). RAX became 0x123456789ABCDE55. Only the last byte changed.
2. I changed [AX to 0x1122](docs/screenshots/7_modifyAx.png). RAX became 0x123456789ABC1122. The last two bytes changed.
3. I changed [EAX to 0xAABBCCDD](docs/screenshots/8_modifyEax.png). RAX became 0x00000000AABBCCDD.

In x86-64, the CPU fills the upper 32 bits with zeros when it writes a 32-bit result. This is why the old first half of RAX disappeared. I got the same final value in [RBX, RCX and RDX](docs/screenshots/9_rbxRcxRdx.png).

RIP points to the next instruction. RSP points to the top of the stack. RBP can help locate data in a function's stack frame. RFLAGS holds flags that show information about the result of an operation. GDB shows the lower part as EFLAGS.

CS selects the code segment, DS the data segment, SS the stack segment and ES an extra data segment.

At the [start of main](docs/screenshots/1_initialRegisters.png), RIP was 0x4011A0. It moved to 0x4011A3 and then to 0x4011A4 as the CPU moved to the next instruction. [After push rbx](docs/screenshots/2_afterPush.png), RSP went down by 8 bytes because RBX takes 8 bytes on the stack. EFLAGS stayed at 0x246.

## C. Addressing modes

In NASM the destination is on the left and the source is on the right.

- `mov rax, rbx` copies the value from RBX to RAX. This is register addressing.
- `mov rcx, 100` puts 100 into RCX.
- `mov rdx, 0x1234` puts 0x1234 into RDX.

The last two instructions use immediate addressing because the numbers are written in the instructions. [Register results](docs/screenshots/10_Addressing.png)

My array contains 10, 20, 30, 40 and 50. Each number takes 8 bytes. I loaded each value into RAX and saved it in a separate variable.

- Direct addressing uses the array name. `[numbers]` gave me 10.
- For indirect addressing, `lea rbx, [numbers]` put the starting address in RBX. Then `[rbx]` gave me 10.
- For based-indexed addressing, I used `[rbx + rcx*8]`. The first index is 0, so index 2 gave me 30 and index 3 gave me 40.
- With displacement, I added a fixed number of bytes. `[rbx + 8]` gave me 20 and `[rbx + 16]` gave me 30.

For the fifth number I used `[rbx + rcx*8 + 8]`. RBX is the base address, RCX is the index, 8 is the scale and the last 8 is the displacement. With RCX = 3, I moved 3 × 8 + 8 = 32 bytes from the start and got 50.

[Array and saved results](docs/screenshots/11_MemoryAddresssing.png)

## D. Processor flags

I checked the flags in GDB after each operation. The links show my results.

| Operation | Result | ZF | CF | SF | OF |
|---|---|---|---|---|---|
| [25 − 25](docs/screenshots/12_zeroFlag.png) | 0 | 1 | 0 | 0 | 0 |
| [3 − 5 (16-bit)](docs/screenshots/13_carrySign.png) | 0xFFFE | 0 | 1 | 1 | 0 |
| [127 + 1 (8-bit)](docs/screenshots/14_overflowFlag.png) | 0x80 | 0 | 0 | 1 | 1 |

ZF is the zero flag. It was 1 because 25 − 25 is zero.

CF shows a carry in unsigned addition or a borrow in subtraction. Since 3 is smaller than 5, the CPU needed a borrow. SF is the sign flag. It copies the highest bit of the result. In 0xFFFE this bit is 1. As a signed 16-bit number, the result is −2.

OF shows signed overflow. The largest signed 8-bit number is 127. Adding 1 gave me 0x80, which means −128 as a signed byte. This is why OF and SF were 1. An unsigned byte can hold 128, so CF was 0.

## E. Bitwise operations

I used AL for each test. I loaded the first number again before each operation.

| Operation | Operand A | Operand B | Result |
|---|---|---|---|
| AND | 0x3C | 0x0F | 0x0C |
| OR | 0x3C | 0x0F | 0x3F |
| XOR | 0x3C | 0x0F | 0x33 |
| NOT | 0x3C | — | 0xC3 |

In binary, A is `00111100` and B is `00001111`. I counted the bits from right to left starting at 0.

- AND gives 1 when both bits are 1. In `00001100`, bits 2 and 3 stayed on.
- OR gives 1 when at least one bit is 1. In `00111111`, bits 0 to 5 were on.
- XOR gives 1 when the bits are different. In `00110011`, these were bits 0, 1, 4 and 5.
- NOT flips each bit of A. I got `11000011`. In x86-64, NOT only changes the operand. The CPU keeps the previous flags.

I saved each result in memory. After NOT, AL held 0xC3. [AL and the four saved bytes](docs/screenshots/15_bitwise.png) and [final memory values](docs/screenshots/16_finalMemory.png)

## F. How to run

1. I used Ubuntu x86-64 in UTM with SASM, NASM, GCC and GDB.
2. Open [src/register_analyzer.asm](src/register_analyzer.asm) in SASM. Select NASM and x64 mode. Use the linker option `-no-pie` for the absolute addresses in this code.
3. Click Build and Run. The output window stays empty because the program saves the results in memory.
4. Start debugging. Set a breakpoint on the line after each ADD or SUB. Use `info registers` to see the values and flags.
5. Stop at `pop rbx` and use `x/7gd &direct_first` and `x/4xb &and_result` to see the saved results.

## G. Reflection

I understood the difference between AL and EAX when I saw what happened to RAX after each step. I also learned that I can read the same number in different ways. For example, index 2 and an offset of 16 bytes both gave me 30.

At first I typed `x/i &rip` in GDB and got an error. I learned that I need `x/i $rip` for a register. The flags helped me see why 127 + 1 is a problem for a signed byte. I could use bitwise operations to store several settings in one byte. AND can check a setting, OR can turn it on and XOR can switch it on or off.
