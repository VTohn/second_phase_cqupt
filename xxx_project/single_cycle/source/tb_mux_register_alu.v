`timescale 1ns / 1ps

module tb_mux_register_alu;

    reg  [31:0] reg_data;
    reg  [31:0] imm_data;
    reg         alu_src;
    wire [31:0] ALU_input;

    mux_register_alu mux_inst (
        .reg_data  (reg_data),
        .imm_data  (imm_data),
        .alu_src   (alu_src),
        .ALU_input (ALU_input)
    );

    integer errors = 0;

    task check;
        input [31:0]  t_reg;
        input [31:0]  t_imm;
        input         t_alu_src;
        input [31:0]  expect;
        input [127:0] name;
        begin
            reg_data = t_reg;
            imm_data = t_imm;
            alu_src  = t_alu_src;
            #1;
            if (ALU_input !== expect) begin
                $display("FAIL [%0s] alu_src=%b", name, t_alu_src);
                $display("  reg=%h imm=%h", t_reg, t_imm);
                $display("  got=%h  exp=%h", ALU_input, expect);
                errors = errors + 1;
            end else begin
                $display("PASS [%0s]", name);
            end
        end
    endtask

    initial begin
        errors   = 0;
        reg_data = 32'd0;
        imm_data = 32'd0;
        alu_src  = 1'b0;

        $display("=========================================== mux_register_alu test ======================================");

        // alu_src=0 -> 选寄存器
        check(32'h1111_1111, 32'h2222_2222, 1'b0, 32'h1111_1111, "sel_reg");
        // alu_src=1 -> 选立即数
        check(32'h1111_1111, 32'h2222_2222, 1'b1, 32'h2222_2222, "sel_imm");
        // 边界值：0xFFFFFFFF 与 0
        check(32'h0000_0000, 32'hFFFF_FFFF, 1'b0, 32'h0000_0000, "zero_reg");
        check(32'hFFFF_FFFF, 32'h0000_0000, 1'b0, 32'hFFFF_FFFF, "max_reg");
        check(32'hFFFF_FFFF, 32'h0000_0000, 1'b1, 32'h0000_0000, "zero_imm");
        check(32'h0000_0000, 32'hFFFF_FFFF, 1'b1, 32'hFFFF_FFFF, "max_imm");
        // 两输入相同（选哪个都一样，测不出错但确认不炸）
        check(32'h1234_5678, 32'h1234_5678, 1'b0, 32'h1234_5678, "same_0");
        check(32'h1234_5678, 32'h1234_5678, 1'b1, 32'h1234_5678, "same_1");
        // 选寄存器时，imm 是垃圾值也不影响
        check(32'hAAAA_AAAA, 32'h5555_5555, 1'b0, 32'hAAAA_AAAA, "reg_wins");
        // 选立即数时，reg 是垃圾值也不影响
        check(32'hDEAD_BEEF, 32'h5555_5555, 1'b1, 32'h5555_5555, "imm_wins");
        // 证明是组合逻辑：改输入不用时钟，输出立刻变
        reg_data = 32'h1111_0000;
        imm_data = 32'h2222_0000;
        alu_src  = 1'b0;
        #1;
        if (ALU_input !== 32'h1111_0000) begin
            $display("FAIL [comb_change] reg change not seen");
            errors = errors + 1;
        end else $display("PASS [comb_change]");

        alu_src = 1'b1;
        #1;
        if (ALU_input !== 32'h2222_0000) begin
            $display("FAIL [comb_sel_imm] alu_src switch not seen");
            errors = errors + 1;
        end else $display("PASS [comb_sel_imm]");

        $display("===================================================================================");
        if (errors == 0)
            $display("ALL TESTS PASSED");
        else
            $display("%0d TEST(S) FAILED", errors);
        $finish;
    end

endmodule