`timescale 1ns / 1ps

// ===== 模块说明 =====
// 程序计数器：保存当前指令地址。
// rst_n 为低有效复位；
// ====================

module pc_reg(input wire        clk,
              input wire        rst_n, 
              input wire [31:0] pc_next,     //来自top 67行
              output reg [31:0] pc
             );
        
    always @(posedge clk or negedge rst_n)  begin
        if (!rst_n) 
           pc <= 32'h0;   //复位清零
        else 
           pc <= pc_next;
    end
endmodule