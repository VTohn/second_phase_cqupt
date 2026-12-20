module if_id_reg (
    input wire [31:0] instr_in,
    input wire [31:0] pc_in,
    input wire clk,
    input wire rst,
    input wire flush,
    input wire hold,
    output reg valid,
    output reg [31:0] instr_out,
    output reg [31:0] pc_out
);

always @(posedge clk or negedge rst) begin
    if(!rst)begin
        valid <= 1'b0;
        pc_out <= 32'b0;
        instr_out <= 32'b0;
    end
    else if (flush) begin
        valid <= 1'b0;//这一拍进来的指令作废
    end
    else if (!hold) begin//保持
        valid <= 1'b1;
        pc_out <= pc_in;
        instr_out <= instr_in;
    end
end
endmodule