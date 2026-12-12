`timescale 1ns / 1ps

module if_id_reg(
    input wire        clk, rst_n, stall, 
    input wire [31:0] if_pc, if_instr, 
    output reg [31:0] id_pc, id_instr
    );
    
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin 
            id_pc <= 0; id_instr <= 0;
        end
        else if (!stall) begin
            id_pc <= if_pc; id_insrt <= if_insrt;
        end
    end
endmodule