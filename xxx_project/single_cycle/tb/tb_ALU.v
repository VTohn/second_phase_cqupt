`timescale 1ns/1ps
module tb_ALU;
reg [5:0] alu_ctrl;
reg [31:0] rs1_data;
reg [31:0] alu_input;
wire [31:0] alu_output;
wire zero;

alu alu_inst(
    .alu_ctrl(alu_ctrl),
    .rs1_data(rs1_data),
    .alu_input(alu_input),
    .alu_output(alu_output),
    .zero(zero)
);

integer errors;

task check;
    input [5:0] t_alu_ctrl;
    input [31:0] t_rs1_data;
    input [31:0] t_alu_input;
    input [31:0] t_alu_output;
    input [127:0] name;
    

    begin
        alu_ctrl  = t_alu_ctrl;
        rs1_data  = t_rs1_data;
        alu_input = t_alu_input;
    #1;
        if(alu_output !== t_alu_output || zero !== (t_alu_output == 32'd0))begin
            $display("Fail[%0s]  got:  alu_ctrl = %h  rs1_data = %h  alu_input = %h",name,alu_ctrl,rs1_data,alu_input);
            $display("expect: alu_ctrl = %h  rs1_data = %h  alu_input = %h",t_alu_ctrl,t_rs1_data,t_alu_input);
            errors = errors +1;
        end else begin
            $display("Pass[%0s]",name);
        end
    end
    endtask


    initial begin
        $display("====================================== ALU test =================================");

        errors = 0;
        //ADD
        check(6'b000000, 32'd1,          32'd1,          32'd2,          "add_pos");
        check(6'b000000, 32'hFFFF_FFFF,  32'd1,          32'd0,          "add_wrap_zero");
        //SUB
        check(6'b000001, 32'd5,          32'd5,          32'd0,          "sub_zero");
        check(6'b000001, 32'd0,          32'd1,          32'hFFFF_FFFF,  "sub_neg");
        //SLL
        check(6'b000010, 32'd1,          32'd2,          32'd4,          "sll_basic");
        check(6'b000010, 32'd1,          32'd32,         32'd1,          "sll_shamt_mask"); // 只取低5位
        check(6'b000010, 32'd1,          32'd31,         32'h8000_0000,  "sll_top");
        //SLT（有符号
        check(6'b000011, 32'hFFFF_FFFF,  32'd1,          32'd1,          "slt_neg_true");
        check(6'b000011, 32'd1,          32'hFFFF_FFFF,  32'd0,          "slt_neg_false");
        check(6'b000011, 32'd5,          32'd5,          32'd0,          "slt_eq");
        //SLTU（无符号
        check(6'b000100, 32'd1,          32'hFFFF_FFFF,  32'd1,          "sltu_true");
        check(6'b000100, 32'hFFFF_FFFF,  32'd1,          32'd0,          "sltu_false");
        //XOR
        check(6'b000101, 32'hAAAA_5555,  32'hFFFF_FFFF,  32'h5555_AAAA,  "xor_basic");
        //SRL（逻辑右移，高位补0
        check(6'b000110, 32'h8000_0000,  32'd4,          32'h0800_0000,  "srl_basic");
        //SRA（算术右移，高位补符号位
        check(6'b000111, 32'h8000_0000,  32'd4,          32'hF800_0000,  "sra_neg");
        check(6'b000111, 32'h7FFF_FFFF,  32'd4,          32'h07FF_FFFF,  "sra_pos");
        //OR / AND
        check(6'b001000, 32'h0F0F_0F0F,  32'hF0F0_F0F0,  32'hFFFF_FFFF,  "or_basic");
        check(6'b001001, 32'h0F0F_0F0F,  32'h00FF_00FF,  32'h000F_000F,  "and_basic");
        //非法 alu_ctrl -> 0，且 zero=1
        check(6'b111111, 32'd123,        32'd456,        32'd0,          "default_zero");

        
     $display("========================================================================");
        if (errors == 0)
            $display("ALL 19 TESTS PASSED");
        else
            $display("%0d TEST(S) FAILED", errors);
        $finish;
    end

endmodule