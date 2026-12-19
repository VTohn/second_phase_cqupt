module mem_wb_reg(
    input wire clk,
    input wire rst,
    input wire flush,
    input wire hold,

    input wire valid_in,
    input wire [31:0] wb_data_in,
    input wire [4:0] rd_addr_in,
    input wire reg_write_in,

    output reg valid_out,
    output reg [31:0] wb_data_out,
    output reg [4:0] rd_addr_out,
    output reg reg_write_out
);
always @(posedge clk or negedge rst)begin
    if (!rst) begin
        valid_out <= 1'b0;
        wb_data_out <= 32'b0;
        rd_addr_out <= 5'b0;
        reg_write_out <= 1'b0;
    end
    else if (flush) begin
        valid_out <= 1'b0;
        reg_write_out <= 1'b0;
    end
    else if (!hold) begin
        valid_out <= valid_in;
        wb_data_out <= wb_data_in;
        rd_addr_out <= rd_addr_in;
        reg_write_out <= reg_write_in;
    end
end
endmodule