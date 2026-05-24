// --- ALU Control Unit ---
module alu_control(
    input [1:0] alu_op,      // from main control unit
    input [5:0] funct,       // function code from instruction
    output reg [2:0] alu_ctrl // ALU operation select
);
    always @(*) begin
        case(alu_op)
            2'b00: alu_ctrl = 3'b010; // LW/SW → ADD
            2'b01: alu_ctrl = 3'b110; // BEQ   → SUB
            2'b10: begin               // R-type → use funct
                case(funct)
                    6'b100000: alu_ctrl = 3'b010; // ADD
                    6'b100010: alu_ctrl = 3'b110; // SUB
                    6'b100100: alu_ctrl = 3'b000; // AND
                    6'b100101: alu_ctrl = 3'b001; // OR
                    6'b101010: alu_ctrl = 3'b111; // SLT
                    6'b100111: alu_ctrl = 3'b011; // NOR
                    default:   alu_ctrl = 3'b010;
                endcase
            end
            default: alu_ctrl = 3'b010;
        endcase
    end
endmodule

// --- 32-bit ALU ---
module alu(
    input  [31:0] A,
    input  [31:0] B,
    input  [2:0]  alu_ctrl,
    output reg [31:0] result,
    output zero             // 1 if result == 0 (used for BEQ)
);
    always @(*) begin
        case(alu_ctrl)
            3'b000: result = A & B;          // AND
            3'b001: result = A | B;          // OR
            3'b010: result = A + B;          // ADD
            3'b110: result = A - B;          // SUB
            3'b111: result = (A < B) ? 32'd1 : 32'd0; // SLT
            3'b011: result = ~(A | B);       // NOR
            default: result = 32'b0;
        endcase
    end
    assign zero = (result == 32'b0);
endmodule