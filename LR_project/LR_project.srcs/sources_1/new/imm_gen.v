`timescale 1ns / 1ps
`include "define.v"

// ============================================================
// imm_generate —— 立即数生成（ID 段，纯组合逻辑）
// 借鉴B站 ：各格式立即数分别拼装 ， 最后按 opcode 统一选择
// 本工程目前只实现 I / S / B 三种格式。
// ============================================================

module imm_gen(input  wire [31:0] instr,
               output wire [31:0] imm);

    wire [6:0] opcode = instr[6:0];

    // ---------------- 各格式立即数分别拼装 ----------------
    // I 型：12 位有符号扩展（addi / lw）
    wire [31:0] I_imm = {{20{instr[31]}}, instr[31:20]};
    // S 型：12 位有符号扩展（sw 的地址偏移）
    wire [31:0] S_imm = {{20{instr[31]}}, instr[31:25], instr[11:7]};
    // B 型：12 位有符号扩展（beq 的相对跳转，最低位固定为 0）
    wire [31:0] B_imm = {{19{instr[31]}}, instr[31], instr[7],
                         instr[30:25], instr[11:8], 1'b0};
                         // imm[12|11|10:5|4:1|0] = instr[31|7|30:25|11:8|0]

    // ---------------- 按 opcode 统一选择 ----------------
    assign imm = (opcode == `OP_I_ARITH || opcode == `OP_LOAD) ? I_imm :
                 (opcode == `OP_STORE)                         ? S_imm :
                 (opcode == `OP_BRANCH)                        ? B_imm :
                                                                32'b0;

endmodule
