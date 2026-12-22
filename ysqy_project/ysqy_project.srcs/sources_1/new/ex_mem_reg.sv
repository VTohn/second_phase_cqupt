`timescale 1ns / 1ps
`include "./defines.vh"
import my_package::*;

//==================================================================================
//
// 在mem_data.sv中输出模块注释：上层模块应该由mem_to_reg来选择写回register的模块
// ex-mem级间寄存器将提供alu输出，top模块选择写回数据由此寄存器或是mem_data提供。
//
// stall信号由mem_data发出。上层模块应该异步检测此信号。
//
// 这里不应该有flush信号，因为跳转指令在ex阶段就已经完成了计算和验证。
// 同理，在mem_wb阶段不会有stall信号，因为访存已经完成。
//
//==================================================================================

// verilog_format: off
module ex_mem_reg (
    input  signal          clk,
    input  signal          rst,
    input  signal          stall,

    input  reg_addr        rd_addr_i,
    input  dualwords       alu_i,
    input  dualwords       rs2_i,
    input  decode_signal_t decode_signal_i,

    output dualwords       addr_o,           // addr_i是输入。由alu_i提供
    output dualwords       wdata,            // write_data由regfile提供，见mem_data的说明
    output reg_addr        rd_addr_o,
    //                     sl_done,       save/ load 结束的标志，从外部传给mem_data
    output decode_signal_t decode_signal_o
);
// verilog_format: on

    always_ff @(posedge clk) begin


        if (rst == `RST_ENABLE) begin
            addr_o          <= `DATA_WIDTH_ZERO;
            wdata           <= `DATA_WIDTH_ZERO;
            rd_addr_o       <= `DATA_WIDTH_ZERO;
            decode_signal_o <= `DATA_WIDTH_ZERO;

        end else if (rst == `RST_DISABLE) begin

            if (stall == `TRUE) begin
                addr_o          <= addr_o;
                wdata           <= wdata;
                decode_signal_o <= decode_signal_o;
                rd_addr_o       <= rd_addr_o;

            end else if (stall == `FALSE) begin
                addr_o          <= alu_i;
                wdata           <= rs2_i;
                decode_signal_o <= decode_signal_i;
                rd_addr_o       <= rd_addr_i;

            end

        end
    end

endmodule
