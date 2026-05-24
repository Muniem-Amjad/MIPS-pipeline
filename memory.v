// --- Instruction Memory ---
module instruction_memory(
    input  [31:0] addr,      // PC value
    output [31:0] instruction // fetched instruction
);
    reg [31:0] mem [0:63];   // 64 instructions max

    initial begin
        // MIPS instructions in binary
        // Format R-type: opcode(6) rs(5) rt(5) rd(5) shamt(5) funct(6)
        // Format I-type: opcode(6) rs(5) rt(5) immediate(16)

        // ADDI r1, r0, 10  → r1 = 0 + 10 = 10
        // opcode=001000 rs=00000 rt=00001 imm=0000000000001010
        mem[0] = 32'b00100000000000010000000000001010;

        // ADDI r2, r0, 20  → r2 = 0 + 20 = 20
        // opcode=001000 rs=00000 rt=00010 imm=0000000000010100
        mem[1] = 32'b00100000000000100000000000010100;

        // ADDI r3, r0, 5   → r3 = 5
        // opcode=001000 rs=00000 rt=00011 imm=0000000000000101
        mem[2] = 32'b00100000000000110000000000000101;

        // ADD r4, r1, r2   → r4 = r1 + r2 = 30
        // opcode=000000 rs=00001 rt=00010 rd=00100 shamt=00000 funct=100000
        mem[3] = 32'b00000000001000100010000000100000;

        // SUB r5, r4, r3   → r5 = r4 - r3 = 25
        // opcode=000000 rs=00100 rt=00011 rd=00101 shamt=00000 funct=100010
        mem[4] = 32'b00000000100000110010100000100010;

        // AND r6, r1, r2   → r6 = r1 & r2
        // opcode=000000 rs=00001 rt=00010 rd=00110 shamt=00000 funct=100100
        mem[5] = 32'b00000000001000100011000000100100;

        // OR r7, r1, r2    → r7 = r1 | r2
        // opcode=000000 rs=00001 rt=00010 rd=00111 shamt=00000 funct=100101
        mem[6] = 32'b00000000001000100011100000100101;

        // SW r4, 0(r0)     → Memory[0] = r4 = 30
        // opcode=101011 rs=00000 rt=00100 imm=0000000000000000
        mem[7] = 32'b10101100000001000000000000000000;

        // LW r8, 0(r0)     → r8 = Memory[0] = 30
        // opcode=100011 rs=00000 rt=01000 imm=0000000000000000
        mem[8] = 32'b10001100000010000000000000000000;

        // BEQ r1, r1, -1   → branch (taken, infinite loop for test)
        // opcode=000100 rs=00001 rt=00001 imm=1111111111111111
        mem[9] = 32'b00010000001000011111111111111111;

        // fill rest with NOP (no operation = all zeros)
        mem[10] = 32'b0; mem[11] = 32'b0;
        mem[12] = 32'b0; mem[13] = 32'b0;
        mem[14] = 32'b0; mem[15] = 32'b0;
    end

    // read is combinational — word addressed
    assign instruction = mem[addr[31:2]];

endmodule


// --- Data Memory ---
module data_memory(
    input clk,
    input mem_read,          // 1 = read from memory
    input mem_write,         // 1 = write to memory
    input [31:0] addr,       // memory address
    input [31:0] write_data, // data to write (SW)
    output reg [31:0] read_data // data read (LW)
);
    reg [31:0] mem [0:63];   // 64 words of data memory

    integer i;
    initial begin
        for (i = 0; i < 64; i = i + 1)
            mem[i] = 32'b0;
    end

    // write on clock edge
    always @(posedge clk) begin
        if (mem_write)
            mem[addr[31:2]] <= write_data;
    end

    // read is combinational
    always @(*) begin
        if (mem_read)
            read_data = mem[addr[31:2]];
        else
            read_data = 32'b0;
    end

endmodule