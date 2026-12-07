`timescale 1ns / 1ps
import my_package::*;

module testbench;
    logic [31:0] a, b;
    wire [31:0] result;



    alu dut (
        .aluop_I    (4'b0011),
        .sign_flag_I(1'b0),
        .cpm_flag_I (1'b0),
        .alurs_imm_I(1'b0),
        .rs1_I      (a),
        .rs2_I      (b),
        .imm_I      (32'd0),
        .alu_O      (result),
        .alu_sig_t_O()
    );

    initial begin
        a = 32'd7;
        b = 32'd5;
        #10;
        $display("%0d + %0d = %0d", a, b, result);
        $finish;
    end
endmodule
