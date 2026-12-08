`timescale 1ns / 1ps

module regfile(
        input clk, rst_n, we,
        input [4:0] rs1, rs2, rd,
        input [31:0] wd,
        output [31:0] rd1, rd2
        );

    reg [31:0] rf [31:0];         //32个寄存器
    integer i;

    assign rd1 = (rs1 == 0) ? 32'd0 : rf[rs1];
    assign rd2 = (rs2 == 0) ? 32'd0 : rf[rs2];

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            for (i = 0; i < 32; i = i + 1)
                rf[i] <= 32'd0;
        end else if (we) begin
            rf[rd] <= (rd == 0) ? 32'd0 : wd;   // x0 恒为 0
        end
    end

endmodule

//32 个寄存器初始化，x0 恒为 0
