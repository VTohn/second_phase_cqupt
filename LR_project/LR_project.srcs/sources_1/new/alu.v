`timescale 1ns / 1ps

module alu(
        input wire [31:0] a, b,
        input wire [1:0] alu_op,
        input wire [2:0] funct3,
        input wire [6:0] funct7,

        output reg [31:0] out,
        
        output            zero
        );

    assign zero = (out == 0);

    always @(*) begin
        case (alu_op)
            2'b00: out = a + b;                 // lw / sw / addi / 分支地址计算
            2'b01: out = a - b;                 // beq 比较（产生 zero）
            2'b10: begin                        // R 型指令
                case (funct3)
                    3'b000: out = funct7[5] ? (a - b) : (a + b); // sub / add
                                                //funct7[5]为1，减法；为0，加法
                    3'b111: out = a & b;        // and
                    3'b110: out = a | b;        // or
                    default: out = 0;
                endcase
            end
            default: out = 0;
        endcase
    end
endmodule

//ALU进行ADD/SUB/AND/OR; 输出 zero,进行beq判断
