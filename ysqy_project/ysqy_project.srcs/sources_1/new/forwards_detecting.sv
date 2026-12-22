`timescale 1ns / 1ps
`include "./defines.vh"
import my_package::*;

// ALU-result forwarding only. The caller supplies x0 for ineligible writers
// and handles load readiness and link values separately.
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

        if (rd_addr_ex != '0 && rs1_addr_id == rd_addr_ex) begin
            forward_rs1_flag = `TRUE;
            forward_rs1_data = alu_res_ex;
        end else if (rd_addr_mem != '0 && rs1_addr_id == rd_addr_mem &&
                     !(mem_read_mem || mem_write_mem)) begin
            forward_rs1_flag = `TRUE;
            forward_rs1_data = alu_res_mem;
        end

        if (rd_addr_ex != '0 && rs2_addr_id == rd_addr_ex) begin
            forward_rs2_flag = `TRUE;
            forward_rs2_data = alu_res_ex;
        end else if (rd_addr_mem != '0 && rs2_addr_id == rd_addr_mem &&
                     !(mem_read_mem || mem_write_mem)) begin
            forward_rs2_flag = `TRUE;
            forward_rs2_data = alu_res_mem;
        end

    end
endmodule
