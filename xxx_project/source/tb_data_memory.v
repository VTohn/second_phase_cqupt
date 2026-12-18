// 写：posedge clk，mem_write=1 时按 funct3 决定写几字节
//   funct3=000 -> SB  写 1 字节
//   funct3=001 -> SH  写 2 字节
//   funct3=010/011/default -> SW  写 4 字节

// 读：组合读（always @(*)），按 funct3 决定读法
//   funct3=000 -> LB   符号扩展
//   funct3=001 -> LH   符号扩展
//   funct3=010 -> LW
//   funct3=100 -> LBU  零扩展
//   funct3=101 -> LHU  零扩展
//   default    -> LW
`timescale 1ns/1ps
module tb_data_memory;
reg clk;
reg [31:0] addr;
reg [31:0] data_in;
reg mem_read;
reg mem_write;
reg [2:0] funct3;
wire [31:0] data_out;

data_memory data_memory_inst(
    .clk(clk),
    .addr(addr),
    .data_in(data_in),
    .mem_read(mem_read),
    .mem_write(mem_write),
    .funct3(funct3),
    .data_out(data_out)
);

integer errors = 0;

task tick;
        begin
            clk = 1'b1; #1;
            clk = 1'b0; #1;
        end
    endtask

task check;
        input [31:0]  t_addr;
        input [2:0]   t_funct3;
        input [31:0]  t_data_out;
        input [127:0] name;
        begin
            addr   = t_addr;
            funct3 = t_funct3;
            #1;
            if (data_out !== t_data_out) begin
                $display("FAIL [%0s] addr=%h funct3=%b", name, t_addr, t_funct3);
                $display("  got=%h  exp=%h", data_out, t_data_out);
                errors = errors + 1;
            end else begin
                $display("PASS [%0s]", name);
            end
        end
    endtask

task write_mem;
        input [31:0] t_addr;
        input [31:0] t_data_in;
        input [2:0]  t_funct3;
        begin
            addr    = t_addr;
            data_in   = t_data_in;
            mem_write = 1'b1;
            mem_read  = 1'b0;
            funct3    = t_funct3;
            tick;
            mem_write = 1'b0;
        end
    endtask

    initial begin
        errors    = 0;
        clk       = 1'b0;
        addr      = 32'd0;
        data_in   = 32'd0;
        mem_read  = 1'b0;
        mem_write = 1'b0;
        funct3    = 3'b010;

        $display("======================================== data_memory test ==================================");
        // 1) SW 写一个字，LW 读回（小端验证）
        write_mem(32'd0, 32'h1234_5678, 3'b010);
        check(32'd0, 3'b010, 32'h1234_5678, "sw_lw");
        check(32'd0, 3'b000, 32'h0000_0078, "lw_lb_byte0");
        check(32'd0, 3'b001, 32'h0000_5678, "lw_lh_lowhalf");
        check(32'd1, 3'b000, 32'h0000_0056, "lw_lb_byte1");
        // 2) SB 只改 1 字节
        write_mem(32'd1, 32'h0000_00AA, 3'b000);
        check(32'd0, 3'b010, 32'h1234_AA78, "sb_only_byte1");
        // 3) SH 只改 2 字节（低半字 / 高半字）
        write_mem(32'd12, 32'h1122_3344, 3'b010);
        write_mem(32'd12, 32'h0000_BEEF, 3'b001);
        check(32'd12, 3'b010, 32'h1122_BEEF, "sh_low_half");
        write_mem(32'd14, 32'h0000_CAFE, 3'b001);
        check(32'd12, 3'b010, 32'hCAFE_BEEF, "sh_high_half");
        // 4) LB / LBU 符号扩展 vs 零扩展（字节 0x80 = -128 或 128）
        write_mem(32'd20, 32'h0000_0080, 3'b010);
        check(32'd20, 3'b000, 32'hFFFF_FF80, "lb_sign_ext");
        check(32'd20, 3'b100, 32'h0000_0080, "lbu_zero_ext");
        // 5) LH / LHU 符号扩展 vs 零扩展（半字 0x8000）
        write_mem(32'd24, 32'h0000_8000, 3'b010);
        check(32'd24, 3'b001, 32'hFFFF_8000, "lh_sign_ext");
        check(32'd24, 3'b101, 32'h0000_8000, "lhu_zero_ext");
        // 6) 地址隔离：写 addr=16 不能影响 addr=0
        write_mem(32'd16, 32'hAABB_CCDD, 3'b010);
        check(32'd16, 3'b010, 32'hAABB_CCDD, "addr_isolation_b");
        check(32'd0,  3'b010, 32'h1234_AA78, "addr_isolation_a");
        // 7) mem_write=0 时不能写入
        addr      = 32'd0;
        data_in   = 32'hDEAD_BEEF;
        mem_write = 1'b0;
        funct3    = 3'b010;
        tick;
        check(32'd0, 3'b010, 32'h1234_AA78, "we0_no_write");
        // 8) 写需要时钟沿：没 tick 前读到的还是旧值
        write_mem(32'd28, 32'h1111_1111, 3'b010);
        addr      = 32'd28;
        data_in   = 32'hCAFE_BABE;
        mem_write = 1'b1;
        funct3    = 3'b010;
        check(32'd28, 3'b010, 32'h1111_1111, "write_needs_clk");
        tick;
        mem_write = 1'b0;
        check(32'd28, 3'b010, 32'hCAFE_BABE, "write_after_clk");
        // 9) 组合读：换地址不用时钟
        check(32'd0,  3'b010, 32'h1234_AA78, "comb_read_1");
        check(32'd28, 3'b010, 32'hCAFE_BABE, "comb_read_2");

        $display("=============================================");
        if (errors == 0)
            $display("ALL 18 TESTS PASSED");
        else
            $display("%0d TEST(S) FAILED", errors);
        $finish;
    end

endmodule
