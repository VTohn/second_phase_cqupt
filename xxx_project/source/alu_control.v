module alu_control (input [6:0] opcode , input [2:0] funct3 , input [6:0] funct7 , output reg [5:0] alu_control);
    always @(*) begin
        case (opcode)
            7'b0110011: begin//R
                case (funct3)
                    3'b000: alu_control = (funct7 == 7'b0000000) ? 6'b000000 : 6'b000001; // ADD/SUB
                    3'b001: alu_control = 6'b000010; // SLL
                    3'b010: alu_control = 6'b000011; // SLT
                    3'b011: alu_control = 6'b000100; // SLTU
                    3'b100: alu_control = 6'b000101; // XOR
                    3'b101: alu_control = (funct7 == 7'b0000000) ? 6'b000110 : 6'b000111; // SRL/SRA
                    3'b110: alu_control = 6'b001000; // OR
                    3'b111: alu_control = 6'b001001; // AND
                    default: alu_control = 6'bxxxxxx;
                endcase
            end
            7'b0010011: begin//I
                case (funct3)
                    3'b000: alu_control = 6'b000000; // ADDI
                    3'b001: alu_control = 6'b000010; // SLLI
                    3'b010: alu_control = 6'b000011; // SLTI
                    3'b011: alu_control = 6'b000100; // SLTIU
                    3'b101: alu_control = (funct7 == 7'b0000000) ? 6'b000110 : 6'b000111; // SRLI/SRAI
                    3'b100: alu_control = 6'b000101; // XORI
                    3'b110: alu_control = 6'b001000; // ORI
                    3'b111: alu_control = 6'b001001; // ANDI
                    default: alu_control = 6'bxxxxxx;
                endcase
            end
            default: alu_control = 6'bxxxxxx;
        endcase
    end