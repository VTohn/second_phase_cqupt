`timescale 1ns/1ps
module tb_branch_addr;
    reg branch;
    reg [2:0] funct3;
    reg [31:0] rs1_data;
    reg [31:0] rs2_data;
    reg [31:0] pc;
    reg [31:0] imm;
    wire [31:0] branch_addr;
    wire branch_taken;

    branch_addr branch_addr_inst(
    .branch(branch),
    .funct3(funct3),
    .rs1_data(rs1_data),
    .rs2_data(rs2_data),
    .pc(pc),
    .imm(imm),
    .branch_addr(branch_addr),
    .branch_taken(branch_taken)
    );

    integer errors = 0;

    task check;
        input t_branch;
        input [31:0] t_funct3;
        input [31:0] t_rs1_data;
        input [31:0] t_rs2_data;
        input [31:0] t_pc;
        input [31:0] t_imm;
        input t_branch_taken;
        input [31:0] t_branch_addr;
        input [127:0] name;

        begin
            branch = t_branch;
            funct3 = t_funct3;
            rs1_data = t_rs1_data;
            rs2_data = t_rs2_data;
            pc = t_pc;
            imm = t_imm;
        #1;
        if (branch_adddr !== t_branch_addr || branch_taken !== t_branch_taken)begin
            $display("Fail[%0s]  got: branch_addr = %h  branch_takrn = %h",name,branch_addr,branch_taken);
            $display("expect: branch_addr = %h  branch_taken = %h",t_branch_addr,t_branch_taken);
            errors = errors + 1;
        end else begin
            $display("Paee[%0s]",name);
        end

        end
    endtask

    initial begin
        $display("============================= branch_addr test =============================");
        // 1) branch=0：不管比较结果如何都不跳
        check(0, 3'b000, 32'd5, 32'd5, 32'h1000, 32'h8, 0, 32'h1008, "branch_off");
        // 2) branch=0 时 branch_addr 仍然按 pc+imm 计算（负数偏移）
        check(0, 3'b000, 32'd5, 32'd5, 32'h1000, 32'hFFFF_FFF0, 0, 32'h0FF0, "branch_off_neg_imm");
        // 3) BEQ
        check(1, 3'b000, 32'd7, 32'd7, 32'h1000, 32'h8, 1, 32'h1008, "beq_taken");
        check(1, 3'b000, 32'd7, 32'd8, 32'h1000, 32'h8, 0, 32'h1008, "beq_not");
        // 4) BNE
        check(1, 3'b001, 32'd7, 32'd8, 32'h1000, 32'h8, 1, 32'h1008, "bne_taken");
        check(1, 3'b001, 32'd7, 32'd7, 32'h1000, 32'h8, 0, 32'h1008, "bne_not");
        // 5) BLT（有符号）：0xFFFFFFFF = -1 < 1 -> taken
        check(1, 3'b100, 32'hFFFF_FFFF, 32'd1, 32'h1000, 32'h8, 1, 32'h1008, "blt_taken_neg");
        // 6) BLT：1 < -1 -> not taken
        check(1, 3'b100, 32'd1, 32'hFFFF_FFFF, 32'h1000, 32'h8, 0, 32'h1008, "blt_not_pos");
        // 7) BGE（有符号）：1 >= -1 -> taken
        check(1, 3'b101, 32'd1, 32'hFFFF_FFFF, 32'h1000, 32'h8, 1, 32'h1008, "bge_taken");
        // 8) BGE：-1 >= 1 -> not taken
        check(1, 3'b101, 32'hFFFF_FFFF, 32'd1, 32'h1000, 32'h8, 0, 32'h1008, "bge_not");
        // 9) 相等时：BLT 不成立、BGE 成立
        check(1, 3'b100, 32'd5, 32'd5, 32'h1000, 32'h8, 0, 32'h1008, "blt_eq");
        check(1, 3'b101, 32'd5, 32'd5, 32'h1000, 32'h8, 1, 32'h1008, "bge_eq");
        // 10) BLTU（无符号）：0xFFFFFFFF < 1 -> not taken（和 BLT 结论相反！）
        check(1, 3'b110, 32'hFFFF_FFFF, 32'd1, 32'h1000, 32'h8, 0, 32'h1008, "bltu_not");
        // 11) BLTU：1 < 0xFFFFFFFF -> taken
        check(1, 3'b110, 32'd1, 32'hFFFF_FFFF, 32'h1000, 32'h8, 1, 32'h1008, "bltu_taken");
        // 12) BGEU（无符号）：0xFFFFFFFF >= 1 -> taken
        check(1, 3'b111, 32'hFFFF_FFFF, 32'd1, 32'h1000, 32'h8, 1, 32'h1008, "bgeu_taken");
        // 13) BGEU：1 >= 0xFFFFFFFF -> not taken
        check(1, 3'b111, 32'd1, 32'hFFFF_FFFF, 32'h1000, 32'h8, 0, 32'h1008, "bgeu_not");
        // 14) 非法 funct3 -> cmp=0 -> 不跳
        check(1, 3'b010, 32'd5, 32'd5, 32'h1000, 32'h8, 0, 32'h1008, "invalid_f3_010");
        check(1, 3'b011, 32'd5, 32'd5, 32'h1000, 32'h8, 0, 32'h1008, "invalid_f3_011");
        // 15) pc + imm 溢出回绕：0xFFFFFFFC + 8 = 0x4
        check(1, 3'b000, 32'd0, 32'd0, 32'hFFFF_FFFC, 32'h8, 1, 32'h0000_0004, "wrap_pc");

        $display("==============================================================");
        if(errors == 0)begin
            $display("All Test Passed");
        end else begin
            $display("%0d Test Fail",errors);
        end
        $fflush();
        $finish;
    end
endmodule
    