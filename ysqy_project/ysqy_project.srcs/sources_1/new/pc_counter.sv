`timescale 1ns / 1ps
`include "defines.vh"

module pc_counter (
    input [`DATA_WIDTH-1 : 0] pc_jump_i,
    input pc_jump_sign_i,
    input stall_flag_i,
    input clk,
    input rst,
    output logic [`DATA_WIDTH-1 : 0] pc_output
);
    always_ff @(posedge clk or posedge rst) begin
        if (rst == `RST_ENABLE) begin
            pc_output <= `DATA_WIDTH_ZERO;

        end else
            case (stall_flag_i)
                `FALSE: begin
                    if (pc_jump_sign_i == `TRUE) begin
                        pc_output <= pc_jump_i + 32'h00000004;
                    end else if (pc_jump_sign_i == `FALSE) begin
                        pc_output <= pc_output + 32'h00000004;
                    end
                end

                `TRUE: pc_output <= pc_output;

                default: pc_output <= pc_output;
            endcase
    end
endmodule
