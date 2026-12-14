`timescale 1ns / 1ps
`include "./defines.vh"

module align_checker (
    input logic [1:0] addr_low_i,
    input my_package::mem_lenth mem_lenth_i,
    output my_package::signal unaligned_o
);
    always_comb begin
        case (mem_lenth_i)
            `LS_BYTE:      unaligned_o = 1'b0;
            `LS_WORD:      unaligned_o = addr_low_i[0];
            `LS_DUALWORDS: unaligned_o = |addr_low_i;
            default:       unaligned_o = 1'b1;
        endcase
    end
endmodule
