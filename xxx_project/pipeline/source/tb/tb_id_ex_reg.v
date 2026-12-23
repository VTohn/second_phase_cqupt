`timescale 1ns/1ps
module tb_id_ex_reg;

reg clk;
reg rst;
reg flush;
reg hold;
reg valid_in;
reg [31:0] pc_in;
reg [31:0] pc_plus4_in;
reg [31:0] rs1_data_in;
reg [31:0] rs2_data_in;
reg [31:0] imm_in;
reg [4:0] rs1_addr_in;
reg [4:0] rs2_addr_in;
reg [4:0] rd_addr_in;
reg [2:0] funct3_in;
reg [6:0] funct7_in;
reg [6:0] opcode_in;
reg branch_in;
reg mem_read_in;
reg mem_write_in;
reg mem_to_reg_in;
reg alu_src_in;
reg reg_write_in;
reg jump_in;
reg jump_reg_in;
reg [1:0] alu_op_in;

wire valid_out;
wire [31:0] pc_out;
wire [31:0] pc_plus4_out;
wire [31:0] rs1_data_out;
wire [31:0] rs2_data_out;
wire [31:0] imm_out;
wire [4:0] rs1_addr_out;
wire [4:0] rs2_addr_out;
wire [4:0] rd_addr_out;
wire [2:0] funct3_out;
wire [6:0] funct7_out;
wire [6:0] opcode_out;
wire branch_out;
wire mem_read_out;
wire mem_write_out;
wire mem_to_reg_out;
wire alu_src_out;
wire reg_write_out;
wire jump_out;
wire jump_reg_out;
wire [1:0] alu_op_out;

id_ex_reg id_ex_reg_inst (
    .clk(clk),
    .rst(rst),
    .flush(flush),
    .hold(hold),
    .valid_in(valid_in),
    .pc_in(pc_in),
    .pc_plus4_in(pc_plus4_in),
    .rs1_data_in(rs1_data_in),
    .rs2_data_in(rs2_data_in),
    .imm_in(imm_in),
    .rs1_addr_in(rs1_addr_in),
    .rs2_addr_in(rs2_addr_in),
    .rd_addr_in(rd_addr_in),
    .funct3_in(funct3_in),
    .funct7_in(funct7_in),
    .opcode_in(opcode_in),
    .branch_in(branch_in),
    .mem_read_in(mem_read_in),
    .mem_write_in(mem_write_in),
    .mem_to_reg_in(mem_to_reg_in),
    .alu_src_in(alu_src_in),
    .reg_write_in(reg_write_in),
    .jump_in(jump_in),
    .jump_reg_in(jump_reg_in),
    .alu_op_in(alu_op_in),
    .valid_out(valid_out),
    .pc_out(pc_out),
    .pc_plus4_out(pc_plus4_out),
    .rs1_data_out(rs1_data_out),
    .rs2_data_out(rs2_data_out),
    .imm_out(imm_out),
    .rs1_addr_out(rs1_addr_out),
    .rs2_addr_out(rs2_addr_out),
    .rd_addr_out(rd_addr_out),
    .funct3_out(funct3_out),
    .funct7_out(funct7_out),
    .opcode_out(opcode_out),
    .branch_out(branch_out),
    .mem_read_out(mem_read_out),
    .mem_write_out(mem_write_out),
    .mem_to_reg_out(mem_to_reg_out),
    .alu_src_out(alu_src_out),
    .reg_write_out(reg_write_out),
    .jump_out(jump_out),
    .jump_reg_out(jump_reg_out),
    .alu_op_out(alu_op_out)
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
    input [31:0] e_pc;
    input [31:0] e_pc_plus4;
    input [31:0] e_rs1_data;
    input [31:0] e_rs2_data;
    input [31:0] e_imm;
    input [4:0] e_rs1_addr;
    input [4:0] e_rs2_addr;
    input [4:0] e_rd_addr;
    input [2:0] e_funct3;
    input [6:0] e_funct7;
    input [6:0] e_opcode;
    input e_branch;
    input e_mem_read;
    input e_mem_write;
    input e_mem_to_reg;
    input e_alu_src;
    input e_reg_write;
    input e_jump;
    input e_jump_reg;
    input [1:0] e_alu_op;
    input [127:0] name;
    begin
        if (valid_out !== e_valid || pc_out !== e_pc || pc_plus4_out !== e_pc_plus4 ||
            rs1_data_out !== e_rs1_data || rs2_data_out !== e_rs2_data || imm_out !== e_imm ||
            rs1_addr_out !== e_rs1_addr || rs2_addr_out !== e_rs2_addr || rd_addr_out !== e_rd_addr ||
            funct3_out !== e_funct3 || funct7_out !== e_funct7 || opcode_out !== e_opcode ||
            branch_out !== e_branch || mem_read_out !== e_mem_read || mem_write_out !== e_mem_write ||
            mem_to_reg_out !== e_mem_to_reg || alu_src_out !== e_alu_src || reg_write_out !== e_reg_write ||
            jump_out !== e_jump || jump_reg_out !== e_jump_reg || alu_op_out !== e_alu_op) begin
            $display("FAIL [%0s] got: valid=%b pc=%h pc4=%h rs1d=%h rs2d=%h imm=%h",
                     name, valid_out, pc_out, pc_plus4_out, rs1_data_out, rs2_data_out, imm_out);
            $display("   rs1a=%d rs2a=%d rd=%d f3=%b f7=%b op=%b",
                     rs1_addr_out, rs2_addr_out, rd_addr_out, funct3_out, funct7_out, opcode_out);
            $display("   ctrl: b=%b mr=%b mw=%b m2r=%b as=%b rw=%b j=%b jr=%b aluop=%b",
                     branch_out, mem_read_out, mem_write_out, mem_to_reg_out, alu_src_out,
                     reg_write_out, jump_out, jump_reg_out, alu_op_out);
            errors = errors + 1;
        end else begin
            $display("PASS [%0s] valid=%b pc=%h", name, valid_out, pc_out);
        end
    end
endtask

initial begin
    rst = 0; flush = 0; hold = 0;
    valid_in = 0;
    pc_in = 0; pc_plus4_in = 0;
    rs1_data_in = 0; rs2_data_in = 0; imm_in = 0;
    rs1_addr_in = 0; rs2_addr_in = 0; rd_addr_in = 0;
    funct3_in = 0; funct7_in = 0; opcode_in = 0;
    branch_in = 0; mem_read_in = 0; mem_write_in = 0; mem_to_reg_in = 0;
    alu_src_in = 0; reg_write_in = 0; jump_in = 0; jump_reg_in = 0; alu_op_in = 0;
    // 复位：所有输出清 0
    #1;
    expect_out(1'b0, 32'h0000_0000, 32'h0000_0000, 32'h0000_0000, 32'h0000_0000,
               32'h0000_0000, 5'd0, 5'd0, 5'd0, 3'b000, 7'b0000000, 7'b0000000,
               1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 2'b00, "reset_async");
    // 释放复位，装载第一组数据（valid=1，控制信号全 1）
    rst = 1;
    valid_in = 1;
    pc_in = 32'h0000_1000; pc_plus4_in = 32'h0000_1004;
    rs1_data_in = 32'h1234_5678; rs2_data_in = 32'h9ABC_DEF0; imm_in = 32'hFFFF_FFFC;
    rs1_addr_in = 5'd5; rs2_addr_in = 5'd6; rd_addr_in = 5'd7;
    funct3_in = 3'b010; funct7_in = 7'b0100000; opcode_in = 7'b0110011;
    branch_in = 1; mem_read_in = 1; mem_write_in = 1; mem_to_reg_in = 1;
    alu_src_in = 1; reg_write_in = 1; jump_in = 1; jump_reg_in = 1; alu_op_in = 2'b11;
    tick;
    expect_out(1'b1, 32'h0000_1000, 32'h0000_1004, 32'h1234_5678, 32'h9ABC_DEF0,
               32'hFFFF_FFFC, 5'd5, 5'd6, 5'd7, 3'b010, 7'b0100000, 7'b0110011,
               1'b1, 1'b1, 1'b1, 1'b1, 1'b1, 1'b1, 1'b1, 1'b1, 2'b11, "load_1");
    // 装载第二组数据（valid=0）
    valid_in = 0;
    pc_in = 32'h0000_1008; pc_plus4_in = 32'h0000_100C;
    rs1_data_in = 32'h0A0B_0C0D; rs2_data_in = 32'h1122_3344; imm_in = 32'h0000_0008;
    rs1_addr_in = 5'd1; rs2_addr_in = 5'd2; rd_addr_in = 5'd3;
    funct3_in = 3'b001; funct7_in = 7'b0000001; opcode_in = 7'b1100011;
    branch_in = 0; mem_read_in = 1; mem_write_in = 0; mem_to_reg_in = 0;
    alu_src_in = 1; reg_write_in = 0; jump_in = 1; jump_reg_in = 0; alu_op_in = 2'b01;
    tick;
    expect_out(1'b0, 32'h0000_1008, 32'h0000_100C, 32'h0A0B_0C0D, 32'h1122_3344,
               32'h0000_0008, 5'd1, 5'd2, 5'd3, 3'b001, 7'b0000001, 7'b1100011,
               1'b0, 1'b1, 1'b0, 1'b0, 1'b1, 1'b0, 1'b1, 1'b0, 2'b01, "load_2");
    // hold=1：输入乱改，输出保持
    hold = 1;
    valid_in = 1;
    pc_in = 32'hDEAD_BEEF; pc_plus4_in = 32'hCAFE_BABE;
    rs1_data_in = 32'h0000_0000; rs2_data_in = 32'h0000_0000; imm_in = 32'h0000_0000;
    rs1_addr_in = 5'd31; rs2_addr_in = 5'd30; rd_addr_in = 5'd29;
    funct3_in = 3'b111; funct7_in = 7'b1111111; opcode_in = 7'b1111111;
    branch_in = 1; mem_read_in = 1; mem_write_in = 1; mem_to_reg_in = 1;
    alu_src_in = 1; reg_write_in = 1; jump_in = 1; jump_reg_in = 1; alu_op_in = 2'b11;
    tick;
    expect_out(1'b0, 32'h0000_1008, 32'h0000_100C, 32'h0A0B_0C0D, 32'h1122_3344,
               32'h0000_0008, 5'd1, 5'd2, 5'd3, 3'b001, 7'b0000001, 7'b1100011,
               1'b0, 1'b1, 1'b0, 1'b0, 1'b1, 1'b0, 1'b1, 1'b0, 2'b01, "hold_keep");
    tick;
    expect_out(1'b0, 32'h0000_1008, 32'h0000_100C, 32'h0A0B_0C0D, 32'h1122_3344,
               32'h0000_0008, 5'd1, 5'd2, 5'd3, 3'b001, 7'b0000001, 7'b1100011,
               1'b0, 1'b1, 1'b0, 1'b0, 1'b1, 1'b0, 1'b1, 1'b0, 2'b01, "hold_keep_2");
    // 释放 hold，重新装载第一组
    hold = 0;
    valid_in = 1;
    pc_in = 32'h0000_1000; pc_plus4_in = 32'h0000_1004;
    rs1_data_in = 32'h1234_5678; rs2_data_in = 32'h9ABC_DEF0; imm_in = 32'hFFFF_FFFC;
    rs1_addr_in = 5'd5; rs2_addr_in = 5'd6; rd_addr_in = 5'd7;
    funct3_in = 3'b010; funct7_in = 7'b0100000; opcode_in = 7'b0110011;
    branch_in = 1; mem_read_in = 1; mem_write_in = 1; mem_to_reg_in = 1;
    alu_src_in = 1; reg_write_in = 1; jump_in = 1; jump_reg_in = 1; alu_op_in = 2'b11;
    tick;
    expect_out(1'b1, 32'h0000_1000, 32'h0000_1004, 32'h1234_5678, 32'h9ABC_DEF0,
               32'hFFFF_FFFC, 5'd5, 5'd6, 5'd7, 3'b010, 7'b0100000, 7'b0110011,
               1'b1, 1'b1, 1'b1, 1'b1, 1'b1, 1'b1, 1'b1, 1'b1, 2'b11, "load_after_hold");
    // flush=1：valid 和控制信号清 0，数据字段保持
    flush = 1;
    valid_in = 0;
    pc_in = 32'h1111_1111;
    tick;
    expect_out(1'b0, 32'h0000_1000, 32'h0000_1004, 32'h1234_5678, 32'h9ABC_DEF0,
               32'hFFFF_FFFC, 5'd5, 5'd6, 5'd7, 3'b010, 7'b0100000, 7'b0110011,
               1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 2'b00, "flush_ctrl0");
    // flush 和 hold 同时为 1：flush 优先
    hold = 1;
    tick;
    expect_out(1'b0, 32'h0000_1000, 32'h0000_1004, 32'h1234_5678, 32'h9ABC_DEF0,
               32'hFFFF_FFFC, 5'd5, 5'd6, 5'd7, 3'b010, 7'b0100000, 7'b0110011,
               1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 2'b00, "flush_beats_hold");
    // 清 flush、hold 后恢复正常装载
    flush = 0; hold = 0;
    valid_in = 1;
    pc_in = 32'h0000_0010; pc_plus4_in = 32'h0000_0014;
    rs1_data_in = 32'h0000_0001; rs2_data_in = 32'h0000_0002; imm_in = 32'h0000_0003;
    rs1_addr_in = 5'd1; rs2_addr_in = 5'd2; rd_addr_in = 5'd3;
    funct3_in = 3'b000; funct7_in = 7'b0000000; opcode_in = 7'b0010011;
    branch_in = 0; mem_read_in = 0; mem_write_in = 0; mem_to_reg_in = 0;
    alu_src_in = 1; reg_write_in = 1; jump_in = 0; jump_reg_in = 0; alu_op_in = 2'b11;
    tick;
    expect_out(1'b1, 32'h0000_0010, 32'h0000_0014, 32'h0000_0001, 32'h0000_0002,
               32'h0000_0003, 5'd1, 5'd2, 5'd3, 3'b000, 7'b0000000, 7'b0010011,
               1'b0, 1'b0, 1'b0, 1'b0, 1'b1, 1'b1, 1'b0, 1'b0, 2'b11, "load_after_flush");
    // 时钟沿之前改输入：输出不能立刻变
    pc_in = 32'hFFFF_FFFF;
    #1;
    expect_out(1'b1, 32'h0000_0010, 32'h0000_0014, 32'h0000_0001, 32'h0000_0002,
               32'h0000_0003, 5'd1, 5'd2, 5'd3, 3'b000, 7'b0000000, 7'b0010011,
               1'b0, 1'b0, 1'b0, 1'b0, 1'b1, 1'b1, 1'b0, 1'b0, 2'b11, "before_edge_hold");
    // 异步复位：不用等时钟沿
    rst = 0;
    #1;
    expect_out(1'b0, 32'h0000_0000, 32'h0000_0000, 32'h0000_0000, 32'h0000_0000,
               32'h0000_0000, 5'd0, 5'd0, 5'd0, 3'b000, 7'b0000000, 7'b0000000,
               1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 2'b00, "async_reset2");

    if (errors == 0)
        $display("ALL TESTS PASSED");
    else
        $display("%0d TEST(S) FAILED", errors);

    $finish;
end

endmodule