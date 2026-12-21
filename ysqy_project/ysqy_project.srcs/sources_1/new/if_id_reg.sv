`timescale 1ns / 1ps
`include "./defines.vh"
import my_package::*;

//============================================================================
//
// 如果完成预测器，在IF阶段将产生预测结果，接下来的指令都是预测结果。如果
// not-taken，应该冲刷，重置PC至 跳转指令 后一条。
//      
//      flush 不会冲刷PC (废话)。flush的行为是将流水线寄存器(FF)的输出全部赋值0,
// 在级间的传播和route延迟后将整个级信号归零。
//
//=============================================================================

module if_id_reg (
    input signal clk,
    input signal rst,
    input signal flush,
    input signal stall,

    input dualwords inst_data_i,
    input dualwords inst_addr_i,

    output dualwords inst_data_o,
    output dualwords inst_addr_o
);

    always_ff @(posedge clk) begin

        inst_data_o <= inst_data_i;
        inst_addr_o <= inst_addr_i;

        if (rst == `RST_ENABLE) begin
            inst_data_o <= `DATA_WIDTH_ZERO;
            inst_addr_o <= `DATA_WIDTH_ZERO;

        end else if (rst == `RST_DISABLE) begin

            case (flush)

                `TRUE: begin
                    inst_data_o <= `DATA_WIDTH_ZERO;
                    inst_addr_o <= `DATA_WIDTH_ZERO;
                end

                `FALSE: begin
                    if (stall == `TRUE) begin
                        inst_data_o <= inst_data_o;
                        inst_addr_o <= inst_addr_o;
                    end else if (stall == `FALSE) begin
                        inst_data_o <= inst_data_i;
                        inst_addr_o <= inst_addr_i;
                    end
                end

                default: inst_data_o <= `DATA_WIDTH_ZERO;
            endcase

        end
    end

endmodule
