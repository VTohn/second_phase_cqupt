module pc (
    input clk, 
    input rst,
    input pc_write, 
    input [31:0] pc_next, 
    output reg [31:0] pc_out
    );

    always @(posedge clk or negedge rst) begin
        if (!rst)begin
            pc_out <= 32'b0;
        end     
        else if (pc_write) begin
            pc_out <= pc_next;
        end
    end
endmodule