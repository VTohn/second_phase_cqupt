
module control (
    input  [6:0] opcode,
    output reg       branch,
    output reg       mem_read,
    output reg       mem_to_reg,
    output reg [4:0] alu_op,
    output reg       mem_write,
    output reg       alu_src,  // ALU 第二操作数：1=立即数，0=寄存器
    output reg       reg_write
);

always @(*) begin
    branch     = 1'b0;
    mem_read   = 1'b0;
    mem_to_reg = 1'b0;
    alu_op     = 2'b00;
    mem_write  = 1'b0;
    alu_src    = 1'b0;
    reg_write  = 1'b0;
    case (opcode)//先op译码
        7'b0110011: begin//R型指令
            reg_write = 1'b1;
            alu_src   = 1'b0;
            alu_op    = 2'b10;
        end
        7'b0010011: begin//I型指令
            reg_write = 1'b1;
            alu_src   = 1'b1;
            alu_op    = 2'b11;
        end
        7'b0000011: begin//load指令
            reg_write = 1'b1;
            mem_read  = 1'b1;
            mem_to_reg= 1'b1;
            alu_src   = 1'b1;
            alu_op    = 2'b00;
        end
        7'b0100011: begin//store指令
            mem_write = 1'b1;
            alu_src   = 1'b1;
            alu_op    = 2'b00;
        end
        7'b1100011: begin//分支指令
            branch    = 1'b1;
            alu_src   = 1'b0;
            alu_op    = 2'b01;
        end
        7'b1101111: begin//jal
            reg_write = 1'b1;
            mem_to_reg= 1'b0;
        end
        7'b1100111: begin//jalr
            reg_write = 1'b1;
            alu_src   = 1'b1;
        end
        7'b0110111: begin//lui
            reg_write = 1'b1;
            alu_src   = 1'b1;
        end
        7'b0010111: begin//auipc
            reg_write = 1'b1;
            alu_src   = 1'b1;
        end
    endcase
end

endmodule