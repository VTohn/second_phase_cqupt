`timescale 1ns/1ps
module tb_pc_src;

reg [31:0] pc;
reg [31:0] imm;
reg [31:0] alu_output;
reg        jump;
reg        jump_reg;
reg        branch_taken;

wire [31:0] next_pc;

pc_src pc_src_inst(
    .pc(pc),
    .imm(imm),
    .alu_output(alu_output),
    .jump(jump),
    .jump_reg(jump_reg),
    .branch_taken(branch_taken),
    .next_pc(next_pc)

);

integer errors;

task check;
    input [31:0] t_pc;
    input [31:0] t_imm;
    input [31:0] t_alu_output;
    input        t_jump;
    input        t_jump_reg;
    input        t_branch_taken;
    input [31:0] t_expect;
    input [127:0] name;

begin
   pc = t_pc;
   imm = t_imm;
   alu_output = t_alu_output;
   jump = t_jump;
   jump_reg = t_jump_reg;
   branch_taken = t_branch_taken;

   #1;//等组合逻辑稳定·

    if(t_expect !== next_pc)begin
        $display("Fail[%0s]  nect_pc = %h  t_expect = %h",name,next_pc,t_expect);
        errors = errors + 1;
    end else begin
       $display("Pass[%0s] next_pc = %h",name,next_pc);
    end
end
endtask



initial begin
    $display("========================= pc_src test start ==============================");

errors = 0;

//顺序执行：pc + 4
check(32'h0000_1000, 32'h0000_0000, 32'h0000_0000,0, 0, 0,32'h0000_1004, "seq");
//JAL：pc + imm（imm=8，跳过 2 条指令
check(32'h0000_1000, 32'h0000_0008, 32'h0000_0000,1, 0, 0,32'h0000_1008, "jal");
//JALR：目标来自 ALU 输出（4 字节对齐）
check(32'h0000_1000, 32'h0000_0000, 32'h0000_2000,1, 1, 0,32'h0000_2000, "jalr");
//分支成立，向后跳：pc + (-16)
check(32'h0000_1000, 32'hFFFF_FFF0, 32'h0000_0000,0, 0, 1,32'h0000_0FF0, "branch_back");
//分支成立，向前跳：pc + 12
check(32'h0000_1000, 32'h0000_000C, 32'h0000_0000,0, 0, 1,32'h0000_100C, "branch_fwd");
//分支不成立：pc + 4（与 ④ 构成对照组）
check(32'h0000_1000, 32'hFFFF_FFF0, 32'h0000_0000,0, 0, 0,32'h0000_1004, "branch_not");
//优先级：jump_reg 与 jump 同时为 1 → 必须走 JALR
check(32'h0000_1000, 32'h0000_0008, 32'h0000_3000,1, 1, 1,32'h0000_3000, "prio_jalr");
//jump=1 且 jump_reg=0：必须走 pc+imm
//alu 给毒值 0xDEAD_BEE0，若误走 JALR 立刻暴露
check(32'h0000_1000, 32'h0000_0008, 32'hDEAD_BEE0,1, 0, 0,32'h0000_1008, "jal_not_jalr");


$display("========================================");
        if (errors == 0)
            $display("ALL TESTS PASSED");
        else
            $display("%0d TEST(S) FAILED", errors);
        $display("========================================");

        $finish;
    end

endmodule