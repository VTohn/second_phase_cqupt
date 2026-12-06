`include "./defines.vh"

module mem_inst (
    input  my_package::dualwords addr,
    output my_package::dualwords inst
);

    my_package::dualwords mem[256];

    localparam string MEM_FILE = "./Mem.mem";

    initial $readmemh(MEM_FILE, mem);

    always_comb inst = mem[addr[9:2]];

endmodule
