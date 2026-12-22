`timescale 1ns / 1ps
`include "./defines.vh"
import my_package::*;

// 级间寄存器将寄存器地址给了alu之后，alu去异步读regfile。
// *五级流水线中的WB环节仅限于同步写入regfile*
// 
// rs1和rs2输入应该会在id_ex_reg之前被前递单元异步赋值。

// verilog_format: off
module id_ex_reg (
    input signal clk,
    input signal rst,
    input signal flush,
    input signal stall,

    input logic           [3:0] aluop_i,
    input dualwords             imm_i,
    input dualwords             rs1_i,
    input dualwords             rs2_i,
    input dualwords             pc_i,
    input reg_addr              rd_i,
    input decode_signal_t       decode_sig_t_i,

    output logic           [3:0] aluop_o,
    output dualwords             imm_o,
    output dualwords             rs1_o,
    output dualwords             rs2_o,
    output dualwords             pc_o,
    output reg_addr              rd_o,
    output decode_signal_t       decode_sig_t_o
);
// verilog_format: on

    always_ff @(posedge clk) begin
        aluop_o        <= aluop_i;
        imm_o          <= imm_i;
        rs1_o          <= rs1_i;
        rs2_o          <= rs2_i;
        pc_o           <= pc_i;
        rd_o           <= rd_i;
        decode_sig_t_o <= decode_sig_t_i;
        if (rst == `RST_ENABLE) begin
            aluop_o        <= `DATA_WIDTH_ZERO;
            imm_o          <= `DATA_WIDTH_ZERO;
            rs1_o          <= `DATA_WIDTH_ZERO;
            rs2_o          <= `DATA_WIDTH_ZERO;
            rd_o           <= `DATA_WIDTH_ZERO;
            pc_o           <= `DATA_WIDTH_ZERO;
            decode_sig_t_o <= `DATA_WIDTH_ZERO;
        end else if (rst == `RST_DISABLE) begin

            case (flush)
                `TRUE: begin
                    aluop_o        <= `DATA_WIDTH_ZERO;
                    imm_o          <= `DATA_WIDTH_ZERO;
                    rs1_o          <= `DATA_WIDTH_ZERO;
                    rs2_o          <= `DATA_WIDTH_ZERO;
                    rd_o           <= `DATA_WIDTH_ZERO;
                    pc_o           <= `DATA_WIDTH_ZERO;
                    decode_sig_t_o <= `DATA_WIDTH_ZERO;
                end

                `FALSE: begin
                    if (stall == `TRUE) begin
                        aluop_o        <= aluop_o;
                        imm_o          <= imm_o;
                        rs1_o          <= rs1_o;
                        rs2_o          <= rs2_o;
                        rd_o           <= rd_o;
                        pc_o           <= pc_o;
                        decode_sig_t_o <= decode_sig_t_o;
                    end else if (stall == `FALSE) begin
                        aluop_o        <= aluop_i;
                        imm_o          <= imm_i;
                        rs1_o          <= rs1_i;
                        rs2_o          <= rs2_i;
                        pc_o           <= pc_i;
                        rd_o           <= rd_i;
                        decode_sig_t_o <= decode_sig_t_i;
                    end
                end
                default: ;
            endcase
        end

    end
endmodule
