module control (
    input  [6:0] opcode,
    output reg       branch,
    output reg       mem_read,
    output reg       mem_to_reg,
    output reg [1:0] alu_op,      // 00=ADD 01=SUB 10=R型 11=I型
    output reg       mem_write,
    output reg       alu_src,
    output reg       reg_write,
    output reg       jump,        // 1=发生跳转
    output reg       jump_reg     // 1=JALR 0=JAL
);
    always @(*) begin
        branch     = 1'b0;
        mem_read   = 1'b0;
        mem_to_reg = 1'b0;
        alu_op     = 2'b00;
        mem_write  = 1'b0;
        alu_src    = 1'b0;
        reg_write  = 1'b0;
        jump       = 1'b0;
        jump_reg   = 1'b0;

        case (opcode)
            7'b0110011: begin              // R 型
                reg_write = 1'b1;
                alu_src   = 1'b0;
                alu_op    = 2'b10;
            end
            7'b0010011: begin              // I 型
                reg_write = 1'b1;
                alu_src   = 1'b1;
                alu_op    = 2'b11;
            end
            7'b0000011: begin              // load
                reg_write  = 1'b1;
                mem_read   = 1'b1;
                mem_to_reg = 1'b1;
                alu_src    = 1'b1;
                alu_op     = 2'b00;        // ADD 算地址
            end
            7'b0100011: begin              // store
                mem_write = 1'b1;
                alu_src   = 1'b1;
                alu_op    = 2'b00;         // ADD 算地址
            end
            7'b1100011: begin              // branch
                branch  = 1'b1;
                alu_src = 1'b0;
                alu_op  = 2'b01;           // SUB 比较
            end
            7'b1101111: begin              // jal
                reg_write = 1'b1;
                jump      = 1'b1;
                jump_reg  = 1'b0;
                alu_op    = 2'b00;
            end
            7'b1100111: begin              // jalr
                reg_write = 1'b1;
                alu_src   = 1'b1;          // rs1 + imm
                jump      = 1'b1;
                jump_reg  = 1'b1;
                alu_op    = 2'b00;
            end
            7'b0110111: begin              // lui
                reg_write = 1'b1;
                alu_src   = 1'b1;
                alu_op    = 2'b00;
            end
            7'b0010111: begin              // auipc
                reg_write = 1'b1;
                alu_src   = 1'b1;
                alu_op    = 2'b00;
            end
        endcase
    end
endmodule