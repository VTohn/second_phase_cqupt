`timescale 1ns/1ps
module tb_decoder;
reg [31:0] instr;
wire [6:0] opcode;
wire [4:0] rs1;
wire [4:0] rs2;
wire [4:0] rd;
wire [31:0] imm;

decoder decoder_inst(
    .instr(instr),
    .opcode(opcode),
    .rs1(rs1),
    .rs2(rs2),
    .rd(rd),
    .imm(imm)
);

integer errors = 0;

task check;
    input [31:0] t_instr;
    input [6:0] t_opcode;
    input [4:0] t_rs1;
    input [4:0] t_rs2;
    input [4:0] t_rd;
    input [31:0] t_imm;
    input [127:0] name;

    begin
        instr = t_instr;
        #1;
        if(opcode !== t_opcode || rs1 !== t_rs1 || rs2 !== t_rs2 || rd !== t_rd || imm !== t_imm)begin
            $display("Fail[%0s]  instr = %h  got op = %b  rs1 = %0d  rs2 = %0d  rd = %0d  imm = %h",name,instr,opcode,rs1,rs2,rd,imm);
            $display("expect op = %b  t_rs1 = %0d  t_rs2 = %0d  t_rd = %0d  t_imm = %h",t_opcode,t_rs1,t_rs2,t_rd,t_imm);
            errors = errors + 1;
        end else begin
            $display("Pass[%0s]",name);
        end
    end
endtask


initial begin
    errors = 0;
    instr = 32'h0;

    $display("========================= decoder tesst =======================");
// ---------------- I-type ----------------
    check(32'h0050_0093, 7'b001_0011, 5'd0, 5'd0, 5'd1, 32'd5,"addi_pos");//加正数
    check(32'hFFF0_8113, 7'b001_0011, 5'd1, 5'd0, 5'd2, 32'hFFFF_FFFF,"addi_neg");//加负数
    check(32'h0103_2283, 7'b000_0011, 5'd6, 5'd0, 5'd5, 32'd16,"lw");
    check(32'h0000_8067, 7'b110_0111, 5'd1, 5'd0, 5'd0, 32'd0,"jalr");
// ---------------- S-type ---------------
    check(32'h0053_2823, 7'b010_0011, 5'd6, 5'd5, 5'd0, 32'd16,"sw_pos");
    check(32'hFE53_0FA3, 7'b010_0011, 5'd6, 5'd5, 5'd0, 32'hFFFF_FFFF,"sb_neg");
// ---------------- B-type ----------------
    check(32'h0020_8463, 7'b110_0011, 5'd1, 5'd2, 5'd0, 32'd8,"beq_pos");
    check(32'hFE20_9EE3, 7'b110_0011, 5'd1, 5'd2, 5'd0, 32'hFFFF_FFFC,"bne_neg");
// ---------------- U-type ----------------
    check(32'h1234_52B7, 7'b011_0111, 5'd0, 5'd0, 5'd5, 32'h1234_5000,"lui");
    check(32'hFFFF_F317, 7'b001_0111, 5'd0, 5'd0, 5'd6, 32'hFFFF_F000,"auipc");
// ---------------- J-type ---------------
    check(32'h1000_00EF, 7'b110_1111, 5'd0, 5'd0, 5'd1, 32'h0000_0100,"jal_pos");
    check(32'hFFDF_F06F, 7'b110_1111, 5'd0, 5'd0, 5'd0, 32'hFFFF_FFFC,"jal_neg");
// ---------------- R-type ----------------
    check(32'h0020_81B3, 7'b011_0011, 5'd1, 5'd2, 5'd3, 32'd0,"add_r");
// ---------------- fallback (unknown opcode) ----------------
    check(32'h0020_81FF, 7'b111_1111, 5'd1, 5'd2, 5'd3, 32'd0,"unknown_opcode");//te殊情况

$display("============================================");
    if (errors == 0)
        $display("ALL TESTS PASSED");
    else
        $display("%0d TEST(S) FAILED", errors);
    $fflush();
    $finish;
end
endmodule