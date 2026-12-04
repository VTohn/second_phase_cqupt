`include "defines_.vh"
module ALU_control (input [6:0] opcode, input [2:0] funct3, input [6:0] funct7 , output reg [5:0] alu_control]);

always @(*) begin//产生ALU操作码
    case (opcode)
        7'b1100011: ALU_op = 2'b01; //B型指令(beq,bne,blt,bge,bltu,bgeu)
        7'b0010011: ALU_op = 2'b11; //I型指令(addi,slti,sltiu,xori,ori,andi,slli,srli,srai)
        7'b0000011,
        7'b0100011: ALU_op = 2'b00; //load/store指令
        7'b0110011: ALU_op = 2'b10; //R型指令(add,sub,sll,slt,sltu,xor,srl,sra,or,and)
        endcase
    end

always @(*)begin
    case (ALU_op)
        2'b00:case (opcode)//操作码细分load/store指令
            7'b0000011:case (funct3)//losd指令
                            3'b000: alu_control = `LB;
                            3'b001: alu_control = `LH;
                            3'b010: alu_control = `LW;
                            3'b100: alu_control = `LBU;
                            3'b101: alu_control = `LHU;
                        endcase;
            7'b0100011:case (funct3)//store指令
                            3'b000: alu_control = `SB;
                            3'b001: alu_control = `SH;
                            3'b010: alu_control = `SW;
        2'b01:case (funct3)
            3'b000:alu_control = `BEQ;//beq指令
            3'b001:alu_control = `BNE;//bne指令
            3'b100:alu_control = `BLT;//blt指令
            3'b101:alu_control = `BGE;//bge指令
            3'b110:alu_control = `BLTU;//bltu指令
            3'b111:alu_control = `BGEU;//begu指令
            endcase;
        2'b10:case(funct3)
            3'b000: case(funct7)//区分ADD/SUB
                        7'b0000000:alu_control = `ADD;
                        7'b0100000:alu_control = `SUB;
                    endcase;
            3'b001: alu_control = `SLL;
            3'b010: alu_control = `SLT;
            3'b011: alu_control = `SLTU;
            3'b100: alu_control = `XOR; 
            3'b101: case(funct7)//区分SRL/SRA
                        7'b0000000:alu_control = `SRL;
                        7'b0100000:alu_contril = `SRA;
                    endcase;
            3'b110: alu_control = `OR;
            3'b111: alu_control = `AND;
            endcase;
        2'b11:case(funct3)
            3'b000: alu_control = `ADDI;
            3'b010: alu_control = `SLTI;
            3'b011: alu_control = `SLTIU;
            3'b100: alu_control = `XORI;
            3'b110: alu_control = `ORI;
            3'b111: alu_control = `ANDI;
            3'b001: alu_control = `SLLI;
            3'b101: case(funct7)//区分SRLI/SRAI
                        7'b0000000:alu_control = `SRLI;
                        7'b0100000:alu_control = `SRAI;
                        endcase;
            endcase
    endcase
end
endmodule



                        

            
        
        