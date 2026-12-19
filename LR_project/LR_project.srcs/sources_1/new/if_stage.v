`timescale 1ns / 1ps

// ============================================================
// if_stage.v —— 取指级：PC 寄存器 + 指令存储器 + 分支目标选择
// 把 pc_next 的 ?: 判断封在本级内部
// stall 目前恒为 0（无 load-use 停顿），将来加停顿时在此引入端口。
// ============================================================
module if_stage(
    input  wire        clk,
    input  wire        rst_n,
    input  wire        branch_taken,
    input  wire [31:0] branch_target,

    output wire [31:0] pc,
    output wire [31:0] instr
);
    wire [31:0] pc_next;

    //MUX   分支成立跳到 EX 段算好的目标，否则顺序执行 pc+4
    assign pc_next = branch_taken ? branch_target : (pc + 4);

    pc_reg u_pc(.clk(clk), .rst_n(rst_n),
                .pc_next(pc_next), .stall(1'b0), .pc(pc));

    imem u_imem(.addr(pc[9:0]), .instr(instr));

endmodule
