module instr_memory (input [31:0] addr, output reg [31:0] instr);
    reg [31:0] memory [0:255]; //定义了256个32位的寄存器
    initial begin
        $readmemh("instr_mem.txt",memory)//将指令存储器初始化为instr_mem.txt文件中的内容
    end
    assign instr = memory[addr[31:2]]; //根据地址输出指令
endmodule]