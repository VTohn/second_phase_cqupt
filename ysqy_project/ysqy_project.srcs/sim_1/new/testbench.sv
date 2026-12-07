`timescale 1ns / 1ps
import my_package::*;
`include "/data/program/second_phase_cqupt/ysqy_project/ysqy_project.srcs/sources_1/new/defines.vh"

module testbench;
    logic [31:0] a, b;
    wire [31:0] result;
    logic rst;
    logic clk;

    dualwords inst_addr;

    pc_counter u_pc_counter (
        .pc_jump_i     (`FALSE),
        .pc_jump_sign_i(`FALSE),
        .stall_flag_i  (stall_flag_i),
        .clk           (clk),
        .rst           (rst),
        .pc_output     (inst_addr)
    );

    dualwords inst_data;

    mem_inst u_mem_inst (
        .addr(inst_addr),
        .inst(inst_data)
    );

    logic [4:0] rs1_addr;
    logic [4:0] rs2_addr;
    decode_signal_t decode_signal;
    logic [3:0] aluop;
    dualwords imm_data;
    decode_signal_t decode_sig;

    decoder u_decoder (
        .inst_I        (inst_data),
        .rst           (rst),
        .aluop_O       (aluop),
        .imm_O         (imm_data),
        .rs1_O         (rs1_addr),
        .rs2_O         (rs2_addr),
        .rd_O          (rd_O),
        .decode_sig_t_O(decode_sig)
    );

    dualwords rs1_data;
    dualwords rs2_data;
    regfiles u_regfiles (
        .addr1_i     (rs1_addr),
        .addr2_i     (rs2_addr),
        .write_data_i(`DATA_WIDTH_ZERO),
        .write_addr_i(`FALSE),
        .reg_write   (`TRUE),
        .rst         (rst),
        .clk         (clk),
        .rs1_o       (rs1_data),
        .rs2_o       (rs2_data)
    );

    alu dut (
        .aluop_I    (aluop),
        .sign_flag_I(decode_signal.sign_flag),
        .cpm_flag_I (decode_signal.cmp_flag),
        .alurs_imm_I(decode_signal.alusc_imm),
        .rs1_I      (rs1_data),
        .rs2_I      (rs2_data),
        .imm_I      (imm_data),
        .alu_O      (result),
        .alu_sig_t_O(alu_sig)
    );

    initial begin
        integer i;
        #5;
        for (i = 1; i <= 20; i++) begin
            clk = ~clk;
            #5;
            $display("%0d + %0d = %0d", rs1_data, rs2_data, result);
        end
        $finish;
    end
endmodule
