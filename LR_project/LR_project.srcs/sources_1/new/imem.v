`timescale 1ns / 1ps

module imem(
        input [9:0] addr,
        output [31:0] instr
        );

    reg [31:0] rom [255:0];

    localparam MEM_FILE = "D:\mzk\second_phase_cqupt\LR_project\inst.mem";
// localparam定义不可在运行时修改的常量值

    initial begin
        $readmemh(MEM_FILE, rom);//从文件按十六进制载入
    end

    assign instr = rom[addr[9:2]];   // 按字寻址，忽略低 2 位（恒为0）
                                     //组合逻辑：地址一变，指令立即输出

endmodule

//指令 ROM，从 inst.mem 读机器码
