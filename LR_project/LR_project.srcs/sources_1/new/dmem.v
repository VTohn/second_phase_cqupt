`timescale 1ns / 1ps

// ============================================================
// 数据存储器 dmem（MEM 访存级）：组合读 + 时钟沿写，按字寻址。
// 支持 lw / sw。
// ============================================================

module dmem(
        input         clk,
        input         we,
        input  [31:0] addr,
        input  [31:0] wdata,        // 写入数据，来自 EX

        output [31:0] rd_data);    // 读出数据，供写回

    reg [31:0] mem [0:255];
    integer i;

    initial begin
        for (i = 0; i < 256; i = i + 1)
            mem[i] = 32'b0;
    end
    // 256 个 32 位存储单元（数组），按字读（addr 低 2 位忽略）

    assign rd_data = mem[addr[9:2]];          // 按字读（低两位为0，无效）
    // 组合读：给地址立即出数，无需时钟
    // 时序写：时钟上升沿且 we=1 时写入
    always @(posedge clk) begin
        if (we)
            mem[addr[9:2]] <= wdata;         // 按字写
    end

endmodule
