`timescale 1ns / 1ps
module tb_control;

reg  [6:0] opcode;
wire branch;
wire mem_read;
wire mem_to_reg;
wire [1:0] alu_op;
wire mem_write;
wire alu_src;
wire reg_write;
wire jump;
wire jump_reg;

control control_inst (
    .opcode(opcode),
    .branch(branch),
    .mem_read(mem_read),
    .mem_to_reg(mem_to_reg),
    .alu_op(alu_op),
    .mem_write(mem_write),
    .alu_src(alu_src),
    .reg_write(reg_write),
    .jump(jump),
    .jump_reg(jump_reg)
);

integer errors = 0;

task check;
    input [6:0] t_opcode;
    input t_branch;
    input t_mem_read;
    input t_mem_to_reg;
    input [1:0] t_alu_op;
    input t_mem_write;
    input t_alu_src;
    input t_reg_write;
    input t_jump;
    input t_jump_reg;
    input [127:0] name;

    begin
        opcode = t_opcode;
        #1;
        if (branch     !== t_branch    ||
            mem_read   !== t_mem_read  ||
            mem_to_reg !== t_mem_to_reg||
            alu_op     !== t_alu_op    ||
            mem_write  !== t_mem_write ||
            alu_src    !== t_alu_src   ||
            reg_write  !== t_reg_write ||
            jump       !== t_jump      ||
            jump_reg   !== t_jump_reg)
            begin
                $display("Fail[%0s]",name);
                $display("  got: b=%b mr=%b m2r=%b op=%b mw=%b as=%b rw=%b j=%b jr=%b",
                    branch, mem_read, mem_to_reg, alu_op,
                    mem_write, alu_src, reg_write, jump, jump_reg);
                $display("  exp: b=%b mr=%b m2r=%b op=%b mw=%b as=%b rw=%b j=%b jr=%b",
                    t_branch, t_mem_read, t_mem_to_reg, t_alu_op,
                    t_mem_write, t_alu_src, t_reg_write, t_jump, t_jump_reg);
                    errors = errors + 1;
            end else begin
                $display("PASS [%0s]", name);
            end
    end
endtask

initial begin
    errors = 0;
    $display("=========================== control test ===============================");
    check(7'b011_0011, 0,0,0, 2'b10, 0,0,1, 0,0, "R");
    check(7'b001_0011, 0,0,0, 2'b11, 0,1,1, 0,0, "I");
    check(7'b000_0011, 0,1,1, 2'b00, 0,1,1, 0,0, "load");
    check(7'b010_0011, 0,0,0, 2'b00, 1,1,0, 0,0, "store");
    check(7'b110_0011, 1,0,0, 2'b01, 0,0,0, 0,0, "branch");
    check(7'b110_1111, 0,0,0, 2'b00, 0,0,1, 1,0, "jal");
    check(7'b110_0111, 0,0,0, 2'b00, 0,1,1, 1,1, "jalr");
    check(7'b011_0111, 0,0,0, 2'b00, 0,1,1, 0,0, "lui");
    check(7'b001_0111, 0,0,0, 2'b00, 0,1,1, 0,0, "auipc");
    check(7'b111_1111, 0,0,0, 2'b00, 0,0,0, 0,0, "unknown");
    check(7'b000_0000, 0,0,0, 2'b00, 0,0,0, 0,0, "all_zero");
if (errors == 0)
            $display("ALL %0d TESTS PASSED", 11);
        else
            $display("%0d TEST(S) FAILED", errors);
    $finish;
end

endmodule