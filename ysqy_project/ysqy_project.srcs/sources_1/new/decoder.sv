`timescale 1ns / 1ps
`include "defines.vh"

module decoder (
    input [`DATA_WIDTH-1 : 0] inst_i,
    input rst,
    output logic [3 : 0] aluop,
    output logic alusc_imm,
    output logic mem_to_reg,
    output logic reg_write,
    output logic mem_read,
    output logic mem_write,
    output logic pc_branch,
    output logic sign_flag,
    output logic cmp_flag,
    output logic [`DATA_WIDTH -1 : 0] imm,
    output logic rs1_o,
    output logic rs2_o,
    output logic rd_o
);

    wire [6:0] opcode;
    assign opcode = inst_i[6:0];

    wire [4:0] rs1, rs2, rd;
    wire [2:0] funct3;
    assign rs1 = inst_i[19:15];
    assign rs2 = inst_i[24:20];
    assign rd = inst_i[11:7];
    assign funct3 = inst_i[14:12];

    // the decode of R_type
    wire [6:0] funct7;
    assign funct7 = inst_i[31:25];

    // the decode of I_type
    wire [`DATA_WIDTH -1 : 0] imm_i;
    assign imm_i = {{21{inst_i[31]}}, inst_i[30:20]};

    // the decode of S_type
    wire [`DATA_WIDTH -1 : 0] imm_s;
    assign imm_s = {{21{inst_i[31]}}, inst_i[30:25], inst_i[11:7]};

    // the decode of B_type
    wire [`DATA_WIDTH -1 : 0] imm_b;
    assign imm_b = {{20{inst_i[31]}}, inst_i[7], inst_i[30:25], inst_i[11:8], 1'b0};

    // the decode of U_type
    wire [`DATA_WIDTH -1 : 0] imm_u;
    assign imm_u = {inst_i[31:12], {12{1'b0}}};

    // the decode of J_type
    wire [`DATA_WIDTH -1 : 0] imm_j;
    assign imm_j = {
        {12{inst_i[31]}}, inst_i[19:12], inst_i[20], inst_i[30:25], inst_i[24:21], 1'b0
    };

    // verilog_format: off

    always_comb begin                   // TODO: COMPLETE THE **ALUOP** **SIGN_FLAG** **CMP_FLAG**
                                        // OR MAYBE I'LL ADD A NEW PACKAGE TO MANAGE THESE SHIT
        if (rst == 1) begin
            aluop       = `ALU_OP_PASS;
            alusc_imm   = `FALSE;
            mem_to_reg  = `FALSE;
            reg_write   = `FALSE; // reg_write means write back to the GLPs
            mem_read    = `FALSE;
            mem_write   = `FALSE;
            pc_branch   = `FALSE; // pc_branch means write back to the pc (but may not at WB)
            sign_flag   = `FALSE;
            cmp_flag    = `FALSE;   // the cmp flag is in opcode_common, it would be used to identify 
                                    // the use of the cmp result.
            imm         = `DATA_WIDTH_ZERO;
        end else if (rst != 1) begin
            case (opcode)

                `OP_COMMON_R: begin
                    if (funct3 == 3'b000 && funct7 == 7'b0000000) begin
                        aluop       = `ALU_OP_COUNT_ADD;
                        sign_flag   = `FALSE;
                        cmp_flag  = `FALSE;
                    end else if (funct3 == 3'b000 && funct7 == 7'b0100000) begin
                        aluop       = `ALU_OP_COUNT_SUB;
                        sign_flag   = `FALSE;
                        cmp_flag  = `FALSE;
                    end else if (funct3 == 3'b010 && funct7 == 7'b0000000) begin
                        aluop       = `ALU_OP_COUNT_SUB;
                        sign_flag   = `TRUE;
                        cmp_flag  = `FALSE;
                    end else if (funct3 == 3'b011 && funct7 == 7'b0000000) begin
                        aluop       = `ALU_OP_COUNT_SUB;
                        sign_flag   = `FALSE;
                        cmp_flag  = `FALSE;
                    end else if (funct3 == 3'b100 && funct7 == 7'b0000000) begin
                        aluop       = `ALU_OP_LOGIC_XOR;
                        sign_flag   = `FALSE;
                        cmp_flag  = `TRUE;
                    end else if (funct3 == 3'b110 && funct7 == 7'b0000000) begin
                        aluop       = `ALU_OP_LOGIC_OR;
                        sign_flag   = `FALSE;
                        cmp_flag  = `TRUE;
                    end else if (funct3 == 3'b111 && funct7 == 7'b0000000) begin
                        aluop       = `ALU_OP_LOGIC_AND;
                        sign_flag   = `FALSE;
                        cmp_flag  = `TRUE;
                    end else begin
                        aluop       = `ALU_OP_ERROR;
                        sign_flag   = `FALSE;
                        cmp_flag  = `FALSE;
                    end
                    alusc_imm   = `FALSE;
                    mem_to_reg  = `FALSE;
                    reg_write   = `TRUE;
                    mem_read    = `FALSE;
                    mem_write   = `FALSE;
                    pc_branch   = `FALSE;
                    imm         = `DATA_WIDTH_ZERO;
                end

                `OP_COMMON_I: begin
                    if (funct3 == 3'b000) begin
                        aluop = `ALU_OP_COUNT_ADD;
                        sign_flag = `FALSE;
                        cmp_flag  = `FALSE;
                    end else if (funct3 == 3'b010) begin
                        aluop = `ALU_OP_COUNT_SUB;
                        sign_flag = `TRUE;
                        cmp_flag  = `FALSE;
                    end else if (funct3 == 3'b011) begin
                        aluop = `ALU_OP_COUNT_SUB;
                        sign_flag = `FALSE;
                        cmp_flag = `FALSE;
                    end else if (funct3 == 3'b100) begin
                        aluop = `ALU_OP_LOGIC_XOR;
                        sign_flag = `FALSE;
                        cmp_flag = `FALSE;
                    end

                    alusc_imm   = `TRUE;
                    mem_to_reg  = `FALSE;
                    reg_write   = `TRUE;
                    mem_read    = `FALSE;
                    mem_write   = `FALSE;
                    pc_branch   = `FALSE;
                    imm         = imm_i;
                end

                `OP_SHAMT_R: begin
                    if (funct3 == 3'b001 && inst_i[31:25] == 7'b0000000)        aluop = `ALU_OP_SHAMT_LL;
                    else if (funct3 == 3'b101 && inst_i[31:25] == 7'b0000000)   aluop = `ALU_OP_SHAMT_LR;
                    else if (funct3 == 3'b101 && inst_i[31:25] == 7'b0100000)   aluop = `ALU_OP_SHAMT_CR;
                    else                                                        aluop = `ALU_OP_ERROR;
                    alusc_imm   = `FALSE;
                    mem_to_reg  = `FALSE;
                    reg_write   = `TRUE;
                    mem_read    = `FALSE;
                    mem_write   = `FALSE;
                    pc_branch   = `FALSE;
                    imm         = `DATA_WIDTH_ZERO;
                end

                `OP_SHAMT_I: begin
                    if (funct3 == 3'b001 && inst_i[31:25] == 7'b0000000)        aluop = `ALU_OP_SHAMT_LL;
                    else if (funct3 == 3'b101 && inst_i[31:25] == 7'b0000000)   aluop = `ALU_OP_SHAMT_LR;
                    else if (funct3 == 3'b101 && inst_i[31:25] == 7'b0100000)   aluop = `ALU_OP_SHAMT_CR;
                    else                                                        aluop = `ALU_OP_ERROR;
                    alusc_imm   = `TRUE;
                    mem_to_reg  = `FALSE;
                    reg_write   = `TRUE;
                    mem_read    = `FALSE;
                    mem_write   = `FALSE;
                    pc_branch   = `FALSE;
                    imm         = imm_i;
                end

                `OP_LUI_U: begin
                    aluop       = `ALU_OP_PASS;
                    alusc_imm   = `TRUE;
                    mem_to_reg  = `FALSE;
                    reg_write   = `TRUE;
                    mem_read    = `FALSE;
                    mem_write   = `FALSE;
                    pc_branch   = `FALSE;
                    imm         = imm_u;
                end

                `OP_AUIPC_U: begin
                    aluop       = `ALU_OP_PASS;
                    alusc_imm   = `FALSE;
                    mem_to_reg  = `FALSE;
                    reg_write   = `TRUE;
                    mem_read    = `FALSE;
                    mem_write   = `FALSE;
                    pc_branch   = `FALSE;
                    imm         = imm_u;
                end

                `OP_LOAD_I: begin
                    aluop       = `ALU_OP_COUNT_ADD;
                    alusc_imm   = `TRUE;
                    mem_to_reg  = `FALSE;
                    reg_write   = `FALSE;
                    mem_read    = `TRUE;
                    mem_write   = `FALSE;
                    pc_branch   = `FALSE;
                    imm         = imm_i;
                end

                `OP_SAVE_S: begin
                    aluop       = `ALU_OP_COUNT_ADD;
                    alusc_imm   = `TRUE;
                    mem_to_reg  = `FALSE;
                    reg_write   = `FALSE;
                    mem_read    = `FALSE;
                    mem_write   = `TRUE;
                    pc_branch   = `FALSE;
                    imm         = imm_s;
                end

                `OP_BRCH_B: begin
                    aluop       = `ALU_OP_COUNT_SUB;
                    alusc_imm   = `FALSE;
                    mem_to_reg  = `FALSE;
                    reg_write   = `FALSE; // reg_write means write back to the GLPs
                    mem_read    = `FALSE;
                    mem_write   = `FALSE;
                    pc_branch   = `TRUE; // pc_branch means write back to the pc (but may not at WB)
                    imm         = imm_b;
                end

                `OP_JAL_J: begin
                    aluop       = `ALU_OP_PASS;
                    alusc_imm   = `FALSE;
                    mem_to_reg  = `FALSE;
                    reg_write   = `FALSE; // reg_write means write back to the GLPs
                    mem_read    = `FALSE;
                    mem_write   = `FALSE;
                    pc_branch   = `TRUE; // pc_branch means write back to the pc (but may not at WB)
                    imm         = imm_j;
                end

                `OP_JALR_I: begin
                    aluop       = `ALU_OP_PASS;
                    alusc_imm   = `FALSE;
                    mem_to_reg  = `FALSE;
                    reg_write   = `FALSE; // reg_write means write back to the GLPs
                    mem_read    = `FALSE;
                    mem_write   = `FALSE;
                    pc_branch   = `TRUE; // pc_branch means write back to the pc (but may not at WB)
                    imm         = imm_i;
                end

                default: begin
                    aluop       = `ALU_OP_ERROR;
                    alusc_imm   = `FALSE;
                    mem_to_reg  = `FALSE;
                    reg_write   = `FALSE; // reg_write means write back to the GLPs
                    mem_read    = `FALSE;
                    mem_write   = `FALSE;
                    pc_branch   = `FALSE; // pc_branch means write back to the pc(but may not at WB)
                    imm         = `DATA_WIDTH_ZERO;
                end
            endcase
        end else begin
            aluop       = `ALU_OP_ERROR;
            alusc_imm   = `FALSE;
            mem_to_reg  = `FALSE;
            reg_write   = `FALSE; // reg_write means write back to the GLPs
            mem_read    = `FALSE;
            mem_write   = `FALSE;
            pc_branch   = `FALSE; // pc_branch means write back to the pc (but may not at WB)
            imm         = `DATA_WIDTH_ZERO;
        end
    end
// verilog_format: on

endmodule
