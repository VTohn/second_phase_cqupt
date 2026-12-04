`timescale 1ns / 1ps

module imem(
        input [31:0] addr,
        output [31:0] instr
        );

    reg [31:0] mem [0:255];

    localparam MEM_FILE = "D:\mzk\second_phase_cqupt\LR_project\inst.mem";

    initial $readmemh(MEM_FILE, mem);

    assign instr = mem[addr[9:2]];   // 按字寻址，忽略低 2 位

endmodule

//指令 ROM，从 inst.mem 读机器码
