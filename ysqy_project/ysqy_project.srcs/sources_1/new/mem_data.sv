`timescale 1ns / 1ps
`include "./defines.vh"
import my_package::*;

module mem_data #(
    parameter DEPTH = 256
) (
    input  dualwords   addr_i,
    input  signal      mem_read_i,
    input  signal      mem_write_i,
    input  mem_lenth   mem_lenth_i,
    output dualwords   data,
    output signal      stall,
    output data_trap_t traps
);
    //===========================================
    //unaligned trap
    //===========================================

    wire unaligned;
    align_checker align_checker (
        .rs       (addr_i),
        .unaligned(unaligned)
    );
    assign traps.unaligned_trap = unaligned;


endmodule
