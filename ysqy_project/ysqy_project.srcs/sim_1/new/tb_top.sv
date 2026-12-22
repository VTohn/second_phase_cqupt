`timescale 1ns / 1ps

import my_package::*;
module tb_top;
    logic                 clk;
    logic                 rst;


    dualwords             write_data_wb_v;
    dualwords             pc_output_v;
    dualwords             inst_data_if_v;

    logic           [4:0] rs1_addr_id_v;
    logic           [4:0] rs2_addr_id_v;
    dualwords             rs1_data_id_v;
    dualwords             rs2_data_id_v;
    dualwords             imm_data_id_v;
    decode_signal_t       decode_signal_id_v;

    dualwords             rs1_data_ex_v;
    dualwords             rs2_data_ex_v;
    dualwords             imm_data_ex_v;
    dualwords             alu_res_ex_v;
    dualwords             forward_rs1_data_v;
    dualwords             forward_rs2_data_v;
    signal                forward_rs1_flag_v;
    signal                forward_rs2_flag_v;
    decode_signal_t       decode_signal_ex_v;


    riscv_top uut (
        .rst               (rst),
        .clk               (clk),
        .write_data_wb_v   (write_data_wb_v),
        .pc_output_v       (pc_output_v),
        .inst_data_if_v    (inst_data_if_v),
        .rs1_addr_id_v     (rs1_addr_id_v),
        .rs2_addr_id_v     (rs2_addr_id_v),
        .rs1_data_id_v     (rs1_data_id_v),
        .rs2_data_id_v     (rs2_data_id_v),
        .imm_data_id_v     (imm_data_id_v),
        .decode_signal_id_v(decode_signal_id_v),
        .rs1_data_ex_v     (rs1_data_ex_v),
        .rs2_data_ex_v     (rs2_data_ex_v),
        .imm_data_ex_v     (imm_data_ex_v),
        .alu_res_ex_v      (alu_res_ex_v),
        .forward_rs1_data_v(forward_rs1_data_v),
        .forward_rs2_data_v(forward_rs2_data_v),
        .forward_rs1_flag_v(forward_rs1_flag_v),
        .forward_rs2_flag_v(forward_rs2_flag_v),
        .decode_signal_ex_v(decode_signal_ex_v)
    );

    initial begin
        clk = 0;
        forever #10 clk = ~clk;
    end

    always @(negedge clk) begin
        $display("pc:%08h，inst:%08h，regfine:%p", pc_output_v, inst_data_if_v,
                 uut.u_regfiles.registers);
    end


    initial begin
        rst = 1;
        repeat (2) @(posedge clk);
        @(negedge clk);
        rst = 0;
        #2000;
        $finish;
    end
endmodule
