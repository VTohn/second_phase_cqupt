`timescale 1ns/1ps
module tb_ex_mem_reg;

reg clk;
reg rst;
reg flush;
reg hold;
reg valid_in;
reg [31:0] alu_result_in;
reg [31:0] rs2_data_in;
reg [31:0] pc_plus4_in;
reg [4:0] rd_in;
reg [2:0] funct3_in;
reg mem_read_in;
reg mem_write_in;
reg mem_to_reg_in;
reg jump_in;
reg reg_write_in;

wire valid_out;
wire [31:0] alu_result_out;
wire [31:0] rs2_data_out;
wire [31:0] pc_plus4_out;
wire [4:0] rd_out;
wire [2:0] funct3_out;
wire mem_read_out;
wire mem_write_out;
wire mem_to_reg_out;
wire jump_out;
wire reg_write_out;

ex_mem_reg ex_mem_reg_inst (
    .clk(clk),
    .rst(rst),
    .flush(flush),
    .hold(hold),
    .valid_in(valid_in),
    .alu_result_in(alu_result_in),
    .rs2_data_in(rs2_data_in),
    .pc_plus4_in(pc_plus4_in),
    .rd_in(rd_in),
    .funct3_in(funct3_in),
    .mem_read_in(mem_read_in),
    .mem_write_in(mem_write_in),
    .mem_to_reg_in(mem_to_reg_in),
    .jump_in(jump_in),
    .reg_write_in(reg_write_in),
    .valid_out(valid_out),
    .alu_result_out(alu_result_out),
    .rs2_data_out(rs2_data_out),
    .pc_plus4_out(pc_plus4_out),
    .rd_out(rd_out),
    .funct3_out(funct3_out),
    .mem_read_out(mem_read_out),
    .mem_write_out(mem_write_out),
    .mem_to_reg_out(mem_to_reg_out),
    .jump_out(jump_out),
    .reg_write_out(reg_write_out)
);

initial clk = 0;
always #5 clk = ~clk;

integer errors = 0;

task tick;
    begin
        @(posedge clk);
        #1;
    end
endtask

task expect_out;
    input e_valid;
    input [31:0] e_alu_result;
    input [31:0] e_rs2_data;
    input [31:0] e_pc_plus4;
    input [4:0] e_rd;
    input [2:0] e_funct3;
    input e_mem_read;
    input e_mem_write;
    input e_mem_to_reg;
    input e_jump;
    input e_reg_write;
    input [127:0] name;
    begin
        if (valid_out !== e_valid || alu_result_out !== e_alu_result || rs2_data_out !== e_rs2_data ||
            pc_plus4_out !== e_pc_plus4 || rd_out !== e_rd || funct3_out !== e_funct3 ||
            mem_read_out !== e_mem_read || mem_write_out !== e_mem_write || mem_to_reg_out !== e_mem_to_reg ||
            jump_out !== e_jump || reg_write_out !== e_reg_write) begin
            $display("FAIL [%0s] got: valid=%b alu=%h rs2=%h pc4=%h rd=%d f3=%b",
                     name, valid_out, alu_result_out, rs2_data_out, pc_plus4_out, rd_out, funct3_out);
            $display("   ctrl: mr=%b mw=%b m2r=%b jump=%b rw=%b",
                     mem_read_out, mem_write_out, mem_to_reg_out, jump_out, reg_write_out);
            errors = errors + 1;
        end else begin
            $display("PASS [%0s] valid=%b alu=%h", name, valid_out, alu_result_out);
        end
    end
endtask

initial begin
    rst = 0; flush = 0; hold = 0;
    valid_in = 0; alu_result_in = 0; rs2_data_in = 0; pc_plus4_in = 0; rd_in = 0; funct3_in = 0;
    mem_read_in = 0; mem_write_in = 0; mem_to_reg_in = 0; jump_in = 0; reg_write_in = 0;
    #1;
    expect_out(1'b0, 32'h0000_0000, 32'h0000_0000, 32'h0000_0000, 5'd0, 3'b000, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, "reset_async");

    rst = 1;
    valid_in = 1; alu_result_in = 32'hAAAA_5555; rs2_data_in = 32'h1234_5678; pc_plus4_in = 32'h0000_2004; rd_in = 5'd12; funct3_in = 3'b101;
    mem_read_in = 1; mem_write_in = 1; mem_to_reg_in = 1; jump_in = 1; reg_write_in = 1;
    tick;
    expect_out(1'b1, 32'hAAAA_5555, 32'h1234_5678, 32'h0000_2004, 5'd12, 3'b101, 1'b1, 1'b1, 1'b1, 1'b1, 1'b1, "load_1");

    valid_in = 0; alu_result_in = 32'h0F0F_0F0F; rs2_data_in = 32'hDEAD_BEEF; pc_plus4_in = 32'h0000_2008; rd_in = 5'd3; funct3_in = 3'b010;
    mem_read_in = 0; mem_write_in = 1; mem_to_reg_in = 0; jump_in = 0; reg_write_in = 1;
    tick;
    expect_out(1'b0, 32'h0F0F_0F0F, 32'hDEAD_BEEF, 32'h0000_2008, 5'd3, 3'b010, 1'b0, 1'b1, 1'b0, 1'b0, 1'b1, "load_2");

    hold = 1;
    valid_in = 1; alu_result_in = 32'hDEADBEEF; rs2_data_in = 32'h00000000; pc_plus4_in = 32'hCAFEBABE; rd_in = 5'd31; funct3_in = 3'b111;
    mem_read_in = 1; mem_write_in = 1; mem_to_reg_in = 1; jump_in = 1; reg_write_in = 1;
    tick;
    expect_out(1'b0, 32'h0F0F_0F0F, 32'hDEAD_BEEF, 32'h0000_2008, 5'd3, 3'b010, 1'b0, 1'b1, 1'b0, 1'b0, 1'b1, "hold_keep");

    tick;
    expect_out(1'b0, 32'h0F0F_0F0F, 32'hDEAD_BEEF, 32'h0000_2008, 5'd3, 3'b010, 1'b0, 1'b1, 1'b0, 1'b0, 1'b1, "hold_keep_2");

    hold = 0;
    valid_in = 1; alu_result_in = 32'hAAAA_5555; rs2_data_in = 32'h1234_5678; pc_plus4_in = 32'h0000_2004; rd_in = 5'd12; funct3_in = 3'b101;
    mem_read_in = 1; mem_write_in = 1; mem_to_reg_in = 1; jump_in = 1; reg_write_in = 1;
    tick;
    expect_out(1'b1, 32'hAAAA_5555, 32'h1234_5678, 32'h0000_2004, 5'd12, 3'b101, 1'b1, 1'b1, 1'b1, 1'b1, 1'b1, "load_after_hold");

    flush = 1; valid_in = 0; alu_result_in = 32'h11111111;
    tick;
    expect_out(1'b0, 32'hAAAA_5555, 32'h1234_5678, 32'h0000_2004, 5'd12, 3'b101, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, "flush_ctrl0");

    hold = 1;
    tick;
    expect_out(1'b0, 32'hAAAA_5555, 32'h1234_5678, 32'h0000_2004, 5'd12, 3'b101, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, "flush_beats_hold");

    flush = 0; hold = 0;
    valid_in = 1; alu_result_in = 32'h0000_0001; rs2_data_in = 32'h0000_0002; pc_plus4_in = 32'h0000_0004; rd_in = 5'd1; funct3_in = 3'b001;
    mem_read_in = 1; mem_write_in = 0; mem_to_reg_in = 1; jump_in = 0; reg_write_in = 1;
    tick;
    expect_out(1'b1, 32'h0000_0001, 32'h0000_0002, 32'h0000_0004, 5'd1, 3'b001, 1'b1, 1'b0, 1'b1, 1'b0, 1'b1, "load_after_flush");

    alu_result_in = 32'hFFFFFFFF;
    #1;
    expect_out(1'b1, 32'h0000_0001, 32'h0000_0002, 32'h0000_0004, 5'd1, 3'b001, 1'b1, 1'b0, 1'b1, 1'b0, 1'b1, "before_edge_hold");

    rst = 0;
    #1;
    expect_out(1'b0, 32'h0000_0000, 32'h0000_0000, 32'h0000_0000, 5'd0, 3'b000, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, "async_reset2");

    if (errors == 0)
        $display("ALL TESTS PASSED");
    else
        $display("%0d TEST(S) FAILED", errors);

    $finish;
end

endmodule