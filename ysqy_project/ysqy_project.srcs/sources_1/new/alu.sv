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
    output signal_t alu_sig_t_O // 用作分支，被pc_branch消费，不会被传输到级间寄存器
);

    //==================================================================
    // 接口契约 / interface contract *Deepseek 核查发现*
    //-----------------------------------------------------------
    // cmp_flag_I 由 decoder 置位，只有 SLT/SLTU/SLTI/SLTIU 会拉高：
    //     cmp_flag_I = 1 : alu_O 是比较结果 0/1
    //     cmp_flag_I = 0 : alu_O 是运算结果（加减/逻辑/移位）
    //
    // 分支比较**不读** alu_O，只从 alu_sig_t_O 取。
    // 比较位只对 ALU_OP_COUNT_SUB 有效，其余 op 恒为 0：
    //     alu_sig_t_O.cmp  = rs1 < rs2   （有/无符号由 sign_flag_I 决定）
    //     alu_sig_t_O.zero = (rs1 - rs2) == 0
    //
    // 分支单元的使用方式：
    //     BLT  = cmp      BGE  = ~cmp
    //     BLTU = cmp      BGEU = ~cmp   （此时 sign_flag_I 由 decoder 置 0）
    //     BEQ  = zero     BNE  = ~zero
    //
    //     ！！对于分支跳转条件是否成立的判断应该由pc_branch来判断！！
    //     ！！  pc_branch 应判断所有的PC跳转是否成立             ！！
    //     
    //
    //===================================================================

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
            2'b00:   alu_O = alu_res.res_count;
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
