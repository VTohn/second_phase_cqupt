`timescale 1ns/1ps
module tb_if_id_reg;

reg clk;
reg rst;
reg flush;
reg hold;
reg [31:0] instr_in;
reg [31:0] pc_in;

wire [31:0] instr_out;
wire [31:0] pc_out;
wire valid;

if_id_reg if_id_reg_inst (
    .clk(clk),
    .rst(rst),
    .flush(flush),
    .hold(hold),
    .instr_in(instr_in),
    .pc_in(pc_in),
    .valid(valid),
    .instr_out(instr_out),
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
    task expect_out;
        input [31:0]  e_instr;
        input [31:0]  e_pc;
        input         e_valid;
        input [127:0] name;
        begin
            if (valid !== e_valid || instr_out !== e_instr || pc_out !== e_pc) begin
                $display("FAIL [%0s] got: valid=%b pc=%h instr=%h | expect: valid=%b pc=%h instr=%h",
                         name, valid, pc_out, instr_out, e_valid, e_pc, e_instr);
                errors = errors + 1;
            end else begin
                $display("PASS [%0s] valid=%b pc=%h instr=%h",
                         name, valid, pc_out, instr_out);
            end
        end
    endtask
initial begin
        rst = 0; flush = 0; hold = 0;
        instr_in = 32'h0000_0000;
        pc_in    = 32'h0000_0000;
        //复位：valid 清 0，pc/instr 清 0
        #1;
        expect_out(32'h0000_0000, 32'h0000_0000, 1'b0, "reset_async");
        //释放复位，正常装载第一条
        rst = 1;
        instr_in = 32'h0050_0093;      // addi x1, x0, 5
        pc_in    = 32'h0000_0100;
        tick();
        expect_out(32'h0050_0093, 32'h0000_0100, 1'b1, "load_1");
        //正常装载第二条
        instr_in = 32'h0010_0113;      // addi x2, x0, 1
        pc_in    = 32'h0000_0104;
        tick();
        expect_out(32'h0010_0113, 32'h0000_0104, 1'b1, "load_2");
        //hold=1：输入变了，输出必须保持原值
        hold = 1;
        instr_in = 32'hDEAD_BEEF;
        pc_in    = 32'hFFFF_FFFF;
        tick();
        expect_out(32'h0010_0113, 32'h0000_0104, 1'b1, "hold_keep");
        //hold 再来一拍：还是保持
        tick();
        expect_out(32'h0010_0113, 32'h0000_0104, 1'b1, "hold_keep_2");
        //释放 hold：新输入被装入
        hold = 0;
        instr_in = 32'h00A0_0093;
        pc_in    = 32'h0000_0108;
        tick();
        expect_out(32'h00A0_0093, 32'h0000_0108, 1'b1, "load_after_hold");
        //flush=1：valid 变 0（pc/instr 保持旧值）
        flush = 1;
        instr_in = 32'h1234_5678;
        pc_in    = 32'h0000_010C;
        tick();
        expect_out(32'h00A0_0093, 32'h0000_0108, 1'b0, "flush_valid0");
        //flush 和 hold 同时为 1：flush 优先
        hold = 1;
        tick();
        expect_out(32'h00A0_0093, 32'h0000_0108, 1'b0, "flush_beats_hold");
        //清 flush、hold 后恢复正常装载
        flush = 0; hold = 0;
        instr_in = 32'h0010_0113;
        pc_in    = 32'h0000_0110;
        tick();
        expect_out(32'h0010_0113, 32'h0000_0110, 1'b1, "load_after_flush");
        //时钟沿之前改输入：输出不能立刻变（说明它是寄存器）
        instr_in = 32'hCAFE_BABE;
        pc_in    = 32'h0000_0114;
        #1;
        expect_out(32'h0010_0113, 32'h0000_0110, 1'b1, "before_edge_hold");
        //异步复位：不用等时钟沿，立刻清 0
        rst = 0;
        #1;
        expect_out(32'h0000_0000, 32'h0000_0000, 1'b0, "async_reset2");

        if (errors == 0)
            $display("ALL TESTS PASSED");
        else
            $display("%0d TEST(S) FAILED", errors);

        $finish;
    end

endmodule