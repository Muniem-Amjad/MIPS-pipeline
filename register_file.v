module register_file(
    input clk,
    input rst,
    input reg_write,          // 1 = write to register
    input [4:0] rs,           // source register 1 address
    input [4:0] rt,           // source register 2 address
    input [4:0] rd,           // destination register address
    input [31:0] write_data,  // data to write
    output [31:0] rs_data,    // data from rs
    output [31:0] rt_data     // data from rt
);

    // 32 registers each 32 bits wide
    reg [31:0] regs [0:31];
    integer i;

    // reset all registers to 0
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            for (i = 0; i < 32; i = i + 1)
                regs[i] <= 32'b0;
        end
        else if (reg_write && rd != 5'b0) begin
            // write to register (never write to $zero)
            regs[rd] <= write_data;
        end
    end

    // read is combinational (instant)
    // if reading $zero always return 0
    assign rs_data = (rs == 5'b0) ? 32'b0 : regs[rs];
    assign rt_data = (rt == 5'b0) ? 32'b0 : regs[rt];

endmodule