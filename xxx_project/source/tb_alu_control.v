`timescale 1ns/1ps
module tb_alu_control;

reg [1:0] alu_op;
reg [2:0] funct3;
reg [6:0] funct7;
wire [5:0] alu_ctrl;

alu_control alu_control_inst(
    .alu_op(alu_op),
    .funct3(funct3),
    .funct7(funct7),
    .alu_ctrl(alu_ctrl)
);

integer errors = 0;

task check;
    input [1:0] t_alu_op;
    input [2:0] t_funct3;
    input [6:0] t_funct7;
    input [5:0] t_alu_ctrl;
    input [127:0] name;

    begin
        alu_op = t_alu_op;
        funct3 = t_funct3;
        funct7 = t_funct7;
        #1;
        if(alu_ctrl == t_alu_ctrl )
        begin
            $display("Fail[%0s]  got: funct3 = %b  funct7 = %b  alu_ctrl = %b",name,funct3,funct7,alu_ctrl);
            $display("expsct:  funct3 = %b  funct7 = %b  alu_ctrl = %b",t_funct3,t_funct7,t_alu_ctrl);
            errors = errors + 1;
        end else begin
        $display("Pass[%0s]",name);
        end
    end
endtask


initial begin
    $display("============================== alu_control test =================");
// alu_op = 00 : load/store 算地址 -> ADD
    check(2'b00, 3'b010, 7'b0000000, 6'b000000, "load_store_ADD");
    // alu_op = 01 : branch 做减法比较 -> SUB
    check(2'b01, 3'b010, 7'b0000000, 6'b000001, "branch_SUB");
    // alu_op = 10 : R 型
    check(2'b10, 3'b000, 7'b0000000, 6'b000000, "R_ADD");
    check(2'b10, 3'b000, 7'b0100000, 6'b000001, "R_SUB");
    check(2'b10, 3'b001, 7'b0000000, 6'b000010, "R_SLL");
    check(2'b10, 3'b010, 7'b0000000, 6'b000011, "R_SLT");
    check(2'b10, 3'b011, 7'b0000000, 6'b000100, "R_SLTU");
    check(2'b10, 3'b100, 7'b0000000, 6'b000101, "R_XOR");
    check(2'b10, 3'b101, 7'b0000000, 6'b000110, "R_SRL");
    check(2'b10, 3'b101, 7'b0100000, 6'b000111, "R_SRA");
    check(2'b10, 3'b110, 7'b0000000, 6'b001000, "R_OR");
    check(2'b10, 3'b111, 7'b0000000, 6'b001001, "R_AND");
    // alu_op = 11 : I 型
    check(2'b11, 3'b000, 7'b0000000, 6'b000000, "I_ADDI");
    check(2'b11, 3'b001, 7'b0000000, 6'b000010, "I_SLLI");
    check(2'b11, 3'b010, 7'b0000000, 6'b000011, "I_SLTI");
    check(2'b11, 3'b011, 7'b0000000, 6'b000100, "I_SLTIU");
    check(2'b11, 3'b100, 7'b0000000, 6'b000101, "I_XORI");
    check(2'b11, 3'b101, 7'b0000000, 6'b000110, "I_SRLI");
    check(2'b11, 3'b101, 7'b0100000, 6'b000111, "I_SRAI");
    check(2'b11, 3'b110, 7'b0000000, 6'b001000, "I_ORI");
    check(2'b11, 3'b111, 7'b0000000, 6'b001001, "I_ANDI");
end
 $display("============================================");
        if (errors == 0)
            $display("ALL 21 TESTS PASSED");
        else
            $display("%0d TEST(S) FAILED", errors);
        $finish;
    end

endmodule