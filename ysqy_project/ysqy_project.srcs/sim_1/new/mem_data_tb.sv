`timescale 1ns / 1ps
import my_package::*;
`include "/data/program/second_phase_cqupt/ysqy_project/ysqy_project.srcs/sources_1/new/defines.vh"

module mem_data_tb ();
    dualwords   addr_i      [32];
    dualwords   wdata       [32];
    signal      mem_read_i;
    signal      mem_write_i;
    signal      sl_done;
    mem_lenth   mem_lenth_i;
    signal      load_signed;
    logic       clk;
    logic       rst;
    dualwords   data_o;
    signal      stall_o;
    data_trap_t traps_o;

    integer     i;

    assign sl_done = 1;

    mem_data #(
        .DEPTH(32)
    ) u_mem_data (
        .addr_i     (addr_i[i]),
        .wdata      (wdata[i]),
        .mem_read_i (mem_read_i),
        .mem_write_i(mem_write_i),
        .sl_done    (sl_done),
        .mem_lenth_i(mem_lenth_i),
        .load_signed(load_signed),
        .clk        (clk),
        .rst        (rst),
        .data_o     (data_o),
        .stall_o    (stall_o),
        .traps_o    (traps_o)
    );

    initial begin
        i = 0;
        #10;
        clk = 0;
        for (i = 1; i <= 100; i++) begin
            if (i == 1) rst = 1;
            rst = 0;
            clk = ~clk;
            #5;
        end
    end


    initial begin
        #2000;
        $display("%p", u_mem_data.mem);
        $finish;
    end
endmodule
