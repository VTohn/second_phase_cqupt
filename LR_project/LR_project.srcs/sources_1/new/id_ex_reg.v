`timescale 1ns / 1ps

// ============================================================
// ID/EX 级间寄存器：把译码结果锁存到 EX 级；复位/冲刷时清控制信号（插气泡）。
// ============================================================

module id_ex_reg(
    input        clk, rst_n,
    input        flush,          // 分支跳转时冲刷：把控制信号清零插入 bubble
    input [31:0] id_pc,          
    input [31:0] id_rs1_data,
    input [31:0] id_rs2_data,
    input [31:0] id_imm,
    input [4:0]  id_rs1_addr,
    input [4:0]  id_rs2_addr,
    input [4:0]  id_rd,

    input        id_reg_write,
    input        id_alu_src,
    input        id_mem_write,
    input        id_mem_read,
    input        id_branch,

    input [2:0]  id_alu_op,
    input [2:0]  id_funct3,
    input [6:0]  id_funct7,

    output reg [31:0] ex_pc,
    output reg [31:0] ex_rs1_data,
    output reg [31:0] ex_rs2_data,
    output reg [31:0] ex_imm,
    output reg [4:0]  ex_rs1_addr,
    output reg [4:0]  ex_rs2_addr,
    output reg [4:0]  ex_rd,

    output reg        ex_reg_write,
    output reg        ex_alu_src,
    output reg        ex_mem_write,
    output reg        ex_mem_read,
    output reg        ex_branch,

    output reg [2:0]  ex_alu_op,
    output reg [2:0]  ex_funct3,
    output reg [6:0]  ex_funct7
    );

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            ex_pc <= 0;
            ex_rs1_data <= 0; ex_rs2_data <= 0; ex_imm <= 0; ex_rd <= 0;
            ex_rs1_addr <= 0; ex_rs2_addr <= 0;
            ex_reg_write <= 0; ex_alu_src <= 0; ex_mem_write <= 0; ex_mem_read <= 0; ex_branch <= 0;
            ex_alu_op <= 0; ex_funct3 <= 0; ex_funct7 <= 0;

        end else if (flush) begin
            // 跳转冲刷：变成不写寄存器、不访存的 气泡
            ex_pc <= 0;
            ex_rs1_data <= 0; ex_rs2_data <= 0; ex_imm <= 0; ex_rd <= 0;
            ex_rs1_addr <= 0; ex_rs2_addr <= 0;
            ex_reg_write <= 0; ex_alu_src <= 0; ex_mem_write <= 0; ex_mem_read <= 0; ex_branch <= 0;
            ex_alu_op <= 0; ex_funct3 <= 0; ex_funct7 <= 0;
        end else begin
            ex_pc <= id_pc;
            ex_rs1_data <= id_rs1_data; ex_rs2_data <= id_rs2_data;
            ex_imm <= id_imm; ex_rd <= id_rd;
            ex_rs1_addr <= id_rs1_addr; ex_rs2_addr <= id_rs2_addr;
            ex_reg_write <= id_reg_write; ex_alu_src <= id_alu_src;
            ex_mem_write <= id_mem_write; ex_mem_read <= id_mem_read; ex_branch <= id_branch;
            ex_alu_op <= id_alu_op; ex_funct3 <= id_funct3; ex_funct7 <= id_funct7;
        end
    end
endmodule
