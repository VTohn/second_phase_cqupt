module pc_src (input [31:0] pc,input [31:0] imm,input [31:0] alu_output,input jump,input jump_reg,input branch_taken, output reg [31:0] next_pc);


wire [31:0] pc_plus4    = pc + 32'd4;
wire [31:0] pc_plus_imm = pc + imm;                      // JAL / B 型
wire [31:0] jalr_target = alu_output & {{31{1'b1}},1'b0};    // JALR

    always @(*) begin
        if (jump_reg)            next_pc = jalr_target;   //JALR 优先
        else if (jump)           next_pc = pc_plus_imm;   //JAL
        else if (branch_taken)   next_pc = pc_plus_imm;   //B
        else                     next_pc = pc_plus4;      //顺序执行
    end

endmodule