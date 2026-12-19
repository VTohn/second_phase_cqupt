`timescale 1ns / 1ps
`include "define.v"

// ============================================================
// ALU ：alu_op 选大类，R/I 型再由 funct3/funct7 细分。
// ============================================================

module alu(
        input wire [31:0] a, b,
        input wire [2:0] alu_op,
        input wire [2:0] funct3,
        input wire [6:0] funct7,

        output reg [31:0] out,

        output            zero
        );

    assign zero = (out == 0);     //供 beq 分支判断使用

    always @(*) begin
        case (alu_op)
            `addr_type: out = a + b;              // lw/sw 地址、分支目标计算
            `B_type: out = a - b;               // beq 比较（产生 zero）

            `R_type: begin                        // R 型指令
                case (funct3)
                    //算术
                    3'b000: out = funct7[5] ? (a - b) : (a + b); // sub / add
                                                //funct7[5]为1，减法；为0，加法

                    //逻辑
                    3'b111: out = a & b;        // and
                    3'b110: out = a | b;        // or
                    3'b100: out = a ^ b;        // xor

                    //比较
                    3'b010: out = ($signed(a) < $signed(b)) ? 32'd1 : 32'd0; //slt
                    //$signed:强制类型转换
                    3'b011: out = (a<b) ? 32'd1 : 32'd0; //sltu

                    //移位
                    3'b001: out = a << b[4:0]; //sll
                    3'b101: begin
                        if (funct7[5])
                            out = $signed(a) >>> b[4:0]; //sra: funct7[5]=1算术右移
                        else
                            out = a >> b[4:0]; //srl
                    end
                    default: out = 32'd0;
                endcase
            end

            `I_type: begin                       // I 型运算指令
                case (funct3)
                    //算术
                    3'b000: out = a + b;                                      // addi

                    //比较
                    3'b010: out = ($signed(a) < $signed(b)) ? 32'd1 : 32'd0;   // slti  有符号小于
                    3'b011: out = (a < b) ? 32'd1 : 32'd0;                    // sltiu 无符号小于

                    //逻辑
                    3'b100: out = a ^ b;                                      // xori  按位异或
                    3'b110: out = a | b;                                      // ori   按位或
                    3'b111: out = a & b;                                      // andi  按位与

                    //移位
                    3'b001: out = a << b[4:0];                                // slli  移位量=立即数低5位
                    3'b101: begin
                        if (funct7[5])
                            out = $signed(a) >>> b[4:0]; // srai :funct7[5]=1算术右移
                        else
                            out = a >> b[4:0]; // srli
                    end
                    default: out = 32'd0;
                endcase
            end
            default: out = 32'd0;
        endcase
    end
endmodule
