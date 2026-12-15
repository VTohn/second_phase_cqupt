`timescale 1ns / 1ps

module riscv_top(
    input clk,
    input rst_n,
    
    output [31:0] pc_out,       // 引出 PC，供观察/综合保留逻辑
    output [31:0] wb_data_out   // 引出写回数据
);

    // ------------------ PC ：进行 IF ------------------
    wire [31:0] pc;
    wire [31:0] pc_next;
    wire [31:0] if_instr;
    wire        pc_stall;
    
      // ------------------ IF/ID ------------------
    wire [31:0] id_pc;
    wire [31:0] id_instr;

    // ------------------ ID ------------------
    wire [4:0]  rs1, rs2, rd;
    wire [31:0] rs1_data, rs2_data, id_imm;
    wire [6:0]  opcode;
    wire [2:0]  funct3;
    wire [6:0]  funct7;
    wire        reg_write, alu_src, mem_write, mem_read, branch;
    wire [1:0]  alu_op;      //粗粒度指令，确定指令类型

// ------------------ ID/EX ------------------
    wire [31:0] ex_pc, ex_rs1, ex_rs2, ex_imm;
    wire [4:0]  ex_rd, ex_rs1_addr, ex_rs2_addr;
    wire        ex_reg_write, ex_alu_src, ex_mem_write, ex_mem_read, ex_branch;
    wire [1:0]  ex_alu_op;
    wire [2:0]  ex_funct3;
    wire [6:0]  ex_funct7;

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

    // ------------------ MEM/WB ------------------
    wire [31:0] wb_alu_out, wb_mem_data, wb_data;
    wire [4:0]  wb_rd;
    wire        wb_reg_write, wb_mem_read; 

    // ------------------ 模块例化 ------------------
    pc_reg u_pc(.clk(clk), .rst_n(rst_n),
                .pc_next(pc_next), .pc(pc));

    imem   u_imem(.addr(pc[9:0]), .instr(if_instr));
                  // 只把低 10 位接给 imem
    
    if_id_reg u_if_id(.clk(clk), .rst_n(rst_n), 
                      .stall(pc_stall), .flush(branch_taken),
                      .if_pc(pc), .if_instr(if_instr),
                      .id_pc(id_pc), .id_instr(id_instr));

    // ID 级译码：字段拆分、立即数、控制信号统一由 decoder 模块产生
    decoder u_decoder(.instr(id_instr),
                      .opcode(opcode), .funct3(funct3),  .funct7(funct7),
                      .rs1(rs1), .rs2(rs2), .rd(rd),
                      .imm(id_imm),
                      .reg_write(reg_write), .alu_src(alu_src),
                      .mem_write(mem_write), .mem_read(mem_read),
                      .branch(branch), .alu_op(alu_op));

    regfile u_regfile(.clk(clk), .rst_n(rst_n), .we(wb_reg_write),
                      .rs1(rs1), .rs2(rs2), 
                      .rd(wb_rd),.wdata(wb_data),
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
                      
    // ------------------ 前递(forwarding) ------------------
    // 解决数据冒险：把后面阶段刚算出的结果直接送回 EX 的 ALU 输入，
    // 不必等它真正写回寄存器堆（写回要再等一个时钟沿）。
    // 优先级：EX/MEM（最近） > MEM/WB > 流水线寄存器里的旧值
    wire [31:0] mem_result = mem_mem_read ? mem_read_data : mem_alu_out;
                                   // 上一条若是 lw，ALU 输出是地址，真正数据是 dmem 组合读结果
    reg  [31:0] fwd_a, fwd_b, fwd_sd;

    always @(*) begin
        // ALU 第一操作数 rs1
        if (mem_reg_write && (mem_rd  != 5'd0) && (mem_rd  == ex_rs1_addr))
            fwd_a = mem_result;
        else if (wb_reg_write && (wb_rd  != 5'd0) && (wb_rd  == ex_rs1_addr))
            fwd_a = wb_data;
        else
            fwd_a = ex_rs1;

        // ALU 第二操作数 rs2（alu_src=1 时选 imm，这里的值不会被用）
        if (mem_reg_write && (mem_rd  != 5'd0) && (mem_rd  == ex_rs2_addr))
            fwd_b = mem_result;
        else if (wb_reg_write && (wb_rd  != 5'd0) && (wb_rd  == ex_rs2_addr))
            fwd_b = wb_data;
        else
            fwd_b = ex_rs2;

        // sw 要存进内存的数据 rs2
        if (mem_reg_write && (mem_rd  != 5'd0) && (mem_rd  == ex_rs2_addr))
            fwd_sd = mem_result;
        else if (wb_reg_write && (wb_rd  != 5'd0) && (wb_rd  == ex_rs2_addr))
            fwd_sd = wb_data;
        else
            fwd_sd = ex_rs2;
    end

    assign ex_alu_a      = fwd_a;
    assign ex_alu_b      = ex_alu_src ? ex_imm : fwd_b;
    assign ex_store_data = fwd_sd;

    alu u_alu(.a(ex_alu_a), .b(ex_alu_b), 
               .alu_op(ex_alu_op), 
               .funct3(ex_funct3), .funct7(ex_funct7),
               .out(ex_alu_out), .zero(zero));
               
    assign branch_taken = ex_branch && zero;     // 分支
    assign pc_next = branch_taken ? (ex_pc + ex_imm) : (pc + 4);


    ex_mem_reg u_ex_mem(
        .clk(clk), .rst_n(rst_n),
        .ex_alu_out(ex_alu_out), .ex_rs2_data(ex_store_data), 
        .ex_rd(ex_rd), .ex_reg_write(ex_reg_write), 
        .ex_mem_write(ex_mem_write), .ex_mem_read(ex_mem_read),
        .mem_alu_out(mem_alu_out), .mem_rs2_data(mem_rs2), .mem_rd(mem_rd),
        .mem_reg_write(mem_reg_write), .mem_mem_write(mem_mem_write), .mem_mem_read(mem_mem_read));
        
    // ------------------ MEM ------------------
    dmem u_dmem( .clk(clk), .we(mem_mem_write), 
                 .addr(mem_alu_out),.wdata(mem_rs2),
                 .rd_data(mem_read_data));

     // ------------------ MEM/WB ------------------
    mem_wb_reg u_mem_wb(
        .clk(clk), .rst_n(rst_n),
        .mem_alu_out(mem_alu_out), .mem_read_data(mem_read_data), .mem_rd(mem_rd),
        .mem_reg_write(mem_reg_write), .mem_mem_read(mem_mem_read),
        .wb_alu_out(wb_alu_out), .wb_mem_data(wb_mem_data), .wb_rd(wb_rd),
        .wb_reg_write(wb_reg_write), .wb_mem_read(wb_mem_read));

    // WB 数据选择
    assign wb_data = wb_mem_read ? wb_mem_data : wb_alu_out;

    // 单周期取指，不需要停顿
    assign pc_stall = 1'b0;

    // 输出：把内部信号引到顶层端口，避免综合器把逻辑全部优化掉
    assign pc_out      = pc;
    assign wb_data_out = wb_data;

endmodule
