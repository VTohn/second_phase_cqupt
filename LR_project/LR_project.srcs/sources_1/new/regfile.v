`timescale 1ns / 1ps

// ============================================================
// 通用寄存器堆 regfile：两个读端口（rs1/rs2）+ 一个写端口（rd）
// 时钟上升沿写入；含 WB->ID 同拍旁路
// ============================================================

module regfile(input wire        clk,
               input wire        rst_n,

               input wire [4:0]  rs1,
               input wire [4:0]  rs2,
               input wire [4:0]  rd,

               input wire [31:0] wdata,  //来自wb
               input wire        we,     //来自wb

               output wire [31:0] rd1,  //read data 1
               output wire [31:0] rd2   //read data 2
               );

    reg [31:0] rf [31:0];    //32个32位宽的寄存器

    integer i;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            for (i = 0; i < 32; i = i + 1)
                rf[i] <= 32'd0;
        end
        else if (we) begin
            rf[rd] <= (rd == 0) ? 32'd0 : wdata;
            //x0 恒为 0 , 永远不能被写入
        end
    end

    // ============== 读端口旁路（bypass）逻辑 ==============
    // WB->ID 同拍旁路：本周期写入的值，本周期读后面就能看到；
    // 否则之后的第 3 条指令会读到旧值。
    assign rd1 = (we && (rd != 5'd0) && (rd == rs1)) ? wdata :
                 ((rs1 == 5'd0) ? 32'd0 : rf[rs1]);
    assign rd2 = (we && (rd != 5'd0) && (rd == rs2)) ? wdata :
                 ((rs2 == 5'd0) ? 32'd0 : rf[rs2]);

endmodule
