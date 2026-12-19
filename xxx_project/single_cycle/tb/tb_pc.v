`timescale 1ns/1ps
module tb_pc;

reg clk;
reg rst;
reg [31:0] pc_next;
wire [31:0] pc_out;

pc pc_inst(
    .clk(clk),
    .rst(rst),
    .pc_next(pc_next),
    .pc_out(pc_out)
);

initial clk = 0;
always #5 clk = ~clk;

integer errors = 0;

task tick;
    begin
        @(posedge clk);
        #1;
    end
endtask

task expect_pc;
    
    input [31:0] expect;
    input [127:0] name;
    begin
        if(pc_out !== expect)begin
            $display("Fail[%0s]  pc_out = %h  expect = %h",name,pc_out,expect);
            errors = errors + 1;
        end else begin
            $display("Pass[%0s]  pc_out = %h",name,pc_out);
        end
    end
    
endtask

initial begin
    errors = 0;
    rst = 1;
    pc_next = 32'hDEAD_BEEF;
    #2;

    $display("======================pc test========================");
    rst = 0;
    #1;
    expect_pc(32'h0000_0000,"reset");

    rst = 1;
    pc_next = 32'h0000_0001;
    tick;
    expect_pc(32'h0000_0001,"load_1");

    pc_next = 32'hAAAA_AAAA;
    #1;
    expect_pc(32'h0000_0001, "hold_before_edge");

    tick();
    expect_pc(32'hAAAA_AAAA, "load_2");

    rst = 1'b0;
    #1;
    expect_pc(32'h0000_0000, "reset_again");

    rst     = 1'b1;
    pc_next = 32'h0000_2000;
    tick();
    expect_pc(32'h0000_2000, "load_after_reset");

    $display("======================================================");
    if(errors == 0)begin
        $display("All Test Passed");
    end else begin
        $display("%0d TEST(S) FAILED", errors);
    end

    $fflush();
    $finish; 
end
endmodule