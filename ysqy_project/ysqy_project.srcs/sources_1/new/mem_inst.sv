`include "./defines.vh"
//===================================================================
//
// 模块说明
// mem[i] 中的 i 是以32bit 进行编码的。也就是说，i++ 意味着addr+4。
// 所有的addr指令都是以 1byte ，也就是 8bits 进行编码的。
//
//====================================================================
module mem_inst (
    input  my_package::dualwords addr,
    output my_package::dualwords inst
);

    my_package::dualwords mem[256];

    localparam string MEM_FILE = "./Mem.mem";

    initial $readmemh(MEM_FILE, mem);

    always_comb
        inst = mem[addr[9:2]];  //这里取对齐后的指令，不需要像mem_data一样使用掩码来读取。

endmodule
