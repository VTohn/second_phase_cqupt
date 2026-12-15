`timescale 1ns / 1ps
import my_package::*;
`include "/data/program/second_phase_cqupt/ysqy_project/ysqy_project.srcs/sources_1/new/defines.vh"

module testbench;
    logic rst;
    logic clk;


    dualwords inst_addr;
    signal stall_flag;
    signal branch_taken;
    dualwords branch_target;

    pc_counter u_pc_counter (
        .pc_jump_i     (branch_target),
        .pc_jump_sign_i(branch_taken),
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

    pc_branch u_pc_branch (
        .decoder_pc_branch(decode_signal.pc_branch),
        .opcode_i         (inst_data[6:0]),
        .funct3_i         (inst_data[14:12]),
        .pc_i             (inst_addr),
        .imm_i            (imm_data),
        .alu_result_i     (alu_res),
        .zero_i           (alu_sig.zero),
        .cmp_i            (alu_sig.cmp),
        .pc_branch_o      (branch_taken),
        .pc_addr_o        (branch_target)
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


    dualwords expected[0:31];

    initial begin
        rst = 1;
        repeat (2) @(posedge clk);
        @(negedge clk);
        rst = 0;
    end
    initial begin
        integer j;
        clk = 0;
        for (j = 60; j > 0; j--) begin
            clk = ~clk;
            #5;
        end
    end

    initial begin
        #200;
        $finish();
    end

    always @(negedge clk) begin
        $display("pc:%08h，inst:%08h，regfine:%p", inst_addr, inst_data, u_regfiles.registers);
    end

    initial begin : check_program
        dualwords pc_at_edge;
        dualwords inst_at_edge;
        dualwords expected_inst;

        clk = 0;
        rst = 1;
        for (int r = 0; r < 32; r++) begin
            expected[r] = '0;
        end

        repeat (2) @(posedge clk);
        rst = 0;

        /*for (int step = 0; step < 3; step++) begin
            @(posedge clk);
            pc_at_edge = inst_addr;
            inst_at_edge = inst_data;

            // 只更新本条指令的预期结果。
            case (step)
                0: begin  // addi x1, x0, 5
                    expected_inst = 32'h0050_0093;
                    expected[1] = 32'd5;
                end
                1: begin  // addi x2, x0, -3
                    expected_inst = 32'hffd0_0113;
                    expected[2] = 32'hffff_fffd;
                end
                2: begin  // addi x0, x0, 7
                    expected_inst = 32'h0070_0013;
                end
            endcase

            if (pc_at_edge !== (32'd4 * step) || inst_at_edge !== expected_inst)
                $fatal(1, "step=%0d expected PC=%08h inst=%08h, got PC=%08h inst=%08h",
                       step, 32'd4 * step, expected_inst, pc_at_edge, inst_at_edge);

            #1ps;  // 等本上升沿的非阻塞写回生效。
            for (int r = 0; r < 32; r++) begin
                if (u_regfiles.registers[r] !== expected[r])
                    $fatal(1, "PC=%08h inst=%08h x%0d expected=%08h actual=%08h",
                           pc_at_edge, inst_at_edge, r, expected[r], u_regfiles.registers[r]);
            end
        end*/

        //$display("PASS: three ADDI instructions, all 32 registers checked after each instruction");
    end
endmodule
