import my_package::*;
`include "./defines.vh"
module alu (
    input [3:0] aluop_I,
    input signal sign_flag_I,
    input signal cpm_flag_I,
    input signal alurs_imm_I,
    input dualwords rs1_I,
    input dualwords rs2_I,
    input dualwords imm_I,
    output signal cpm_flag_O,  // 1 for rs1<=rs2 ; 0 for rs1>rs2
    output signal cpm_zero_flag_O,
    output dualwords result_O
);

    dualwords rs1, rs2;
    assign rs1 = rs1_I;

    typedef struct packed {
        dualwords res_logic;
        dualwords res_shamt;
        dualwords res_count;
    } result_t;
    result_t op_res;

    typedef struct packed {
        signal cmp;
        signal zero;
    } signal_t;
    signal_t op_sig;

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
        op_res = '0;
        op_sig = '0;
        case (aluop_I)
            `ALU_OP_COUNT_ADD: begin
                op_res.res_count = rs1 + rs2;
            end

            `ALU_OP_COUNT_SUB: begin
                if (sign_flag_I == `TRUE) begin
                    op_res.res_count = rs1 + (~rs2 + 1'b1);
                    op_sig.cmp       = op_res.res_count[`DATA_WIDTH];
                    op_sig.zero      = (op_res.res_count == '0);
                end else if (sign_flag_I == `FALSE) begin
                    op_res.res_count = $unsigned(rs1) - $unsigned(rs2);
                    op_sig.cmp       = op_res.res_count[`DATA_WIDTH];
                    op_sig.zero      = (op_res.res_count == '0);
                end
            end


            default: ;
        endcase
    end
endmodule
