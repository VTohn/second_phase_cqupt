`timescale 1ns / 1ps

module if_id_reg(
    input wire        clk, rst_n, stall, 
    input wire        flush,          // 分支跳转时冲刷：清零本寄存器
    input wire [31:0] if_pc, if_instr, 
    output reg [31:0] id_pc, id_instr
    );
    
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
    end
endmodule