module mips_tb;

    reg clk, rst;
    wire [31:0] pc_out;
    wire [31:0] reg1_out, reg2_out, reg3_out;
    wire [31:0] reg4_out, reg5_out, reg6_out;

    mips_pipeline uut (
        .clk(clk), .rst(rst),
        .pc_out(pc_out),
        .reg1_out(reg1_out), .reg2_out(reg2_out),
        .reg3_out(reg3_out), .reg4_out(reg4_out),
        .reg5_out(reg5_out), .reg6_out(reg6_out)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    integer cycle;
    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, mips_tb);

        rst = 1; #20; rst = 0;

        $display("=============================================");
        $display("  MIPS 5-Stage Pipeline CPU");
        $display("  ADDI r1,r0,10 -> r1=10");
        $display("  ADDI r2,r0,20 -> r2=20");
        $display("  ADDI r3,r0,5  -> r3=5");
        $display("  ADD  r4,r1,r2 -> r4=30");
        $display("  SUB  r5,r4,r3 -> r5=25");
        $display("  SW   r5,0(r0) -> mem[0]=25");
        $display("  LW   r6,0(r0) -> r6=25");
        $display("=============================================");
        $display("Cyc | PC | r1 | r2 | r3 | r4 | r5 | r6");
        $display("---------------------------------------------");

        for (cycle = 0; cycle < 20; cycle = cycle + 1) begin
            #10;
            $display("%3d | %2d | %2d | %2d | %2d | %2d | %2d | %2d",
                cycle, pc_out,
                reg1_out, reg2_out, reg3_out,
                reg4_out, reg5_out, reg6_out);
        end

        $display("=============================================");
        $display("  Final Values:");
        $display("  r1=%0d (exp 10)", reg1_out);
        $display("  r2=%0d (exp 20)", reg2_out);
        $display("  r3=%0d (exp  5)", reg3_out);
        $display("  r4=%0d (exp 30)", reg4_out);
        $display("  r5=%0d (exp 25)", reg5_out);
        $display("  r6=%0d (exp 25)", reg6_out);

        if (reg1_out==10 && reg2_out==20 && reg3_out==5 &&
            reg4_out==30 && reg5_out==25 && reg6_out==25)
            $display("  ALL CORRECT! Pipeline working!");
        else
            $display("  Mismatch — check above");
        $display("=============================================");
        $finish;
    end
endmodule