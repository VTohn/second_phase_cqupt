module mux_register_alu (input [31:0] reg_data, input [31:0] imm_data, input alu_src, output reg [31:0] ALU_input);

always @(*) begin
        if (alu_src) begin
            ALU_input = imm_data; //选择立即数作为ALU输入
            end else begin
            ALU_input = reg_data; //选择寄存器数据作为ALU输入
        end
    end
endmodule
