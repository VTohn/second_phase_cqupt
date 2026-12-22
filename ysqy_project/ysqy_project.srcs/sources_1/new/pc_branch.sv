`timescale 1ns / 1ps
`include "./defines.vh"
import my_package::*;

module pc_branch (
    input decode_signal_t decode_signal_i,
    input dualwords pc_i,  // PC of the instruction being resolved
    input dualwords imm_i,  // Decoded, sign-extended byte offset
    input dualwords alu_result_i,  // rs1 + imm for JALR
    input signal zero_i,  // rs1 == rs2
    input signal cmp_i,  // rs1 < rs2, with signedness selected by decoder
    output signal pc_branch_flag_o,
    output dualwords pc_addr_o  // Valid only when pc_branch_o is asserted
);
    always_comb begin
        pc_branch_flag_o = `FALSE;
        pc_addr_o = `DATA_WIDTH_ZERO;

        if (decode_signal_i.pc_branch == `TRUE) begin

            case (decode_signal_i.jump_type)


                `JP_NOP: pc_branch_flag_o = `FALSE;
                `JP_BEQ: begin
                    pc_branch_flag_o = zero_i;  // BEQ
                    if (pc_branch_flag_o == `TRUE) pc_addr_o = pc_i + imm_i;  // B-jump
                end

                `JP_BNE: begin
                    pc_branch_flag_o = ~zero_i;  // BNE
                    if (pc_branch_flag_o == `TRUE) pc_addr_o = pc_i + imm_i;  // B-jump
                end

                `JP_BLT_BLTU: begin
                    pc_branch_flag_o = cmp_i;  // BLT, BLTU
                    if (pc_branch_flag_o == `TRUE) pc_addr_o = pc_i + imm_i;  // B-jump
                end

                `JP_BGE_BGEU: begin
                    pc_branch_flag_o = ~cmp_i;  // BGE, BGEU
                    if (pc_branch_flag_o == `TRUE) pc_addr_o = pc_i + imm_i;  // B-jump
                end

                `JP_J: begin
                    pc_branch_flag_o = `TRUE;
                    pc_addr_o = pc_i + imm_i;
                end

                `JP_JR: begin
                    pc_branch_flag_o = `TRUE;
                    pc_addr_o = {alu_result_i[31:1], 1'b0};
                end

                default: pc_branch_flag_o = `FALSE;

            endcase
        end
    end
endmodule
