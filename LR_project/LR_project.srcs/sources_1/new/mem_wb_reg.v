`timescale 1ns / 1ps

module mem_wb_reg(
    input clk, rst_n,
    input [31:0] mem_alu_out, mem_read_data,
    input [4:0] mem_rd,
    input mem_reg_write, mem_mem_read,
    output reg [31:0] wb_alu_out, wb_mem_data,
    output reg [4:0] wb_rd,
    output reg wb_reg_write, wb_mem_read
    );

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            wb_alu_out <= 0; 
            wb_mem_data <= 0; 
            wb_rd <= 0;
            wb_reg_write <= 0; 
            wb_mem_read <= 0;
        end else begin
            wb_alu_out <= mem_alu_out; 
            wb_mem_data <= mem_read_data; 
            wb_rd <= mem_rd;
            wb_reg_write <= mem_reg_write; 
            wb_mem_read <= mem_mem_read;
        end
    end
endmodule