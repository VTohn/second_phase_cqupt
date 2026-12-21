`timescale 1ns / 1ps
`include "./defines.vh"
// ============================================================================
// 这里有一个问题： 如果是U型指令，AUIPC是rd = pc + (imm20 << 12)
//                  即：加法或者移位必须在decode阶段被解决
//                  因为LUI是rd = imm20 << 12，所以我选择让移位在此时被解决 
//              add:傻逼吧万冬，这个在生成立刻数的时候就已经修好了
//      最终行为：如果是U型指令，输出为U型指令的信号。ALUOP为COUNT_ADD，
//                alurs_imm有效。输出的imm_O为"imm20 << 12"。
//                ALU 将imm_O作为imm输入，输出的信号里有rs1sr_pc。
//                如果是LUI，rs1 应为x0, 如果是AUIPC， rs1 应为pc。
//                ！！：所有对于rs的操作都在regfile中完成
//
//  在五级流水线设计中，将regfile读数据提前到ID阶段。实际上可以不改动此文件的
//  接口，只在顶层连线中把regfile的rs1、rs2输出连接到id-ex流水线寄存器输入口。
//  如果有前递的话只需要在触发沿来临前将数据前递到对应的输入口上。
// ==============================================================================
module decoder (
    input  my_package::dualwords             inst_I,
    input  my_package::signal                rst,
    output logic                       [3:0] aluop_O,
    output my_package::dualwords             imm_O,
    output logic                       [4:0] rs1_O,          // this is the address of the GPR
    output logic                       [4:0] rs2_O,
    output logic                       [4:0] rd_O,
    output my_package::decode_signal_t       decode_sig_t_O  // the combitation of the signals.
);
    // verilog_format: off
    logic [6:0] opcode, funct7;
    logic [2:0] funct3;
    my_package::dualwords imm_i, imm_s, imm_b, imm_u, imm_j, shamt;
    my_package::decode_signal_t decode_sig;

    //===========================================================
    //instruction fields
    //===========================================================
    assign opcode = inst_I[6:0];
    assign funct3 = inst_I[14:12];
    assign funct7 = inst_I[31:25];

    //===========================================================
    //immediate extension
    //===========================================================
    assign imm_i = {{20{inst_I[31]}}, inst_I[31:20]};
    assign imm_s = {{20{inst_I[31]}}, inst_I[31:25], inst_I[11:7]};
    assign imm_b = {{19{inst_I[31]}}, inst_I[31], inst_I[7], inst_I[30:25], inst_I[11:8], 1'b0};
    assign imm_u = {inst_I[31:12], 12'b0};
    assign imm_j = {{11{inst_I[31]}}, inst_I[31], inst_I[19:12], inst_I[20], inst_I[30:21], 1'b0};
    assign shamt = {27'b0, inst_I[24:20]};

    //===========================================================
    //instruction decode
    //===========================================================
    always_comb begin
        aluop_O    = `ALU_OP_ERROR;
        imm_O      = '0;
        decode_sig = '0;        // this is what shouldn't be defined, but it works anyway.

        if (rst == `RST_ENABLE) begin
            aluop_O = `ALU_OP_PASS;
        end else if (rst == `RST_DISABLE) begin
            case (opcode)
                `OP_COMMON_R: begin  // OP: register arithmetic and shifts share one opcode
                    case (funct7)
                        7'b0000000: begin
                            case (funct3)
                                3'b000: aluop_O = `ALU_OP_COUNT_ADD;    // ADD
                                3'b001: aluop_O = `ALU_OP_SHAMT_LL;     // SLL
                                3'b010, 3'b011: begin                   // SLT, SLTU
                                    aluop_O = `ALU_OP_COUNT_SUB;
                                    decode_sig.sign_flag = (funct3 == 3'b010); //表达式将有符号无符号区分开来
                                    decode_sig.cmp_flag  = `TRUE;
                                end
                                3'b100: aluop_O = `ALU_OP_LOGIC_XOR;
                                3'b101: aluop_O = `ALU_OP_SHAMT_LR;     // SRL
                                3'b110: aluop_O = `ALU_OP_LOGIC_OR;
                                3'b111: aluop_O = `ALU_OP_LOGIC_AND;
                                default: aluop_O = `ALU_OP_ERROR;
                            endcase
                        end
                        7'b0100000: begin
                            case (funct3)
                                3'b000: aluop_O = `ALU_OP_COUNT_SUB;    // SUB
                                3'b101: aluop_O = `ALU_OP_SHAMT_CR;     // SRA
                                default: aluop_O = `ALU_OP_ERROR;
                            endcase
                        end
                        default: aluop_O = `ALU_OP_ERROR;
                    endcase
                    decode_sig.reg_write = (aluop_O != `ALU_OP_ERROR);  // 只要没有错误都会读GPR
                end

                `OP_COMMON_I: begin  // OP-IMM: only shifts interpret imm[11:5] as funct7
                    case (funct3)
                        3'b000: aluop_O = `ALU_OP_COUNT_ADD;            // ADDI
                        3'b001: begin                                   // SLLI
                            if (funct7 == 7'b0000000) aluop_O = `ALU_OP_SHAMT_LL;
                        end
                        3'b010, 3'b011: begin                           // SLTI, SLTIU
                            aluop_O = `ALU_OP_COUNT_SUB;
                            decode_sig.sign_flag = (funct3 == 3'b010);  // same to the COMMON_R
                            decode_sig.cmp_flag  = `TRUE;
                        end
                        3'b100: aluop_O = `ALU_OP_LOGIC_XOR;
                        3'b101: begin                                   // SRLI, SRAI
                            case (funct7)
                                7'b0000000: aluop_O = `ALU_OP_SHAMT_LR;
                                7'b0100000: aluop_O = `ALU_OP_SHAMT_CR;
                                default: aluop_O = `ALU_OP_ERROR;
                            endcase
                        end
                        3'b110: aluop_O = `ALU_OP_LOGIC_OR;
                        3'b111: aluop_O = `ALU_OP_LOGIC_AND;
                        default: aluop_O = `ALU_OP_ERROR;
                    endcase
                    if (aluop_O != `ALU_OP_ERROR) begin
                        decode_sig.reg_write = `TRUE;
                        decode_sig.alusc_imm = `TRUE;
                        imm_O = ((funct3 == 3'b001) || (funct3 == 3'b101)) ? shamt : imm_i;
                    end
                end

                `OP_LUI_U: begin  // rd = imm20 << 12`，低 12 位清零
                    aluop_O = `ALU_OP_COUNT_ADD;
                    imm_O   = imm_u;
                    decode_sig.alusc_imm = `TRUE;
                    decode_sig.reg_write = `TRUE;
                    decode_sig.rs1_zero = `TRUE;
                end

                `OP_AUIPC_U: begin  // rd = pc + (imm20 << 12)
                    aluop_O = `ALU_OP_COUNT_ADD;
                    imm_O   = imm_u;
                    decode_sig.alusc_imm = `TRUE;
                    decode_sig.reg_write = `TRUE;
                    decode_sig.rs1sr_pc = `TRUE;
                end

                `OP_LOAD_I: begin           
                            aluop_O = `ALU_OP_COUNT_ADD;
                            imm_O   = imm_i;
                            decode_sig.alusc_imm  = `TRUE;
                            decode_sig.mem_to_reg = `TRUE;
                            decode_sig.reg_write  = `TRUE;
                            decode_sig.mem_read   = `TRUE;
                    case (funct3)
                        3'b000: begin // LB
                            decode_sig.load_signed = `TRUE;
                            decode_sig.mem_l       = `LS_BYTE;
                        end
                        3'b001: begin // LH
                            decode_sig.load_signed = `TRUE;
                            decode_sig.mem_l       = `LS_WORD;
                        end
                        3'b010: begin // LW
                            decode_sig.load_signed = `FALSE;
                            decode_sig.mem_l       = `LS_DUALWORDS;
                        end
                        3'b100: begin // LBU
                            decode_sig.load_signed = `FALSE;
                            decode_sig.mem_l       = `LS_BYTE;
                        end
                        3'b101: begin // LHU
                            decode_sig.load_signed = `FALSE;
                            decode_sig.mem_l       = `LS_WORD;
                        end

                        default: begin
                            aluop_O = `ALU_OP_ERROR;
                            decode_sig = '0;
                        end
                    endcase
                end

                `OP_SAVE_S: begin
                            aluop_O = `ALU_OP_COUNT_ADD;
                            imm_O   = imm_s;
                            decode_sig.alusc_imm = `TRUE;
                            decode_sig.mem_write = `TRUE;
                    case (funct3)
                        3'b000: decode_sig.mem_l = `LS_BYTE;    // SB
                        3'b001: decode_sig.mem_l = `LS_WORD;    // SH
                        3'b010: decode_sig.mem_l = `LS_DUALWORDS;   // SW
                        default: begin
                            aluop_O = `ALU_OP_ERROR;
                            decode_sig = '0;
                        end
                    endcase
                end

                `OP_BRCH_B: begin  // Branch logic uses funct3 and the ALU zero/cmp flags
                    aluop_O = (funct3 != 010) || (funct3 != 011)? `ALU_OP_COUNT_SUB : `ALU_OP_ERROR;
                    imm_O   = imm_b;
                    decode_sig.pc_branch = `TRUE;
                    decode_sig.sign_flag = (funct3 == 3'b100) || (funct3 == 3'b101);
                    case (funct3)
                        3'b000: decode_sig.jump_type = `JP_BEQ;
                        3'b001: decode_sig.jump_type = `JP_BNE;
                        3'b100, 3'b110: decode_sig.jump_type = `JP_BLT_BLTU;
                        3'b101, 3'b111: decode_sig.jump_type = `JP_BGE_BGEU;
                        default: aluop_O = `ALU_OP_ERROR;
                    endcase
                end

                `OP_JAL_J: begin  // Jump target is PC + imm; writeback is PC + 4
                    aluop_O = `ALU_OP_PASS;
                    imm_O   = imm_j;
                    decode_sig.pc_branch = `TRUE;
                    decode_sig.link      = `TRUE;
                    decode_sig.reg_write = `TRUE;
                    decode_sig.jump_type = `JP_J;
                end

                `OP_JALR_I: begin  // Clear bit 0 of rs1 + imm in the next-PC logic
                    if (funct3 == 3'b000) begin
                        aluop_O = `ALU_OP_COUNT_ADD;
                        imm_O   = imm_i;
                        decode_sig.alusc_imm = `TRUE;
                        decode_sig.pc_branch = `TRUE;
                        decode_sig.link      = `TRUE;
                        decode_sig.reg_write = `TRUE;
                        decode_sig.jump_type = `JP_JR;
                    end
                end

                default: aluop_O = `ALU_OP_ERROR;
            endcase
        end
    end

    //===========================================================
    //decoder output assignment
    //===========================================================
    assign rs1_O = inst_I[19:15];
    assign rs2_O = inst_I[24:20];
    assign rd_O  = inst_I[11:7];
    assign decode_sig_t_O = decode_sig;

    // verilog_format: on
endmodule
