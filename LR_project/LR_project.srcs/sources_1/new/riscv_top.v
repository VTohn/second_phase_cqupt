`timescale 1ns / 1ps

// ============================================================
// 顶层（五级流水 RISC-V）：I/O 端口 + 完整数据通路连线
// 只做 wire 声明、模块例化与信号直连
//   PC 选择 移到 if_stage；前递决策 移到 forward_unit；
//   前递取数/ALU/分支 移到 ex_stage；写回选择 移到 wb_stage
// ============================================================

module riscv_top(
    input clk,
    input rst_n,

    output [31:0] pc_out,       // 引出 PC，供观察/综合保留逻辑
    output [31:0] wb_data_out   // 引出写回数据
);

    // ------------------ IF ------------------
    wire [31:0] pc;
    wire [31:0] if_instr;

    // ------------------ IF/ID ------------------
    wire [31:0] id_pc;
    wire [31:0] id_instr;

    // ------------------ ID ------------------
    wire [4:0]  rs1, rs2, rd;
    wire [31:0] rs1_data, rs2_data, id_imm;
    wire [2:0]  funct3;
    wire [6:0]  funct7;
    wire        reg_write, alu_src, mem_write, mem_read, branch;
    wire [2:0]  alu_op;

    // ------------------ ID/EX ------------------
    wire [31:0] ex_pc, ex_rs1, ex_rs2, ex_imm;
    wire [4:0]  ex_rd, ex_rs1_addr, ex_rs2_addr;
    wire        ex_reg_write, ex_alu_src, ex_mem_write, ex_mem_read, ex_branch;
    wire [2:0]  ex_alu_op;
    wire [2:0]  ex_funct3;
    wire [6:0]  ex_funct7;

    // ------------------ EX ------------------
    wire [31:0] ex_alu_out, ex_store_data, branch_target;
    wire        branch_taken;

    // ------------------ EX/MEM ------------------
    wire [31:0] mem_alu_out, mem_rs2;
    wire [4:0]  mem_rd;
    wire        mem_reg_write, mem_mem_write, mem_mem_read;

    // ------------------ MEM ------------------
    wire [31:0] mem_read_data;

    // ------------------ MEM/WB ------------------
    wire [31:0] wb_alu_out, wb_mem_data, wb_data;
    wire [4:0]  wb_rd;
    wire        wb_reg_write, wb_mem_read;

    //======================= 例化 =======================

    // ---- IF 级 ----
    if_stage u_if_(
        .clk(clk), .rst_n(rst_n),
        .branch_taken(branch_taken), .branch_target(branch_target),
        .pc(pc), .instr(if_instr)
    );

    if_id_reg u_if_id(.clk(clk), .rst_n(rst_n),
                      .stall(1'b0), .flush(branch_taken),
                      .if_pc(pc), .if_instr(if_instr),
                      .id_pc(id_pc), .id_instr(id_instr));

    // ---- ID 级 ----
    decoder u_decoder(.instr(id_instr),
                      .funct3(funct3),  .funct7(funct7),
                      .rs1(rs1), .rs2(rs2), .rd(rd),
                      .imm(id_imm),
                      .reg_write(reg_write), .alu_src(alu_src),
                      .mem_write(mem_write), .mem_read(mem_read),
                      .branch(branch), .alu_op(alu_op));

    regfile u_regfile(.clk(clk), .rst_n(rst_n), .we(wb_reg_write),
                      .rs1(rs1), .rs2(rs2),
                      .rd(wb_rd), .wdata(wb_data),
                      .rd1(rs1_data), .rd2(rs2_data));

    id_ex_reg u_id_ex(.clk(clk), .rst_n(rst_n),
                      .flush(branch_taken),
                      .id_pc(id_pc),
                      .id_rs1_data(rs1_data), .id_rs2_data(rs2_data), .id_imm(id_imm), .id_rd(rd),
                      .id_rs1_addr(rs1), .id_rs2_addr(rs2),
                      .id_reg_write(reg_write), .id_alu_src(alu_src), .id_mem_write(mem_write),
                      .id_mem_read(mem_read), .id_branch(branch),
                      .id_alu_op(alu_op), .id_funct3(funct3), .id_funct7(funct7),
                      .ex_pc(ex_pc),
                      .ex_rs1_data(ex_rs1), .ex_rs2_data(ex_rs2), .ex_imm(ex_imm), .ex_rd(ex_rd),
                      .ex_rs1_addr(ex_rs1_addr), .ex_rs2_addr(ex_rs2_addr),
                      .ex_reg_write(ex_reg_write), .ex_alu_src(ex_alu_src), .ex_mem_write(ex_mem_write),
                      .ex_mem_read(ex_mem_read), .ex_branch(ex_branch),
                      .ex_alu_op(ex_alu_op), .ex_funct3(ex_funct3), .ex_funct7(ex_funct7));

    // ---- EX 级 ----
    ex_stage u_ex(
        .ex_rs1(ex_rs1), .ex_rs2(ex_rs2), .ex_imm(ex_imm), .ex_pc(ex_pc),
        .ex_rs1_addr(ex_rs1_addr), .ex_rs2_addr(ex_rs2_addr),
        .ex_alu_src(ex_alu_src), .ex_branch(ex_branch),
        .ex_alu_op(ex_alu_op), .ex_funct3(ex_funct3), .ex_funct7(ex_funct7),
        .mem_reg_write(mem_reg_write), .mem_rd(mem_rd),
        .mem_mem_read(mem_mem_read), .mem_read_data(mem_read_data), .mem_alu_out(mem_alu_out),
        .wb_reg_write(wb_reg_write), .wb_rd(wb_rd), .wb_data(wb_data),
        .ex_alu_out(ex_alu_out), .ex_store_data(ex_store_data),
        .branch_target(branch_target), .branch_taken(branch_taken)
    );

    ex_mem_reg u_ex_mem(
        .clk(clk), .rst_n(rst_n),
        .ex_alu_out(ex_alu_out), .ex_rs2_data(ex_store_data),
        .ex_rd(ex_rd), .ex_reg_write(ex_reg_write),
        .ex_mem_write(ex_mem_write), .ex_mem_read(ex_mem_read),
        .mem_alu_out(mem_alu_out), .mem_rs2_data(mem_rs2), .mem_rd(mem_rd),
        .mem_reg_write(mem_reg_write), .mem_mem_write(mem_mem_write), .mem_mem_read(mem_mem_read));

    // ---- MEM 级 ----
    dmem u_dmem(.clk(clk), .we(mem_mem_write),
                .addr(mem_alu_out), .wdata(mem_rs2),
                .rd_data(mem_read_data));

    mem_wb_reg u_mem_wb(
        .clk(clk), .rst_n(rst_n),
        .mem_alu_out(mem_alu_out), .mem_read_data(mem_read_data), .mem_rd(mem_rd),
        .mem_reg_write(mem_reg_write), .mem_mem_read(mem_mem_read),
        .wb_alu_out(wb_alu_out), .wb_mem_data(wb_mem_data), .wb_rd(wb_rd),
        .wb_reg_write(wb_reg_write), .wb_mem_read(wb_mem_read));

    // ---- WB 级 ----
    wb_stage u_wb(
        .wb_alu_out(wb_alu_out), .wb_mem_data(wb_mem_data),
        .wb_mem_read(wb_mem_read), .wb_data(wb_data));

    // ---- 观察端口：纯转发，无逻辑 ----
    assign pc_out      = pc;
    assign wb_data_out = wb_data;

endmodule
