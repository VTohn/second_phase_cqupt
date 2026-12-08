module mux_data_memory (
    input      [31:0] data_from_alu,
    input      [31:0] data_from_memory,
    input      [31:0] pc_plus4,
    input             mem_to_reg,
    input             jump,
    output reg [31:0] data_to_regfile
);
    always @(*) begin
        if (jump) begin
            data_to_regfile = pc_plus4;//JAL/JALR写返回地址
        end else if (mem_to_reg == 1'b1) begin
            data_to_regfile = data_from_memory;//load
        end else begin
            data_to_regfile = data_from_alu;//ALU 结果
        end
    end

endmodule