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

    // ------------------ EX ------------------
    wire [31:0] ex_alu_a, ex_alu_b, ex_alu_out, ex_store_data;
    wire        zero;
    wire        branch_taken;

    // ------------------ EX/MEM ------------------
    wire [31:0] mem_alu_out, mem_rs2;
    wire [4:0]  mem_rd;
    wire        mem_reg_write, mem_mem_write, mem_mem_read;

    // ------------------ MEM ------------------
    wire [31:0] mem_read_data, mem_forward_data;

    // ------------------ 模块例化 ------------------
    pc_reg u_pc(.clk(clk), .rst_n(rst_n),
                .pc_next(pc_next), .pc(pc));

    imem   u_imem(.addr(pc), .instr(if_instr));
    
    if_id_reg u_if_id(.clk(clk), .rst_n(rst_n), 
                      .stall(pc_stall), .flush(branch_flush),
                      .if_pc(pc), .if_instr(if_instr),
                      .id_pc(id_pc), .id_instr(id_instr));

    decoder u_decoder(.instr(id_instr),
                      .opcode(opcode), .funct3(funct3),  .funct7(funct7),
                      .rs1(rs1), .rs2(rs2), .rd(rd),
                      .imm(id_imm),
                      .reg_write(reg_write), .alu_src(alu_src),
                      .mem_write(mem_write), .mem_read(mem_read),
                      .branch(branch), .alu_op(alu_op));

    regfile u_regfile(.clk(clk), .rst_n(rst_n), .we(wb_reg_write),
                      .rs1(rs1), .rs2(rs2), 
                      .rd(wb_rd),.wd(wb_data),
                      .rd1(rs1_data), .rd2(rs2_data));

     alu u_alu(.a(ex_alu_a), .b(ex_alu_b), 
               .alu_op(ex_alu_op), 
               .funct3(ex_funct3), .funct7(ex_funct7),
               .out(ex_alu_out), .zero(zero));

    assign branch_taken = ex_branch && zero;     // 分支
    assign pc_next = branch_taken ? (ex_pc + ex_imm) : (pc + 4);
    // 分支跳转时冲刷已经进入流水线的后两条指令
    assign branch_flush = branch_taken;

    // ------------------ MEM ------------------
    dmem u_dmem( .clk(clk), .we(mem_mem_write), 
                 .addr(mem_alu_out),.wd(mem_rs2),
                 .rd_data(mem_read_data));

    
endmodule
