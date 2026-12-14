`timescale 1ns / 1ps
`include "./defines.vh"
import my_package::*;

module pc_branch (
    input  signal          decoder_pc_branch,
    input  logic     [6:0] opcode_i,
    input  logic     [2:0] funct3_i,
    input  dualwords       pc_i,               // PC of the instruction being resolved
    input  dualwords       imm_i,              // Decoded, sign-extended byte offset
    input  dualwords       alu_result_i,       // rs1 + imm for JALR
    input  signal          zero_i,             // rs1 == rs2
    input  signal          cmp_i,              // rs1 < rs2, with signedness selected by decoder
    output signal          pc_branch_o,
    output dualwords       pc_addr_o           // Valid only when pc_branch_o is asserted
);
    always_comb begin
        pc_branch_o = `FALSE;
        pc_addr_o   = `DATA_WIDTH_ZERO;

        if (decoder_pc_branch == `TRUE) begin
            case (opcode_i)
                `OP_BRCH_B: begin
                    case (funct3_i)
                        3'b000:         pc_branch_o = zero_i;  // BEQ
                        3'b001:         pc_branch_o = ~zero_i;  // BNE
                        3'b100, 3'b110: pc_branch_o = cmp_i;  // BLT, BLTU
                        3'b101, 3'b111: pc_branch_o = ~cmp_i;  // BGE, BGEU
                        default:        pc_branch_o = `FALSE;
                    endcase
                    if (pc_branch_o == `TRUE) pc_addr_o = pc_i + imm_i;
                end
                `OP_JAL_J: begin
                    pc_branch_o = `TRUE;
                    pc_addr_o   = pc_i + imm_i;
                end
                `OP_JALR_I: begin
                    if (funct3_i == 3'b000) begin
                        pc_branch_o = `TRUE;
                        pc_addr_o   = {alu_result_i[31:1], 1'b0};
                    end
                end
                default: begin
                end
            endcase
        end
    end
endmodule
