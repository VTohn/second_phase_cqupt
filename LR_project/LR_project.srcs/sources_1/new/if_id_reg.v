`timescale 1ns / 1ps

// ============================================================
// IF/ID 级间寄存器：锁存取到的 PC 与指令；复位/分支冲刷时清零（插 NOP），stall 时冻结。
// ============================================================
module if_id_reg(
    input wire        clk, 
    input wire        rst_n, 
    input wire        stall,
    input wire        flush,          // 分支跳转时冲刷：清零本寄存器
    input wire [31:0] if_pc, 
    input wire [31:0] if_instr,

    output reg [31:0] id_pc, 
    output reg [31:0] id_instr);

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            id_pc <= 0; id_instr <= 0;
        end
        else if (flush) begin           // 跳转：丢掉已取进来的错误指令
            id_pc <= 0; id_instr <= 0;  // 清零相当于插入一条 NOP
        end
        else if (!stall) begin
            id_pc <= if_pc;
            id_instr <= if_instr;
        end
        else begin
            ;             //stall=1,冻结一拍，保持原值
        end
    end
endmodule
