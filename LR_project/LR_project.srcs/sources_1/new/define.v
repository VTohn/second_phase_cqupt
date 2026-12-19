`timescale 1ns / 1ps

// ============================================================
// define.v —— 全局常量集中定义
// 把散落在各模块里的 opcode / ALU 编码 集中命名
// ============================================================

// ---------------- opcode（7 位）----------------
`define OP_R         7'b0110011   // R 型：add/sub/and/or/slt.../sll/srl/sra
`define OP_I_ARITH   7'b0010011   // I 型运算：addi/slti/.../slli...
`define OP_LOAD      7'b0000011   // I 型加载：lw
`define OP_STORE     7'b0100011   // S 型存储：sw
`define OP_BRANCH    7'b1100011   // B 型分支：beq
`define OP_LUI       7'b0110111   // U 型：lui   （预留）
`define OP_AUIPC     7'b0010111   // U 型：auipc （预留）
`define OP_JAL       7'b1101111   // J 型：jal   （预留）
`define OP_JALR      7'b1100111   // I 型：jalr  （预留）

// ---------------- alu_op（3 位，decoder 与 alu 之间的接口编码）----------------
`define addr_type     3'b000   // 加法：lw/sw 地址、分支目标计算
`define B_type       3'b001   // 减法：beq 比较（产生 zero）
`define R_type       3'b010   // R 型：由 funct3/funct7 细分
`define I_type       3'b011   // I 型运算：由 funct3 细分
`define U_type       3'b100   // U 型运算：（预留）
`define J_type       3'b101   // J 型运算：（预留）
`define ILL_type     3'b111   // 非法指令 / NOP
