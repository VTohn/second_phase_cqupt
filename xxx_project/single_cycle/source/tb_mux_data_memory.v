`timescale 1ns / 1ps

module tb_mux_data_memory;

    reg  [31:0] data_from_alu;
    reg  [31:0] data_from_memory;
    reg  [31:0] pc_plus4;
    reg         mem_to_reg;
    reg         jump;
    wire [31:0] data_to_regfile;

    mux_data_memory mux_inst (
        .data_from_alu    (data_from_alu),
        .data_from_memory (data_from_memory),
        .pc_plus4         (pc_plus4),
        .mem_to_reg       (mem_to_reg),
        .jump             (jump),
        .data_to_regfile  (data_to_regfile)
    );

    integer errors = 0;

    task check;
        input [31:0]  t_alu;
        input [31:0]  t_mem;
        input [31:0]  t_pc4;
        input         t_m2r;
        input         t_jump;
        input [31:0]  expect;
        input [127:0] name;
        begin
            data_from_alu    = t_alu;
            data_from_memory = t_mem;
            pc_plus4         = t_pc4;
            mem_to_reg       = t_m2r;
            jump             = t_jump;
            #1;
            if (data_to_regfile !== expect) begin
                $display("FAIL [%0s] mem_to_reg=%b jump=%b", name, t_m2r, t_jump);
                $display("  alu=%h mem=%h pc4=%h", t_alu, t_mem, t_pc4);
                $display("  got=%h  exp=%h", data_to_regfile, expect);
                errors = errors + 1;
            end else begin
                $display("PASS [%0s]", name);
            end
        end
    endtask

    initial begin
        errors          = 0;
        data_from_alu    = 32'd0;
        data_from_memory = 32'd0;
        pc_plus4         = 32'd0;
        mem_to_reg       = 1'b0;
        jump             = 1'b0;

        $display("======================================== mux_data_memory test =====================");

        // 默认：两条控制线都是 0 -> 选 ALU 结果
        check(32'hAAAA_0001, 32'hBBBB_0002, 32'hCCCC_0003, 1'b0, 1'b0,
              32'hAAAA_0001, "sel_alu");
        // mem_to_reg=1 -> 选内存数据（load）
        check(32'hAAAA_0001, 32'hBBBB_0002, 32'hCCCC_0003, 1'b1, 1'b0,
              32'hBBBB_0002, "sel_mem");
        // jump=1 -> 选 pc+4（JAL/JALR 写返回地址）
        check(32'hAAAA_0001, 32'hBBBB_0002, 32'hCCCC_0003, 1'b0, 1'b1,
              32'hCCCC_0003, "sel_pc4");
        // 优先级：jump=1 且 mem_to_reg=1 -> 必须是 pc+4
        check(32'hAAAA_0001, 32'hBBBB_0002, 32'hCCCC_0003, 1'b1, 1'b1,
              32'hCCCC_0003, "priority_jump");
        // 三路都选到 0（边界）
        check(32'h0000_0000, 32'hFFFF_FFFF, 32'hFFFF_FFFF, 1'b0, 1'b0,
              32'h0000_0000, "zero_alu");
        check(32'hFFFF_FFFF, 32'h0000_0000, 32'hFFFF_FFFF, 1'b1, 1'b0,
              32'h0000_0000, "zero_mem");
        check(32'hFFFF_FFFF, 32'hFFFF_FFFF, 32'h0000_0000, 1'b0, 1'b1,
              32'h0000_0000, "zero_pc4");
        // 三路都选到 0xFFFFFFFF（边界，验证不丢位/不截断）
        check(32'hFFFF_FFFF, 32'h0000_0000, 32'h0000_0000, 1'b0, 1'b0,
              32'hFFFF_FFFF, "max_alu");
        check(32'h0000_0000, 32'hFFFF_FFFF, 32'h0000_0000, 1'b1, 1'b0,
              32'hFFFF_FFFF, "max_mem");
        check(32'h0000_0000, 32'h0000_0000, 32'hFFFF_FFFF, 1'b0, 1'b1,
              32'hFFFF_FFFF, "max_pc4");
        // 组合切换：改 mem_to_reg 不用时钟，输出立刻变
        data_from_alu    = 32'h1111_0000;
        data_from_memory = 32'h2222_0000;
        pc_plus4         = 32'h3333_0000;
        jump             = 1'b0;
        mem_to_reg       = 1'b0;
        #1;
        if (data_to_regfile !== 32'h1111_0000) begin
            $display("FAIL [comb_alu] got=%h", data_to_regfile);
            errors = errors + 1;
        end else $display("PASS [comb_alu]");

        mem_to_reg = 1'b1;
        #1;
        if (data_to_regfile !== 32'h2222_0000) begin
            $display("FAIL [comb_mem] got=%h", data_to_regfile);
            errors = errors + 1;
        end else $display("PASS [comb_mem]");

        jump = 1'b1;
        #1;
        if (data_to_regfile !== 32'h3333_0000) begin
            $display("FAIL [comb_pc4] got=%h", data_to_regfile);
            errors = errors + 1;
        end else $display("PASS [comb_pc4]");

        // jump 拉回 0 后，回到 mem_to_reg 那条路（验证优先级退得回来）
        jump = 1'b0;
        #1;
        if (data_to_regfile !== 32'h2222_0000) begin
            $display("FAIL [comb_jump_off] got=%h", data_to_regfile);
            errors = errors + 1;
        end else $display("PASS [comb_jump_off]");

        $display("=====================================================================");
        if (errors == 0)
            $display("ALL TESTS PASSED");
        else
            $display("%0d TEST(S) FAILED", errors);
        $finish;
    end

endmodule