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
//==================================================================================

module ex_mem_reg (
    input  signal          clk,
    input  signal          rst,
    input  signal          flush,
    input  signal          stall,
    input  dualwords       alu_i,
    input  dualwords       rs2_i,
    input  decode_signal_t decode_signal_i,
    output dualwords       addr_o,           // addr_i是输入。由alu_i提供
    output dualwords       wdata,            // write_data由regfile提供，见mem_data的说明
    output signal          mem_read_o,       // 访问内存信号
    output signal          mem_write_o,      // 存储数据信号
    //                      sl_done,       save/ load 结束的标志，从外部传给mem_data
    output mem_lenth       mem_lenth_o,      // 访存的字长
    output signal          load_signed       // 是否是有符号字节/半字加载
);

    always_ff @(posedge clk) begin


        if (rst == `RST_ENABLE) begin
            addr_o      <= `DATA_WIDTH_ZERO;
            wdata       <= `DATA_WIDTH_ZERO;
            mem_read_o  <= `DATA_WIDTH_ZERO;
            mem_write_o <= `DATA_WIDTH_ZERO;
            mem_lenth_o <= `DATA_WIDTH_ZERO;
            load_signed <= `DATA_WIDTH_ZERO;

        end else if (rst == `RST_DISABLE) begin

            case (flush)

                `TRUE: begin
                    addr_o      <= `DATA_WIDTH_ZERO;
                    wdata       <= `DATA_WIDTH_ZERO;
                    mem_read_o  <= `DATA_WIDTH_ZERO;
                    mem_write_o <= `DATA_WIDTH_ZERO;
                    mem_lenth_o <= `DATA_WIDTH_ZERO;
                    load_signed <= `DATA_WIDTH_ZERO;
                end
                `FALSE: begin
                    if (stall == `TRUE) begin
                        addr_o      <= addr_o;
                        wdata       <= wdata;
                        mem_read_o  <= mem_read_o;
                        mem_write_o <= mem_write_o;
                        mem_lenth_o <= mem_lenth_o;
                        load_signed <= load_signed;

                    end else if (stall == `FALSE) begin
                        addr_o      <= alu_i;
                        wdata       <= rs2_i;
                        mem_read_o  <= decode_signal_i.mem_read;
                        mem_write_o <= decode_signal_i.mem_write;
                        mem_lenth_o <= decode_signal_i.mem_l;
                        load_signed <= decode_signal_i.load_signed;
                    end
                end

                default: ;
            endcase

        end
    end

endmodule
