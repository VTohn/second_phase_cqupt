`timescale 1ns / 1ps
import my_package::*;
`include "/data/program/second_phase_cqupt/ysqy_project/ysqy_project.srcs/sources_1/new/defines.vh"

module testbench;
    logic rst;
    logic clk;


    dualwords inst_addr;
    signal stall_flag;

    pc_counter u_pc_counter (
        .pc_jump_i     (`DATA_WIDTH_ZERO),
        .pc_jump_sign_i(`FALSE),
        .stall_flag_i  (stall_flag),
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
    logic [4:0] rd_addr;
    decode_signal_t decode_signal;
    logic [3:0] aluop;
    dualwords imm_data;

    decoder u_decoder (
        .inst_I        (inst_data),
        .rst           (rst),
        .aluop_O       (aluop),
        .imm_O         (imm_data),
        .rs1_O         (rs1_addr),
        .rs2_O         (rs2_addr),
        .rd_O          (rd_addr),
        .decode_sig_t_O(decode_signal)
    );

    dualwords rs1_data;
    dualwords rs2_data;

    dualwords alu_res;
    dualwords write_back;

    regfiles u_regfiles (
        .addr1_i     (rs1_addr),
        .addr2_i     (rs2_addr),
        .write_data_i(write_back),
        .write_addr_i(rd_addr),
        .reg_write   (decode_signal.reg_write),
        .rs1rs_pc    (decode_signal.rs1sr_pc),
        .rs1_zero    (decode_signal.rs1_zero),
        .pc_data_i   (inst_addr),
        .rst         (rst),
        .clk         (clk),
        .rs1_o       (rs1_data),
        .rs2_o       (rs2_data)
    );

    signal_t alu_sig;

    alu dut (
        .aluop_I    (aluop),
        .sign_flag_I(decode_signal.sign_flag),
        .cpm_flag_I (decode_signal.cmp_flag),
        .alurs_imm_I(decode_signal.alusc_imm),
        .rs1_I      (rs1_data),
        .rs2_I      (rs2_data),
        .imm_I      (imm_data),
        .alu_O      (alu_res),
        .alu_sig_t_O(alu_sig)
    );

    signal sl_done;
    assign sl_done = 1;
    dualwords   data_o;
    data_trap_t traps_o;

    mem_data u_mem_data (
        .addr_i     (alu_res),
        .wdata      (rs2_data),
        .mem_read_i (decode_signal.mem_read),
        .mem_write_i(decode_signal.mem_write),
        .sl_done    (sl_done),
        .mem_lenth_i(decode_signal.mem_l),
        .load_signed(decode_signal.load_signed),
        .clk        (clk),
        .rst        (rst),
        .data_o     (data_o),
        .stall_o    (stall_flag),
        .traps_o    (traps_o)
    );

    assign write_back = decode_signal.link      ? (inst_addr + 32'h00000004) :
                        decode_signal.mem_to_reg ? data_o : alu_res;


    initial begin
        integer i;
        #10;
        clk = 0;

        for (i = 1; i <= 100; i++) begin

            if (i == 1) rst = 1;
            if (i == 2) rst = 0;
            clk = ~clk;
            #5;
            $display("the regfile: %p", u_regfiles.registers);
        end
    end
    initial begin
        #2000;
        $finish;
    end
endmodule
