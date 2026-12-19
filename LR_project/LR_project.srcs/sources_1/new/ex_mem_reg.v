`timescale 1ns / 1ps

// ============================================================
// EX/MEM 级间寄存器：锁存 ALU 结果、存数数据与控制信号。
// ============================================================
module ex_mem_reg(
    input wire        clk,
    input wire        rst_n,

    input wire [31:0] ex_alu_out,
    input wire [31:0] ex_rs2_data,
    input wire [4:0]  ex_rd,

    input wire        ex_reg_write,
    input wire        ex_mem_write,
    input wire        ex_mem_read,

    output reg [31:0] mem_alu_out,
    output reg [31:0] mem_rs2_data,
    output reg [4:0]  mem_rd,

    output reg        mem_reg_write,
    output reg        mem_mem_write,
    output reg        mem_mem_read
    );

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            mem_alu_out <= 0;
            mem_rs2_data <= 0;
            mem_rd <= 0;
            mem_reg_write <= 0;
            mem_mem_write <= 0;
            mem_mem_read <= 0;
        end else begin
            mem_alu_out <= ex_alu_out;
            mem_rs2_data <= ex_rs2_data;
            mem_rd <= ex_rd;
            mem_reg_write <= ex_reg_write;
            mem_mem_write <= ex_mem_write;
            mem_mem_read <= ex_mem_read;
        end
    end
endmodule
