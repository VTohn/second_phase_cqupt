`timescale 1ns / 1ps

module pc_reg(
        input clk, rst_n, 
        input [31:0] pc_next,
        output reg [31:0] pc
        );
        
    always @(posedge clk or negedge rst_n)  begin
        if (!rst_n) pc <= 32'h0;
        else pc <= pc_next;
    end
endmodule

//	PC：复位清零、分支跳转、pc +4