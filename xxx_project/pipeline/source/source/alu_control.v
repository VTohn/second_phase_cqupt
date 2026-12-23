module alu_control (
    input  [1:0] alu_op,input  [2:0] funct3,input  [6:0] funct7,output reg [5:0] alu_ctrl);
    always @(*) begin
        case (alu_op)
            // load/store：算地址
            2'b00: alu_ctrl = 6'b000000;   // ADD

            // branch：做减法比较
            2'b01: alu_ctrl = 6'b000001;   // SUB

            //R
            2'b10: begin
                case (funct3)
                    3'b000: begin
                        if (funct7 == 7'b0000001)
                            alu_ctrl = 6'b001010;                        // MUL
                        else
                            alu_ctrl = funct7[5] ? 6'b000001 : 6'b000000; // SUB/ADD
                    end
                    3'b001: alu_ctrl = 6'b000010;   // SLL
                    3'b010: alu_ctrl = 6'b000011;   // SLT
                    3'b011: alu_ctrl = 6'b000100;   // SLTU
                    3'b100: alu_ctrl = 6'b000101;   // XOR
                    3'b101: alu_ctrl = funct7[5] ? 6'b000111 : 6'b000110; // SRA/SRL
                    3'b110: alu_ctrl = 6'b001000;   // OR
                    3'b111: alu_ctrl = 6'b001001;   // AND
                    default: alu_ctrl = 6'b000000;
                endcase
            end

            //I
            2'b11: begin
                case (funct3)
                    3'b000: alu_ctrl = 6'b000000;   // ADDI
                    3'b001: alu_ctrl = 6'b000010;   // SLLI
                    3'b010: alu_ctrl = 6'b000011;   // SLTI
                    3'b011: alu_ctrl = 6'b000100;   // SLTIU
                    3'b100: alu_ctrl = 6'b000101;   // XORI
                    3'b101: alu_ctrl = funct7[5] ? 6'b000111 : 6'b000110; // SRAI/SRLI
                    3'b110: alu_ctrl = 6'b001000;   // ORI
                    3'b111: alu_ctrl = 6'b001001;   // ANDI
                    default: alu_ctrl = 6'b000000;
                endcase
            end

            default: alu_ctrl = 6'b000000;
        endcase
    end
endmodule