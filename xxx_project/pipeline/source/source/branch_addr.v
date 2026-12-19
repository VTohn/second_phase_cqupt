module branch_addr (
    input        branch,
    input [2:0]  funct3,
    input [31:0] rs1_data, rs2_data, pc, imm,
    output reg [31:0] branch_addr,// 跳转目标 = pc + imm
    output reg        branch_taken// 是否跳转
);
reg cmp;//用于分支判断的结果

always @(*) begin
    case(funct3)
        3'b000: cmp = (rs1_data == rs2_data); // BEQ
        3'b001: cmp = (rs1_data != rs2_data); // BNE
        3'b100: cmp = ($signed(rs1_data) < $signed(rs2_data)); // BLT
        3'b101: cmp = ($signed(rs1_data) >= $signed(rs2_data)); // BGE
        3'b110: cmp = (rs1_data < rs2_data); // BLTU
        3'b111: cmp = (rs1_data >= rs2_data); // BGEU
        default: cmp = 0;
    endcase
    branch_taken = branch & cmp;
    branch_addr = pc + imm;
end
endmodule
