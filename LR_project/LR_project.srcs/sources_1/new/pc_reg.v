`timescale 1ns / 1ps

// ============================================================
// 程序计数器 pc_reg（IF 取指级）：保存当前指令地址。
// rst_n 低有效复位；stall=1 冻结一拍
// ============================================================

module pc_reg(input wire        clk,
              input wire        rst_n,
              input wire        stall,
              input wire [31:0] pc_next,     // 下一拍 PC（来自 if_stage 的分支选择）

              output reg [31:0] pc
              );

    always @(posedge clk or negedge rst_n)  begin
      if(!rst_n)
         pc <= 32'h0;   //复位清零
      else if(stall) begin
         ;            //冻结一拍，保持原值
      end
      else
         pc <= pc_next;
    end
endmodule
