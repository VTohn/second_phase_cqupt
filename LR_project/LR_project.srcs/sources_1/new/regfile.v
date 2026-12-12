`timescale 1ns / 1ps

// ===== 模块说明 =====
// 通用寄存器堆：提供两个读端口和一个写端口。
// 写入在时钟沿发生；零号寄存器应始终读为零。
// ====================

module regfile(input wire        clk,
               input wire        rst_n,

               input wire [4:0]  rs1,
               input wire [4:0]  rs2,
               input wire [4:0]  rd,

               input wire [31:0] wdata,  //来自wb
               input wire        we,

               output wire [31:0] rd1, 
               output wire [31:0] rd2
               );

    reg [31:0] rf [31:0];  

    integer i;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            for (i = 0; i < 32; i = i + 1)
                rf[i] <= 32'd0;
        end 
        else if (we) begin
            rf[rd] <= (rd == 0) ? 32'd0 : wdata;  //x0 恒为 0
        end
    end

    assign rd1 = (rs1 == 0) ? 32'd0 : rf[rs1];
    assign rd2 = (rs2 == 0) ? 32'd0 : rf[rs2];

endmodule