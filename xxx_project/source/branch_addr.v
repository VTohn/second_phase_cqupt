module branch_addr(input branch , input zero ,input [31:0] pc , input [31:0] imm ,output reg [31:0] branch_addr);

    always @(*) begin
        if(branch == 1'b1 && zero == 1'b1) begin