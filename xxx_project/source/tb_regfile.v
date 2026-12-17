`timescale 1ns/1ps
module tb_regfile;
reg         clk;
reg         rst;
reg         reg_write;
reg  [4:0]  rs1_addr;
reg  [4:0]  rs2_addr;
reg  [4:0]  rd_addr;
reg  [31:0] rd_data;
wire [31:0] rs1_data;
wire [31:0] rs2_data;

regfile regfile_inst(
    .clk(clk),
    .rst(rst),
    .reg_write(reg_write),
    .rs1_addr(rs1_addr),
    .rs2_addr(rs2_addr),
    .rd_addr(rd_addr),
    .rd_data(rd_data),
    .rs1_data(rs1_data),
    .rs2_data(rs2_data)
);

integer errors = 0;

task tick;
        begin
            clk = 1'b1; #1;
            clk = 1'b0; #1;
        end
    endtask

task check;
        input [31:0]  t_rs1_data;
        input [31:0]  t_rs2_data;
        input [127:0] name;
        begin
            #1;
            if (rs1_data !== t_rs1_data || rs2_data !== t_rs2_data) begin
                $display("FAIL [%0s] rs1_addr=%0d rs2_addr=%0d",
                            name, rs1_addr, rs2_addr);
                $display("got: rs1=%h rs2=%h", rs1_data, rs2_data);
                $display("expect: rs1=%h rs2=%h", t_rs1_data, t_rs2_data);
                errors = errors + 1;
            end else begin
                $display("PASS [%0s]", name);
            end
        end
    endtask


initial begin
    errors    = 0;
    clk       = 1'b0;
    rst       = 1'b0;
    reg_write = 1'b0;
    rs1_addr  = 5'd0;
    rs2_addr  = 5'd0;
    rd_addr   = 5'd0;
    rd_data   = 32'd0;


    $display("====================================== regfile test===================================");

    // 1) 复位后所有寄存器为 0
    rs1_addr = 5'd1;
    rs2_addr = 5'd2;
    check(32'd0, 32'd0, "reset_all_zero");
    // 2) 释放复位，写 x5 = 0x12345678
    rst       = 1'b1;
    reg_write = 1'b1;
    rd_addr   = 5'd5;
    rd_data   = 32'h1234_5678;
    tick;
    rs1_addr  = 5'd5;
    rs2_addr  = 5'd5;
    check(32'h1234_5678, 32'h1234_5678, "write_x5");
    // 3) 再写 x6，两个读端口读不同寄存器
    reg_write = 1'b1;
    rd_addr   = 5'd6;
    rd_data   = 32'hDEAD_BEEF;
    tick;
    rs1_addr  = 5'd5;
    rs2_addr  = 5'd6;
    check(32'h1234_5678, 32'hDEAD_BEEF, "read_two_ports");
    // 4) reg_write=0 时不能写入
    reg_write = 1'b0;
    rd_addr   = 5'd5;
    rd_data   = 32'hAAAA_AAAA;
    tick;
    rs1_addr  = 5'd5;
    rs2_addr  = 5'd5;
    check(32'h1234_5678, 32'h1234_5678, "we0_no_write");
    // 5) x0 永远读 0（即使往 x0 写）
    reg_write = 1'b1;
    rd_addr   = 5'd0;
    rd_data   = 32'hFFFF_FFFF;
    tick;
    rs1_addr  = 5'd0;
    rs2_addr  = 5'd0;
    check(32'd0, 32'd0, "x0_stays_zero");
    // 6) 组合读：改变地址立刻生效，不需要时钟
    rs1_addr  = 5'd6;
    rs2_addr  = 5'd5;
    check(32'hDEAD_BEEF, 32'h1234_5678, "comb_read");
    // 7) 写是时序的：不 tick 不生效
    reg_write = 1'b1;
    rd_addr   = 5'd7;
    rd_data   = 32'h0000_0001;
    rs1_addr  = 5'd7;
    rs2_addr  = 5'd7;
    check(32'd0, 32'd0, "write_needs_clk");
    tick;
    check(32'h0000_0001, 32'h0000_0001, "write_after_clk");
    // 8) 异步复位：拉低 rst 立刻清零，不用等时钟
    rst       = 1'b0;
    rs1_addr  = 5'd5;
    rs2_addr  = 5'd6;
    check(32'd0, 32'd0, "async_reset");
    // 9) 复位释放后重新写入
    rst       = 1'b1;
    reg_write = 1'b1;
    rd_addr   = 5'd3;
    rd_data   = 32'hCAFE_BABE;
    tick;
    rs1_addr  = 5'd3;
    rs2_addr  = 5'd3;
    check(32'hCAFE_BABE, 32'hCAFE_BABE, "write_after_reset");

        $display("===================================================================");
        if (errors == 0)
            $display("ALL 10 TESTS PASSED");
        else
            $display("%0d TEST(S) FAILED", errors);
        $finish;
    end


endmodule