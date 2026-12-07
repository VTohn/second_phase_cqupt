`timescale 1ns / 1ps
`define TRUE 1'b1
`define FALSE 1'b0

module align_checker (
    input my_package::dualwords rs,
    output my_package::signal unaligned
);
    always_comb begin
        if (rs[1:0] == 2'b00) begin
            unaligned = `FALSE;
        end else begin
            unaligned = `TRUE;
        end
    end
endmodule
