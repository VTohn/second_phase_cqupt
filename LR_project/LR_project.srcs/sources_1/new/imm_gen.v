`timescale 1ns / 1ps
`include "define.v"

// ============================================================
// imm_generate —— 立即数生成（ID 段，纯组合逻辑）
// 借鉴B站 ：各格式立即数分别拼装 ， 最后按 opcode 统一选择
// 本工程实现 I / S / B / U / J 五种格式。
// ============================================================

module imm_gen(input  wire [31:0] instr,
               output wire [31:0] imm);

    wire [6:0] opcode = instr[6:0];

    // ---------------- 各格式立即数分别拼装 ----------------
    // I 型：12 位有符号扩展（addi / lw / lb / jalr ...）
    wire [31:0] I_imm = {{20{instr[31]}}, instr[31:20]};
    // S 型：12 位有符号扩展（sw / sb / sh 的地址偏移）
    wire [31:0] S_imm = {{20{instr[31]}}, instr[31:25], instr[11:7]};
    // B 型：12 位有符号扩展（beq/bne/... 的相对跳转，最低位固定为 0）
    wire [31:0] B_imm = {{19{instr[31]}}, instr[31], instr[7],
                         instr[30:25], instr[11:8], 1'b0};
                         // imm[12|11|10:5|4:1|0] = instr[31|7|30:25|11:8|0]
    // U 型：高 20 位，低 12 位补 0（lui / auipc）
    wire [31:0] U_imm = {instr[31:12], 12'b0};
    // J 型：21 位有符号扩展（jal 的相对跳转，最低位固定为 0）
    wire [31:0] J_imm = {{12{instr[31]}}, instr[19:12], instr[20],
                         instr[30:21], 1'b0};
                         // imm[20|10:1|11|19:12] = instr[31|30:21|20|19:12]

    // ---------------- 按 opcode 统一选择 ----------------
    assign imm = (opcode == `OP_I_ARITH || opcode == `OP_LOAD || opcode == `OP_JALR) ? I_imm :
                 (opcode == `OP_STORE)                                    ? S_imm :
                 (opcode == `OP_BRANCH)                                   ? B_imm :
                 (opcode == `OP_LUI || opcode == `OP_AUIPC)               ? U_imm :
                 (opcode == `OP_JAL)                                      ? J_imm :
                                                                            32'b0;

endmodule
