module register_file_tb;

    reg clk, rst, reg_write;
    reg [4:0] rs, rt, rd;
    reg [31:0] write_data;
    wire [31:0] rs_data, rt_data;

    register_file uut (
        .clk(clk), .rst(rst),
        .reg_write(reg_write),
        .rs(rs), .rt(rt), .rd(rd),
        .write_data(write_data),
        .rs_data(rs_data), .rt_data(rt_data)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, register_file_tb);

        // reset
        rst = 1; reg_write = 0;
        rs = 0; rt = 0; rd = 0;
        write_data = 0;
        #10; rst = 0;

        $display("=" * 45);
        $display("  Register File Test");
        $display("=" * 45);

        // --- Test 1: write 100 to register 1 ---
        rd = 5'd1; write_data = 32'd100;
        reg_write = 1; #10; reg_write = 0;
        rs = 5'd1; #10;
        $display("r1 = %0d (expected 100)", rs_data);

        // --- Test 2: write 200 to register 2 ---
        rd = 5'd2; write_data = 32'd200;
        reg_write = 1; #10; reg_write = 0;
        rt = 5'd2; #10;
        $display("r2 = %0d (expected 200)", rt_data);

        // --- Test 3: read both simultaneously ---
        rs = 5'd1; rt = 5'd2; #10;
        $display("r1=%0d r2=%0d (expected 100 200)",
                  rs_data, rt_data);

        // --- Test 4: write to $zero (should stay 0) ---
        rd = 5'd0; write_data = 32'd999;
        reg_write = 1; #10; reg_write = 0;
        rs = 5'd0; #10;
        $display("$zero = %0d (expected 0)", rs_data);

        // --- Test 5: write large value ---
        rd = 5'd10; write_data = 32'hDEADBEEF;
        reg_write = 1; #10; reg_write = 0;
        rs = 5'd10; #10;
        $display("r10 = 0x%h (expected 0xDEADBEEF)", rs_data);

        // --- Test 6: overwrite register ---
        rd = 5'd1; write_data = 32'd555;
        reg_write = 1; #10; reg_write = 0;
        rs = 5'd1; #10;
        $display("r1 after overwrite = %0d (expected 555)", rs_data);

        // --- Test 7: reset clears everything ---
        rst = 1; #10; rst = 0;
        rs = 5'd1; rt = 5'd2; #10;
        $display("After reset: r1=%0d r2=%0d (expected 0 0)",
                  rs_data, rt_data);

        $display("=" * 45);
        $display("  All tests done!");
        $display("=" * 45);

        $finish;
    end

endmodule