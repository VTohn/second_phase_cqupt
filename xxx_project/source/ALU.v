`include "defines_.vh"
module ALU(input [31:0] ALU_input , rs1_data , input [5:0] alu_control , output reg [31:0] ALU_output , output reg zero);
    always @(*) begin
        case (alu_control)
            ADD: ALU_output = rs1_data + ALU_input;
            SUB: ALU_output = rs1_data - ALU_input;
            SLL: ALU_output = rs1_data << ALU_input[4:0];
            SLT: ALU_output = ($signed(rs1_data) < $signed(ALU_input)) ? 32'b1 : 32'b0;
            SLTU: ALU_output = (rs1_data < ALU_input) ? 32'b1 : 32'b0;
            XOR: ALU_output = rs1_data ^ ALU_input;
            SRL: ALU_output = rs1_data >> ALU_input[4:0];
            SRA: ALU_output = $signed(rs1_data) >>> ALU_input[4:0];
            OR: ALU_output = rs1_data | ALU_input;
            AND: ALU_output = rs1_data & ALU_input;
            default: ALU_output = 32'b0;
            endcase
        zero = (ALU_output == 32'b0) ? 1'b1 : 1'b0;
    end
endmodule