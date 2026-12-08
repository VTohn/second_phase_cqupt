`timescale 1ns / 1ps
import my_package::*;
`include "./defines.vh"
module alu (
    input [3:0] aluop_I,
    input signal sign_flag_I,
    input signal cpm_flag_I,  // TODO: THIS WONT BE USED, SO IT WILL BE DELETE SOMEDAY
                              // TODO: **NO** IT SHOULD NOT BE DELETED. IF CPM HAPPENS,
                              // THE RESULT IS THE 32BITS CPM (LOGIC) RESULT.
                              // I SHOULD SPECIFY THE LOGIC.
    input signal alurs_imm_I,
    input dualwords rs1_I,
    input dualwords rs2_I,
    input dualwords imm_I,
    output dualwords alu_O,
    output signal_t alu_sig_t_O
);

    dualwords rs1, rs2;  // 定义源操作数
    assign rs1 = rs1_I;

    result_t alu_res;
    signal_t alu_sig;
    //=======================================================
    //rs2 的选择
    //=======================================================
    always_comb begin
        if (alurs_imm_I == `TRUE) begin
            rs2 = imm_I;
        end else if (alurs_imm_I == `FALSE) begin
            rs2 = rs2_I;
        end else begin
            rs2 = rs2_I;
        end
    end

    //=======================================================
    //alu 操作
    //=======================================================
    always_comb begin
        alu_res = '0;
        alu_sig = '0;
        case (aluop_I)
            `ALU_OP_COUNT_ADD: begin
                alu_res.res_count = rs1 + rs2;
            end

            `ALU_OP_COUNT_SUB: begin  // rs1 < rs2 -> cmp = 1;
                if (sign_flag_I == `TRUE) begin
                    alu_res.res_count = rs1 + (~rs2 + 1'b1);
                    alu_sig.cmp       = ($signed(rs1) < $signed(rs2));
                    alu_sig.zero      = (alu_res.res_count == '0);
                end else if (sign_flag_I == `FALSE) begin
                    alu_res.res_count = $unsigned(rs1) - $unsigned(rs2);
                    alu_sig.cmp       = ($unsigned(rs1) < $unsigned(rs2));
                    alu_sig.zero      = (alu_res.res_count == '0);
                end
                if (cpm_flag_I == `TRUE) begin
                    alu_res.res_count = {31'b0, alu_sig.cmp};
                end
            end

            `ALU_OP_LOGIC_AND: begin
                alu_res.res_logic = rs1 & rs2;
            end
            `ALU_OP_LOGIC_OR: begin
                alu_res.res_logic = rs1 | rs2;
            end
            `ALU_OP_LOGIC_XOR: begin
                alu_res.res_logic = rs1 ^ rs2;
            end

            `ALU_OP_SHAMT_CR: begin  // $signed + >>> is signed shamt
                alu_res.res_shamt = $unsigned($signed(rs1) >>> rs2[4:0]);
            end
            `ALU_OP_SHAMT_LR: begin
                alu_res.res_shamt = rs1 >> rs2[4:0];
            end
            `ALU_OP_SHAMT_LL: begin
                alu_res.res_shamt = rs1 << rs2[4:0];
            end

            `ALU_OP_ERROR: begin
                alu_sig.error = `TRUE;
            end
            `ALU_OP_PASS: begin
                alu_sig.pass = `TRUE;
            end
            default: begin
                alu_sig = '0;
                alu_res = '0;
            end
        endcase
    end

    //============================================================
    //alu sel
    //============================================================
    always_comb begin
        case (aluop_I[3:2])
            2'b11:   alu_O = alu_res.res_logic;
            2'b00: begin
                if (cpm_flag_I == `TRUE) begin
                    alu_O = {32{alu_sig.cmp}};
                end else if (cpm_flag_I == `FALSE) begin
                    alu_O = alu_res.res_count;
                end else alu_O = `DATA_WIDTH_ZERO;
            end
            2'b10:   alu_O = alu_res.res_shamt;
            2'b01:   alu_O = `DATA_WIDTH_ZERO;
            default: alu_O = `DATA_WIDTH_ZERO;
        endcase
    end

    //===========================================================
    //alu output assignment
    //===========================================================
    assign alu_sig_t_O = alu_sig;
endmodule
