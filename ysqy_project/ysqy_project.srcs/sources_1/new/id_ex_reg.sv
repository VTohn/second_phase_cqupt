`timescale 1ns / 1ps
`include "./defines.vh"
import my_package::*;

// 级间寄存器将寄存器地址给了alu之后，alu去异步读regfile。
// *五级流水线中的WB环节仅限于同步写入regfile*

module id_ex_reg (
    input  signal                clk,
    input  signal                rst,
    input  signal                flush,
    input  signal                stall,
    input  logic           [3:0] aluop_i,
    input  dualwords             imm_i,
    input  logic           [4:0] rs1_i,
    input  logic           [4:0] rs2_i,
    input  logic           [4:0] rd_i,
    input  decode_signal_t       decode_sig_t_i,
    output logic           [3:0] aluop_o,
    output dualwords             imm_o,
    output logic           [4:0] rs1_o,
    output logic           [4:0] rs2_o,
    output logic           [4:0] rd_o,
    output decode_signal_t       decode_sig_t_o
);

    always_ff @(posedge clk) begin
        aluop_o        <= aluop_i;
        imm_o          <= imm_i;
        rs1_o          <= rs1_i;
        rs2_o          <= rs2_i;
        rd_o           <= rd_i;
        decode_sig_t_o <= decode_sig_t_i;
        if (rst == `RST_ENABLE) begin
            aluop_o        <= `DATA_WIDTH_ZERO;
            imm_o          <= `DATA_WIDTH_ZERO;
            rs1_o          <= `DATA_WIDTH_ZERO;
            rs2_o          <= `DATA_WIDTH_ZERO;
            rd_o           <= `DATA_WIDTH_ZERO;
            decode_sig_t_o <= `DATA_WIDTH_ZERO;
        end else if (rst == `RST_DISABLE) begin

            case (flush)
                `TRUE: begin
                    aluop_o        <= `DATA_WIDTH_ZERO;
                    imm_o          <= `DATA_WIDTH_ZERO;
                    rs1_o          <= `DATA_WIDTH_ZERO;
                    rs2_o          <= `DATA_WIDTH_ZERO;
                    rd_o           <= `DATA_WIDTH_ZERO;
                    decode_sig_t_o <= `DATA_WIDTH_ZERO;
                end

                `FALSE: begin
                    if (stall == `TRUE) begin
                        aluop_o        <= aluop_o;
                        imm_o          <= imm_o;
                        rs1_o          <= rs1_o;
                        rs2_o          <= rs2_o;
                        rd_o           <= rd_o;
                        decode_sig_t_o <= decode_sig_t_o;
                    end else if (stall == `FALSE) begin
                        aluop_o        <= aluop_i;
                        imm_o          <= imm_i;
                        rs1_o          <= rs1_i;
                        rs2_o          <= rs2_i;
                        rd_o           <= rd_i;
                        decode_sig_t_o <= decode_sig_t_i;
                    end
                end
                default: ;
            endcase
        end

    end
endmodule
