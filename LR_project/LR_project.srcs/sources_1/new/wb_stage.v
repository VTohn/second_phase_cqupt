`timescale 1ns / 1ps

// ============================================================
// wb_stage.v —— 写回级：选择写回寄存器堆的数据来源
// lw 写回访存读出值，其余指令写回 ALU 运算结果。
// 把 ?: 判断封在本级内部
// ============================================================

module wb_stage(
    input  wire [31:0] wb_alu_out,
    input  wire [31:0] wb_mem_data,
    input  wire        wb_mem_read,
    output wire [31:0] wb_data
);
    assign wb_data = wb_mem_read ? wb_mem_data : wb_alu_out;

endmodule
