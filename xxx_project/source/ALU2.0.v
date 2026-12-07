module alu (input [5:0] alu_control , input [31:0] rs1_data , input [31:0]alu_input , output reg [31:0] alu_output , output reg zero);
    always @(*) begin
        case (opcode)
            7'b0110011: begin//R
                case (alu_control)
                    6'b000000: alu_output = rs1_data + alu_input; // ADD
                    6'b000001: alu_output = rs1_data - alu_input; // SUB
                    6'b000010: alu_output = rs1_data << alu_input[4:0]; // SLL
                    6'b000011: alu_output = ($signed(rs1_data) < $signed(alu_input)) ? 32'b1 : 32'b0; // SLT
                    6'b000100: alu_output = (rs1_data < alu_input) ? 32'b1 : 32'b0; // SLTU
                    6'b000101: alu_output = rs1_data ^ alu_input; // XOR
                    6'b000110: alu_output = rs1_data >> alu_input[4:0]; // SRL
                    6'b000111: alu_output = $signed(rs1_data) >>> alu_input[4:0]; // SRA
                    6'b001000: alu_output = rs1_data | alu_input; // OR
                    6'b001001: alu_output = rs1_data & alu_input; // AND
                    default:   alu_output = 32'b0;
                endcase
            7'b0010011: begin//I
                case (alu_control)
                    6'b000000: alu_output = rs1_data + alu_input; // ADDI
                    6'b000010: alu_output = rs1_data << alu_input[4:0]; // SLLI
                    6'b000011: alu_output = ($signed(rs1_data) < $signed(alu_input)) ? 32'b1 : 32'b0; // SLTI
                    6'b000100: alu_output = (rs1_data < alu_input) ? 32'b1 : 32'b0; // SLTIU
                    6'b000110: alu_output = rs1_data >> alu_input[4:0]; // SRLI
                    6'b000111: alu_output = $signed(rs1_data) >>> alu_input[4:0]; // SRAI
                    6'b000101: alu_output = rs1_data ^ alu_input; // XORI
                    6'b001000: alu_output = rs1_data | alu_input; // ORI
                    6'b001001: alu_output = rs1_data & alu_input; // ANDI
                    default:   alu_output = 32'b0;
                endcase
            end
        zero = (alu_output == 32'b0) ? 1'b1 : 1'b0;
    end