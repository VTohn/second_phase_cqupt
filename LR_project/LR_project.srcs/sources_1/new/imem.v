`timescale 1ns / 1ps

// ------------------ IF（取指）------------------
// 模块    : imem（Instruction Memory，指令存储器）
// 功能    : 按 PC 给出的字节地址addr，从 rom 中取出 32 位指令，送往 ID 译码
// 寻址方式: 按字寻址，砍掉地址低 2 位（恒为 0），把字节地址换算成指令编号

module imem(
        input  [9:0] addr,    //来自pc
        output [31:0] instr   //送往decoder
        );

    reg [31:0] rom [255:0];

    localparam MEM_FILE = "D:\mzk\second_phase_cqupt\LR_project\inst.mem";
// localparam定义不可在运行时修改的常量值

    initial begin
        $readmemh(MEM_FILE, rom);//从文件按十六进制载入
    end

    assign instr = rom[addr[9:2]];   
    // 按字寻址，忽略低 2 位（恒为0）
    //因为每次 +4（0100），低 2 位永远加不上去，只能是 0

endmodule

//指令 ROM，从 inst.mem 读机器码
