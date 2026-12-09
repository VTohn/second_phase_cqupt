`timescale 1ns / 1ps

module id_ex_reg(
    input clk, rst_n, flush,
    input [31:0] id_pc,
    input [31:0] id_rs1_data, id_rs2_data, id_imm,
    input [4:0] id_rs1_addr, id_rs2_addr, id_rd,
    input id_reg_write, id_alu_src, id_mem_write, id_mem_read, id_branch,
    input [1:0] id_alu_op,
    input [2:0] id_funct3,
    input [6:0] id_funct7,
    output reg [31:0] ex_pc,
    output reg [31:0] ex_rs1_data, ex_rs2_data, ex_imm,
    output reg [4:0] ex_rs1_addr, ex_rs2_addr, ex_rd,
    output reg ex_reg_write, ex_alu_src, ex_mem_write, ex_mem_read, ex_branch,
    output reg [1:0] ex_alu_op,
    output reg [2:0] ex_funct3,
    output reg [6:0] ex_funct7
    );
    
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            ex_pc <= 0;
            ex_rs1_data <= 0; ex_rs2_data <= 0; ex_imm <= 0; ex_rd <= 0;
            ex_rs1_addr <= 0; ex_rs2_addr <= 0;
            ex_reg_write <= 0; ex_alu_src <= 0; ex_mem_write <= 0; ex_mem_read <= 0; ex_branch <= 0;
            ex_alu_op <= 0; ex_funct3 <= 0; ex_funct7 <= 0;
        end else if (flush) begin
            // 冲刷：清空控制信号，避免误写寄存器或访问存储器
            //分支跳转时把刚译码的指令废掉
            ex_pc <= 0;
            ex_rs1_data <= 0; ex_rs2_data <= 0; ex_imm <= 0; ex_rd <= 0;
            ex_rs1_addr <= 0; ex_rs2_addr <= 0;
            ex_reg_write <= 0; ex_alu_src <= 0; ex_mem_write <= 0; ex_mem_read <= 0; ex_branch <= 0;
            ex_alu_op <= 0; ex_funct3 <= 0; ex_funct7 <= 0;
        end else begin
            ex_pc <= id_pc;
            ex_rs1_data <= id_rs1_data; ex_rs2_data <= id_rs2_data; ex_imm <= id_imm; ex_rd <= id_rd;
            ex_rs1_addr <= id_rs1_addr; ex_rs2_addr <= id_rs2_addr;
            ex_reg_write <= id_reg_write; ex_alu_src <= id_alu_src; ex_mem_write <= id_mem_write; ex_mem_read <= id_mem_read; ex_branch <= id_branch;
            ex_alu_op <= id_alu_op; ex_funct3 <= id_funct3; ex_funct7 <= id_funct7;
        end
    end
endmodule