`timescale 1ns / 1ps

// ============================================================
// ex_stage.v —— 执行级：前递数据选择 + ALU + 分支判断(zero)
// 来自 ID/EX 的信号在本级完成运算
// 前递决策交给 forward_unit
// branch_target 在此算出，PC 选择（pc_next）在 if_stage 中完成。
// 前递数据源 mem_result 也在本模块内选择
// ============================================================

module ex_stage(
    // ---------- 来自 ID/EX ----------
    input  wire [31:0] ex_rs1,
    input  wire [31:0] ex_rs2,
    input  wire [31:0] ex_imm,
    input  wire [31:0] ex_pc,
    input  wire [4:0]  ex_rs1_addr,
    input  wire [4:0]  ex_rs2_addr,
    input  wire        ex_alu_src,
    input  wire        ex_branch,
    input  wire [2:0]  ex_alu_op,
    input  wire [2:0]  ex_funct3,
    input  wire [6:0]  ex_funct7,

    // ---------- 来自后级的前递数据与控制 ----------
    input  wire        mem_mem_read,
    input  wire [31:0] mem_read_data,
    input  wire [31:0] mem_alu_out,
    input  wire [31:0] wb_data,
    input  wire        mem_reg_write,
    input  wire [4:0]  mem_rd,
    input  wire        wb_reg_write,
    input  wire [4:0]  wb_rd,

    // ---------- 输出 ----------
    output wire [31:0] ex_alu_out,
    output wire [31:0] ex_store_data,
    output wire [31:0] branch_target,
    output wire        branch_taken
);
    // 上一条若是 lw，ALU 输出只是地址，真正数据来自 dmem 组合读数；否则用 ALU 结果
    wire [31:0] mem_result = mem_mem_read ? mem_read_data : mem_alu_out;

    wire [1:0]  fwd_a_sel, fwd_b_sel;
    wire [31:0] fwd_a, fwd_b;
    wire [31:0] ex_alu_a, ex_alu_b;
    wire        zero;

    forward_unit u_forward(
        .mem_reg_write(mem_reg_write), .mem_rd(mem_rd),
        .wb_reg_write(wb_reg_write),   .wb_rd(wb_rd),
        .ex_rs1_addr(ex_rs1_addr),     .ex_rs2_addr(ex_rs2_addr),
        .fwd_a_sel(fwd_a_sel),         .fwd_b_sel(fwd_b_sel)
    );

    // 按前递选择码取数
    assign fwd_a = (fwd_a_sel == 2'b01) ? mem_result :
                   (fwd_a_sel == 2'b10) ? wb_data    : ex_rs1;
    assign fwd_b = (fwd_b_sel == 2'b01) ? mem_result :
                   (fwd_b_sel == 2'b10) ? wb_data    : ex_rs2;

    // ALU 两个操作数：B 口由 alu_src 决定立即数还是（前递后的）rs2
    assign ex_alu_a      = fwd_a;
    assign ex_alu_b      = ex_alu_src ? ex_imm : fwd_b;
    assign ex_store_data = fwd_b;   // sw 存数与 fwd_b 同源

    alu u_alu(
        .a(ex_alu_a), .b(ex_alu_b),
        .alu_op(ex_alu_op),
        .funct3(ex_funct3), .funct7(ex_funct7),
        .out(ex_alu_out), .zero(zero)
    );

    assign branch_taken  = ex_branch && zero;  //分支发生条件
    assign branch_target = ex_pc + ex_imm;     //分支目标地址

endmodule
