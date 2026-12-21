`timescale 1ns / 1ps
`include "./defines.vh"
import my_package::*;
module regfiles (
    input rst,
    input clk,

    input signal          reg_write,     // 写使能
    input signal          rs1rs_pc,      // AUIPC指令要求rs1来自pc
    input signal          rs1_zero,      // LUI指令要求rs1地址为0
    input           [4:0] addr1_i,       // 寄存器地址信号
    input           [4:0] addr2_i,
    input           [4:0] write_addr_i,  // 写入寄存器的地址
    input dualwords       write_data_i,  // 需要写入的数据
    input dualwords       pc_data_i,     // 输入pc的数据

    output dualwords rs1_o,  // 被读出的寄存器数据
    output dualwords rs2_o
);
    dualwords registers[32];

    always_ff @(posedge clk) begin  // write registers
        registers[0] <= `DATA_WIDTH_ZERO;  // $0 should always be 0

        if (rst == `TRUE) begin
            for (int i = 0; i < 32; i = i + 1) registers[i] <= `DATA_WIDTH_ZERO;

        end else if (rst == `FALSE) begin

            if (reg_write == `TRUE) begin
                registers[write_addr_i] <= (write_addr_i == 0) ? `DATA_WIDTH_ZERO : write_data_i;

            end else if (reg_write == `FALSE) begin
                registers[write_addr_i] <= registers[write_addr_i];
            end

        end
    end

    always_comb begin  // read registers
        rs1_o = `DATA_WIDTH_ZERO;
        rs2_o = `DATA_WIDTH_ZERO;

        if (rst == `TRUE) begin
            rs1_o = `DATA_WIDTH_ZERO;
            rs2_o = `DATA_WIDTH_ZERO;

        end else if (rst == `FALSE) begin
            if (addr1_i == '0 && addr2_i != '0) begin
                rs1_o = `DATA_WIDTH_ZERO;
                rs2_o = registers[addr2_i];
            end else if (addr1_i != '0 && addr2_i == '0) begin
                rs1_o = registers[addr1_i];
                rs2_o = `DATA_WIDTH_ZERO;
            end else if (addr1_i == '0 && addr2_i == '0) begin
                rs1_o = `DATA_WIDTH_ZERO;
                rs2_o = `DATA_WIDTH_ZERO;
            end else if (addr1_i != '0 && addr2_i != '0) begin
                rs1_o = registers[addr1_i];
                rs2_o = registers[addr2_i];
            end else begin
                rs1_o = registers[addr1_i];
                rs2_o = registers[addr2_i];
            end

            // U-type instructions override the normal rs1 register read.
            if (rs1rs_pc == `TRUE) begin
                rs1_o = pc_data_i;
            end else if (rs1_zero == `TRUE) begin
                rs1_o = `DATA_WIDTH_ZERO;
            end

        end
    end

endmodule
