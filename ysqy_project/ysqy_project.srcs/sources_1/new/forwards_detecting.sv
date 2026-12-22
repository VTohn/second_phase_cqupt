`timescale 1ns / 1ps
`include "./defines.vh"
import my_package::*;

// ========================================================================
//
// this module do not select which position should forwarding data go,
// it just judge whether where is the depending and pick out the data
// needs to be moved forwards.
//
// if there is pipeline signal, is module wont be affected
//
// uhhh, what is the instruction is load/save? the alu_res wont be wb_data
// but the addr. Ok i need decode_signal to select this. but a better ways
// to tackle this is put everything into forward_selecting
//
// no, nomore forward selection it cause repeat
//
// ========================================================================
module forwards_detecting (

    input reg_addr rd_addr_ex,
    input reg_addr rd_addr_mem,
    input reg_addr rs1_addr_id,
    input reg_addr rs2_addr_id,

    input dualwords alu_res_ex,
    input dualwords alu_res_mem,

    input signal mem_read_mem,
    input signal mem_write_mem,

    output signal forward_rs1_flag,
    output signal forward_rs2_flag,
    output dualwords forward_rs1_data,
    output dualwords forward_rs2_data

);
    always_comb begin

        forward_rs1_flag = `FALSE;
        forward_rs2_flag = `FALSE;
        forward_rs1_data = `DATA_WIDTH_ZERO;
        forward_rs2_data = `DATA_WIDTH_ZERO;

        if (rs1_addr_id == rd_addr_ex) begin    // 我们需要考虑mem/ex阶段两个rd都是的情况，应该是优先更年轻的指令
                                                // 同时，如果其中有访存指令的 话应该怎么办？
            forward_rs1_flag = `TRUE;
            forward_rs1_data = alu_res_ex;

        end

        //  in the mem period: no previous ex forward; no load/save.
        if  ((rs1_addr_id == rd_addr_mem) && (rs1_addr_id != rd_addr_ex)
                        && (mem_read_mem && mem_write_mem)!= `TRUE) begin

            forward_rs1_flag = `TRUE;
            forward_rs1_data = alu_res_mem;

        end

        if (rs2_addr_id == rd_addr_ex) begin

            forward_rs2_flag = `TRUE;
            forward_rs2_data = alu_res_ex;

        end

        //  in the mem period: no previous ex forward; no load/save.
        if  ((rs2_addr_id == rd_addr_mem) && (rs2_addr_id != rd_addr_ex)
                        && (mem_read_mem && mem_write_mem)!= `TRUE) begin

            forward_rs2_flag = `TRUE;
            forward_rs2_data = alu_res_mem;

        end

    end
endmodule
