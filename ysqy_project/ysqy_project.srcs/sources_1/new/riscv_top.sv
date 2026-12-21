`timescale 1ns / 1ps
`include "./decoder.sv"
import my_package::*;

module riscv_top (
    input                        rst,
    input                        clk,
    output dualwords             inst_addr_o,
    output dualwords             inst_data_o,
    output decode_signal_t       decode_signal_o,
    output logic           [4:0] rs1_addr_o,
    output logic           [4:0] rs2_addr_o,
    output dualwords             rs1_data_o,
    output dualwords             rs2_data_o,
    output dualwords             alu_res_o,
    output logic                 stall_o,
    output dualwords             write_back_o
);

    signal    mem_stall;
    signal    flush;

    dualwords pc_jump_i;
    dualwords pc_output;
    signal    pc_jump_sign_i;

    pc_counter u_pc_counter (
        .pc_jump_i     (pc_jump_i),
        .pc_jump_sign_i(pc_jump_sign_i),
        .stall_flag_i  (mem_stall),
        .clk           (clk),
        .rst           (rst),
        .pc_output     (pc_output)        // the addr of the instruction, AKA pc
    );

    dualwords inst_data_if;
    dualwords inst_addr_if;
    assign inst_addr_if = pc_output;

    mem_inst mem_inst (
        .addr(pc_output),
        .inst(inst_data_if)
    );

    dualwords inst_data_id;
    dualwords inst_addr_id;

    //=========================== 
    //      ID period 
    //===========================

    if_id_reg u_if_id_reg (
        .clk        (clk),
        .rst        (rst),
        .flush      (flush),
        .stall      (mem_stall),
        .inst_data_i(inst_data_if),
        .inst_addr_i(inst_addr_if),
        .inst_data_o(inst_data_id),
        .inst_addr_o(inst_addr_id)
    );

    logic [4:0] rs1_addr_id;
    logic [4:0] rs2_addr_id;
    logic [4:0] rd_addr_id;
    logic [3:0] aluop_id;
    dualwords imm_data_id;
    decode_signal_t decode_signal_id;

    decoder u_decoder (
        .inst_I        (inst_data_id),
        .rst           (rst),
        .aluop_O       (aluop_id),
        .imm_O         (imm_data_id),
        .rs1_O         (rs1_addr_id),
        .rs2_O         (rs2_addr_id),
        .rd_O          (rd_addr_id),
        .decode_sig_t_O(decode_signal_id)
    );

    dualwords rs1_data_id;
    dualwords rs2_data_id;

    logic [4:0] rd_addr_wb;
    dualwords write_data_wb;
    decode_signal_t decode_signal_wb;

    regfiles u_regfiles (
        .rst         (rst),
        .clk         (clk),
        .addr1_i     (rs1_addr_id),
        .addr2_i     (rs2_addr_id),
        .write_addr_i(rd_addr_wb),
        .reg_write   (decode_signal_wb.reg_write),
        .write_data_i(write_data_wb),
        .rs1rs_pc    (decode_signal_id.rs1sr_pc),
        .rs1_zero    (decode_signal_id.rs1_zero),
        .pc_data_i   (inst_data_id),
        .rs1_o       (rs1_data_id),
        .rs2_o       (rs2_data_id)
    );

    //=========================== 
    //      EX period 
    //===========================

    signal [3:0] aluop_ex;
    dualwords imm_ex;
    dualwords rs1_data_ex;
    dualwords rs2_data_ex;
    dualwords inst_addr_ex;
    logic [4:0] rd_addr_ex;
    decode_signal_t decode_signal_ex;

    id_ex_reg u_id_ex_reg (
        .clk           (clk),
        .rst           (rst),
        .flush         (flush),
        .stall         (mem_stall),
        .aluop_i       (aluop_id),
        .imm_i         (imm_data_id),
        .rs1_i         (rs1_data_id),
        .rs2_i         (rs2_data_id),
        .pc_i          (inst_addr_id),
        .rd_i          (rd_addr_id),
        .decode_sig_t_i(decode_signal_id),
        .aluop_o       (aluop_ex),
        .imm_o         (imm_ex),
        .rs1_o         (rs1_data_ex),
        .rs2_o         (rs2_data_ex),
        .pc_o          (inst_addr_ex),
        .rd_o          (rd_addr_ex),
        .decode_sig_t_o(decode_signal_ex)
    );

    dualwords alu_res_ex;
    signal_t  alu_sig_o;

    alu u_alu (
        .aluop_I    (aluop_ex),
        .sign_flag_I(decode_signal_ex.sign_flag),
        .cpm_flag_I (decode_signal_ex.cmp_flag),
        .alurs_imm_I(decode_signal_ex.alusc_imm),
        .rs1_I      (rs1_data_ex),
        .rs2_I      (rs2_data_ex),
        .imm_I      (imm_data_id),
        .alu_O      (alu_res_ex),
        .alu_sig_t_O(alu_sig_o)
    );

    signal pc_branch_flag_o;
    dualwords pc_branch_data_o;

    pc_branch u_pc_branch (
        .decode_signal_i (decode_signal_ex),
        .pc_i            (inst_addr_ex),      // TODO: PC NEEDS TO BE TRANSMIT INTO THE EX PERIOD
        .imm_i           (imm_ex),
        .alu_result_i    (alu_res_ex),
        .zero_i          (alu_sig_o.zero),
        .cmp_i           (alu_sig_o.cmp),
        .pc_branch_flag_o(pc_branch_flag_o),
        .pc_addr_o       (pc_branch_data_o)
    );

    assign pc_jump_i = pc_branch_data_o;
    assign pc_jump_sign_i = pc_branch_flag_o;

    //================================
    //      MEM PERIOD
    //================================

    dualwords addr_mem;
    dualwords alu_res_mem;
    decode_signal_t decode_signal_mem;

    ex_mem_reg u_ex_mem_reg (
        .clk            (clk),
        .rst            (rst),
        .stall          (mem_stall),
        .alu_i          (alu_res_ex),
        .rs2_i          (rs2_data_ex),
        .rd_addr_i      (rd_addr_ex),
        .decode_signal_i(decode_signal_ex),
        .addr_o         (addr_mem),
        .rd_addr_o      (rd_addr_wb),
        .wdata          (alu_res_mem),
        .decode_signal_o(decode_signal_mem)
    );

    signal sl_done;
    dualwords mem_read_data_o;
    data_trap_t mem_trap;

    mem_data u_mem_data (
        .addr_i     (addr_mem),
        .wdata      (alu_res_mem),
        .mem_read_i (decode_signal_mem.mem_read),
        .mem_write_i(decode_signal_mem.mem_write),
        .sl_done    (sl_done),
        .mem_lenth_i(decode_signal_mem.mem_l),
        .load_signed(decode_signal_mem.load_signed),
        .clk        (clk),
        .rst        (rst),
        .data_o     (mem_read_data_o),
        .stall_o    (mem_stall),
        .traps_o    (mem_trap)
    );

    assign decode_signal_wb = decode_signal_mem;
    assign write_data_wb = (decode_signal_wb.mem_read == `TRUE) ? mem_read_data_o : alu_res_mem;

endmodule
