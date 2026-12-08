`timescale 1ns / 1ps
import my_package::*;
`include "/data/program/second_phase_cqupt/ysqy_project/ysqy_project.srcs/sources_1/new/defines.vh"

module pc_inst_tb;

    dualwords inst_addr;
    logic clk;
    logic rst;

    pc_counter u_pc_counter (
        .pc_jump_i     (`DATA_WIDTH_ZERO),
        .pc_jump_sign_i(`FALSE),
        .stall_flag_i  (`FALSE),
        .clk           (clk),
        .rst           (rst),
        .pc_output     (inst_addr)
    );

    dualwords inst_data;

    mem_inst u_mem_inst (
        .addr(inst_addr),
        .inst(inst_data)
    );

    initial begin
        #200;
        $finish();
    end

    initial begin
        #10;
        clk = 1;
        rst = 1;
        #5;
        clk = 0;
        rst = 0;
        while (1) begin
            clk = ~clk;
            #5;
            $display("iinst_addr is %0d, iinst_data is %h. while clk is now %b", inst_addr,
                     inst_data, clk);
        end
    end

    initial begin
        #10;
        clk = 1;
        rst = 1;
    end

endmodule
