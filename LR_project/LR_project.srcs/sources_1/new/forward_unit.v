`timescale 1ns / 1ps

// ============================================================
// forward_unit.v —— 数据冒险前递决策（纯组合逻辑）
//(借鉴)
// 【数据冒险分析】按生产者与消费者的距离分三种情况：
//   a. 距离 1（相邻）：上一条指令的结果已锁存在 EX/MEM，
//      本条在 EX 段就要用 -> 前递 EX/MEM (sel = 2'b01)。
//      其中 lw 取 dmem 组合读数 (即mem_result)，
//      所以 load 紧跟使用它的指令无需停顿。
//   b. 距离 2：上上条指令的结果在 MEM/WB，
//      前递 MEM/WB (sel = 2'b10)。
//   c. 距离 3：生产者正在 WB 写回、消费者在 ID 读寄存器，
//      由 regfile.v 的 WB->ID 同拍旁路解决，本单元无需处理。
//   同时命中时取 a (EX/MEM 更新鲜)；x0 恒为 0，永不前递。
//
// 选择编码 fwd_*_sel：
//   2'b00 = 用 EX 流水线寄存器里的原值
//   2'b01 = 前递 EX/MEM 结果（最近，优先级最高）
//   2'b10 = 前递 MEM/WB 结果
// ============================================================

module forward_unit(
    input  wire        mem_reg_write,
    input  wire [4:0]  mem_rd,
    input  wire        wb_reg_write,
    input  wire [4:0]  wb_rd,
    input  wire [4:0]  ex_rs1_addr,
    input  wire [4:0]  ex_rs2_addr,

    output wire [1:0]  fwd_a_sel,
    output wire [1:0]  fwd_b_sel
);
    // rs1：EX/MEM 优先于 MEM/WB；x0 永远不参与前递
    assign fwd_a_sel =
        (mem_reg_write && (mem_rd != 5'd0) && (mem_rd == ex_rs1_addr)) ? 2'b01 :
        (wb_reg_write  && (wb_rd  != 5'd0) && (wb_rd  == ex_rs1_addr)) ? 2'b10 : 2'b00;

    // rs2（同时供 ALU B 口与 sw 存数使用）
    assign fwd_b_sel =
        (mem_reg_write && (mem_rd != 5'd0) && (mem_rd == ex_rs2_addr)) ? 2'b01 :
        (wb_reg_write  && (wb_rd  != 5'd0) && (wb_rd  == ex_rs2_addr)) ? 2'b10 : 2'b00;

endmodule
