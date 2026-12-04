`include "defines.vh"

module ALU_control (
    input  [6:0] opcode,
    input  [2:0] funct3,
    input  [6:0] funct7,
    output reg [5:0] alu_control
);

always @(*) begin
    alu_control = 6'b111111;

    case (opcode)
        7'b0110111: alu_control = `LUI;
        7'b0010111: alu_control = `AUIPC;
        7'b1101111: alu_control = `JAL;
        7'b1100111: alu_control = `JALR;

        7'b0000011: begin
            case (funct3)
                3'b000: alu_control = `LB;
                3'b001: alu_control = `LH;
                3'b010: alu_control = `LW;
                3'b100: alu_control = `LBU;
                3'b101: alu_control = `LHU;
                default: alu_control = 6'b111111;
            endcase
        end

        7'b0100011: begin
            case (funct3)
                3'b000: alu_control = `SB;
                3'b001: alu_control = `SH;
                3'b010: alu_control = `SW;
                default: alu_control = 6'b111111;
            endcase
        end

        7'b1100011: begin
            case (funct3)
                3'b000: alu_control = `BEQ;
                3'b001: alu_control = `BNE;
                3'b100: alu_control = `BLT;
                3'b101: alu_control = `BGE;
                3'b110: alu_control = `BLTU;
                3'b111: alu_control = `BGEU;
                default: alu_control = 6'b111111;
            endcase
        end

        7'b0010011: begin
            case (funct3)
                3'b000: alu_control = `ADDI;
                3'b010: alu_control = `SLTI;
                3'b011: alu_control = `SLTIU;
                3'b100: alu_control = `XORI;
                3'b110: alu_control = `ORI;
                3'b111: alu_control = `ANDI;
                3'b001: alu_control =
                    (funct7 == 7'b0000000) ? `SLLI : 6'b111111;
                3'b101: begin
                    case (funct7)
                        7'b0000000: alu_control = `SRLI;
                        7'b0100000: alu_control = `SRAI;
                        default: alu_control = 6'b111111;
                    endcase
                end
                default: alu_control = 6'b111111;
            endcase
        end

        7'b0110011: begin
            case (funct3)
                3'b000: begin
                    case (funct7)
                        7'b0000000: alu_control = `ADD;
                        7'b0100000: alu_control = `SUB;
                        default: alu_control = 6'b111111;
                    endcase
                end
                3'b001: alu_control =
                    (funct7 == 7'b0000000) ? `SLL : 6'b111111;
                3'b010: alu_control =
                    (funct7 == 7'b0000000) ? `SLT : 6'b111111;
                3'b011: alu_control =
                    (funct7 == 7'b0000000) ? `SLTU : 6'b111111;
                3'b100: alu_control =
                    (funct7 == 7'b0000000) ? `XOR : 6'b111111;
                3'b101: begin
                    case (funct7)
                        7'b0000000: alu_control = `SRL;
                        7'b0100000: alu_control = `SRA;
                        default: alu_control = 6'b111111;
                    endcase
                end
                3'b110: alu_control =
                    (funct7 == 7'b0000000) ? `OR : 6'b111111;
                3'b111: alu_control =
                    (funct7 == 7'b0000000) ? `AND : 6'b111111;
                default: alu_control = 6'b111111;
            endcase
        end

        default: alu_control = 6'b111111;
    endcase
end

endmodule