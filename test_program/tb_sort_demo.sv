`timescale 1ns/1ps

module tb_sort_demo;
    logic clk = 0;
    logic rst = 1;
    logic [31:0] pc, inst;
    int unsigned expected[16] = '{3, 4, 39, 40, 41, 76, 77, 112,
                                  113, 114, 149, 150, 186, 187, 222, 223};

    riscv_top uut (
        .clk(clk), .rst(rst),
        .pc_output_v(pc), .inst_data_if_v(inst)
    );

    always #5 clk = ~clk;

    initial begin
        repeat (2) @(posedge clk);
        @(negedge clk);
        rst = 0;

        for (int cycle = 1; cycle <= 10000; cycle++) begin
            @(negedge clk);
            if (uut.u_mem_data.mem[96] === 32'hbad0bad0)
                $fatal(1, "FAIL: cycle=%0d pc=%h sum=%h hash=%h", cycle, pc,
                       uut.u_mem_data.mem[97], uut.u_mem_data.mem[98]);

            if (uut.u_mem_data.mem[96] === 32'h600d600d) begin
                if (uut.u_mem_data.mem[97] !== 32'h000006c8 ||
                    uut.u_mem_data.mem[98] !== 32'hb2908588)
                    $fatal(1, "FAIL: incorrect signature");
                for (int i = 0; i < 16; i++) begin
                    if (uut.u_mem_data.mem[64+i] !== expected[i])
                        $fatal(1, "FAIL: a[%0d]=%h expected=%h", i,
                               uut.u_mem_data.mem[64+i], expected[i]);
                end
                $display("PASS! cycle=%0d", cycle);
                $display("sum  = %h", uut.u_mem_data.mem[97]);
                $display("hash = %h", uut.u_mem_data.mem[98]);
                $finish;
            end
        end
        $fatal(1, "TIMEOUT: pc=%h inst=%h flag=%h sum=%h hash=%h", pc, inst,
               uut.u_mem_data.mem[96], uut.u_mem_data.mem[97], uut.u_mem_data.mem[98]);
    end
endmodule
