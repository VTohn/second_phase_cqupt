`timescale 1ns/1ps
module tb_instr_memory;

reg [31:0] addr;
wire [31:0] instr;

instr_memory instr_memory_inst(
    .addr(addr),
    .instr(instr)
);

integer errors = 0;
integer i;

task check;
    input [31:0] t_addr;
    input [31:0] t_expect;
    input [127:0] name;

    begin
        addr = t_addr;
        #1;
        if(instr !== t_expect)begin
            $display("Fail[%0s]  instr = %h  t_expect = %h  addr = %h",name,instr,t_expect,addr);
            errors = errors + 1;
        end else begin
            $display("Pass[%0s]   instr = %h  add = %h",name,instr,addr);
        end
    end
endtask

initial begin
    errors = 0;
    addr = 32'h0;
    #1;

for(i = 0; i <254; i = i + 1 )begin
    instr_memory_inst.memory[i] = 32'h0000_0013;
end
    instr_memory_inst.memory[0]   = 32'h0050_0093;   // addi x1, x0, 5
    instr_memory_inst.memory[1]   = 32'h00A0_0113;   // addi x2, x0, 10
    instr_memory_inst.memory[2]   = 32'h0020_81B3;   // add  x3, x1, x2
    instr_memory_inst.memory[255] = 32'hDEAD_BEEF;   // last word

    $display("================ instr_memory test =======================");

    check(32'h0000_0000,32'h0050_0093,"word_0");

    check(32'h0000_0004,32'h00A0_0113,"word_1");

    check(32'h0000_0008,32'h0020_81B3,"word_2");

    check(32'h0000_0010,32'h0000_0013,"nop_gap");

    check(32'h0000_03FC, 32'hDEAD_BEEF, "word_255");

    check(32'h0000_0002, 32'h0050_0093, "unaligned_bit1");//低2位丢弃

    check(32'h0000_0001, 32'h0050_0093, "unaligned_bit0");//低两位丢弃

    check(32'h0000_0400, 32'h0050_0093, "wrap_0x400");//超出范围

$display("=============================================================");
    if (errors == 0)
        $display("ALL TESTS PASSED");
    else
        $display("%0d TEST(S) FAILED", errors);

    $fflush();
    $finish;
end


endmodule