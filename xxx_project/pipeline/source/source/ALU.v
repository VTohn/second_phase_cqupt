module alu (
    input  [5:0]  alu_ctrl,input  [31:0] rs1_data,input  [31:0] alu_input,output reg [31:0] alu_output ,output zero);
    always @(*) begin
        case (alu_ctrl)
            6'b000000: alu_output = rs1_data + alu_input;   // ADD
            6'b000001: alu_output = rs1_data - alu_input;   // SUB
            6'b000010: alu_output = rs1_data << alu_input[4:0];  // SLL
            6'b000011: alu_output = ($signed(rs1_data) < $signed(alu_input)) ? 32'd1 : 32'd0; // SLT
            6'b000100: alu_output = (rs1_data < alu_input) ? 32'd1 : 32'd0;     // SLTU
            6'b000101: alu_output = rs1_data ^ alu_input;   // XOR
            6'b000110: alu_output = rs1_data >> alu_input[4:0];  // SRL
            6'b000111: alu_output = $signed(rs1_data) >>> alu_input[4:0]; // SRA
            6'b001000: alu_output = rs1_data | alu_input;   // OR
            6'b001001: alu_output = rs1_data & alu_input;   // AND
            6'b001010: alu_output = rs1_data * alu_input;  // MUL
            default:   alu_output = 32'd0;
        endcase
    end
    assign zero = (alu_output == 32'd0);
endmodule