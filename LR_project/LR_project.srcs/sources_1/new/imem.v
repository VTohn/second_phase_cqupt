`timescale 1ns / 1ps

// ============================================================
// 指令存储器 imem（IF 取指级）：从 inst.mem 读入指令到 ROM。
// 读表前先把 ROM 全填 NOP。
// ============================================================

module imem(
    input  [9:0]  addr,    // 来自 PC 的地址（只用低 10 位）
    output [31:0] instr    // 取出的 32 位指令，送给 ID 段
);

    reg [31:0] rom [255:0];    // 256 条指令，每条 32 位
    integer i;                 // for 循环用的计数器

    initial begin
        for (i = 0; i < 256; i = i + 1)
            rom[i] = 32'h00000013;    //nop
            //imm=0   rs1=0  f3=0  rd=0  opcode=0010011

        // 再把 inst.mem 里的真实程序覆盖到前面若干条
        $readmemh("inst.mem", rom);   // 只写文件名，不写盘符路径
    end

    // PC 每条指令 +4，最低 2 位永远是 0，所以把地址除以 4 再查表
    assign instr = rom[addr[9:2]];

endmodule
