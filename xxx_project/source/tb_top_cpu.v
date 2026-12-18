`timescale 1ns/1ps

module tb_top_cpu;

reg clk;
reg rst;

top_cpu top_cpu_inst(
    .clk(clk),
    .rst(rst)
);

always #5 clk = ~clk;

integer errors = 0;


task check_reg;
    input [4:0] idx;
    input [31:0] expect;
    input [127:0] name;
    begin
        if(top_cpu_inst.regfile_inst.reg_file[idx] !== expect)begin
            $display("Fail[%0s] x%0d got=%h exp=%h",name, idx, top_cpu_inst.regfile_inst.reg_file[idx], expect);
            errors = errors + 1;
        end else begin
            $display("PASS [%0s] x%0d = %h", name, idx, expect);
        end
    end
    endtask

task check_mem_byte;
    input [11:0] idx;
    input [31:0] expect;
    input [127:0] name;

    begin
        if(top_cpu_inst.data_memory_inst.memory[idx] !== expect)begin
            $display("Fail[%0s]  x%0d got=%h exp=%h",name, idx, top_cpu_inst.data_memory_inst.memory[idx], expect);
            errors = errors + 1;
        end else begin
            $display("PASS [%0s] x%0d = %h", name, idx, expect);
        end
    end
    endtask

task check_pc;
    input [31:0]  expect;
    input [127:0] name;
    begin
        if (top_cpu_inst.pc !== expect) begin
            $display("FAIL [%0s] pc got=%h exp=%h", name, top_cpu_inst.pc, expect);
            errors = errors + 1;
        end else begin
            $display("PASS [%0s] pc = %h", name, expect);
        end
    end
    endtask

    initial begin
        clk = 0;
        rst = 0;

        #1;

        top_cpu_inst.instr_mem_inst.memory[0] = 32'h00500093; // addi x1, x0, 5
        top_cpu_inst.instr_mem_inst.memory[1] = 32'h00300113; // addi x2, x0, 3
        top_cpu_inst.instr_mem_inst.memory[2] = 32'h002081b3; // add  x3, x1, x2
        top_cpu_inst.instr_mem_inst.memory[3] = 32'h00302023; // sw   x3, 0(x0)
        top_cpu_inst.instr_mem_inst.memory[4] = 32'h00002203; // lw   x4, 0(x0)
        top_cpu_inst.instr_mem_inst.memory[5] = 32'h0000006f; // jal  x0, 0

        #19;
        rst = 1;
        $display("===================================== top_cpu test ============================");

        check_pc(32'h0000_0000, "reset_pc");

        repeat (6) @(posedge clk);
        #1;

        check_pc  (32'h0000_0014, "after_6_instr");
        check_reg (5'd1, 32'h0000_0005, "x1_addi");
        check_reg (5'd2, 32'h0000_0003, "x2_addi");
        check_reg (5'd3, 32'h0000_0008, "x3_add");
        check_reg (5'd4, 32'h0000_0008, "x4_lw");

        check_mem_byte(12'd0, 8'h08, "mem0");
        check_mem_byte(12'd1, 8'h00, "mem1");
        check_mem_byte(12'd2, 8'h00, "mem2");
        check_mem_byte(12'd3, 8'h00, "mem3");

        $display("====================================");
        if (errors == 0)
            $display("ALL TESTS PASSED");
        else
            $display("%0d TEST(S) FAILED", errors);

        $finish;
    end

endmodule