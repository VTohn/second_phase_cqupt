module mux_data_memory( input [31:0] data_from_alu , input [31:0] data_from_memory , input mem_to_reg , output reg [31:0] data_to_regfile)
always @(*) begin
    if(mem_to_reg == 1'b1) begin
        data_to_regfile = data_from_memory;
    end else begin
        data_to_regfile = data_from_alu;
    end
end