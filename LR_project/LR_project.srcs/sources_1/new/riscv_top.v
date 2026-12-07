`timescale 1ns / 1ps

module riscv_top(
    input clk,
    input rst_n       //整个 CPU 的"接线板"，只有2个外部端口
);

    // ------------------ PC ：进行 IF ------------------
    wire [31:0] pc, pc_next, if_instr;
    wire        pc_stall, branch_flush;
    
      // ------------------ IF/ID ------------------
    wire [31:0] id_pc, id_instr;

    // ------------------ ID ------------------
    wire [4:0]  rs1, rs2, rd;
    wire [31:0] rs1_data, rs2_data, id_imm;
    wire [6:0]  opcode;
    wire [2:0]  funct3;
    wire [6:0]  funct7;
    wire        reg_write, alu_src, mem_write, mem_read, branch;
    wire [1:0]  alu_op;      //粗粒度指令，确定指令类型

endmodule
