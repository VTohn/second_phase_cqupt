`timescale 1ns / 1ps
`include "./defines.vh"
import my_package::*;
module regfiles (
    input [4:0] addr1_i,
    input [4:0] addr2_i,
    input dualwords write_data_i,
    input [4:0] write_addr_i,
    input signal reg_write,
    input signal rs1rs_pc,
    input signal rs1_zero,
    input dualwords pc_data_i,
    input rst,
    input clk,
    output dualwords rs1_o,
    output dualwords rs2_o
);
    dualwords registers[32];

    always_ff @(posedge clk) begin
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

    always_comb begin  // read out of the registers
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
