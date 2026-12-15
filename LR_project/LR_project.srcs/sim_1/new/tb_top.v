`timescale 1ns / 1ps

module tb_top();
    reg clk;
    reg rst_n;

    wire [31:0] pc_out;
    wire [31:0] wb_data_out;

    riscv_top u_top(.clk(clk), 
                    .rst_n(rst_n),
                    .pc_out(pc_out), 
                    .wb_data_out(wb_data_out)
                    );

    // 10ns 时钟周期
    initial begin               //initial只执行1次
        clk = 0;
        forever #5 clk = ~clk;   //每5ns翻转一次，所以T=10ns
    end

    initial begin
        rst_n = 0;
        #20 rst_n = 1;
        #600;                 // 再跑600ns，停止；留出足够周期跑完测试程序
        
        if (u_top.u_regfile.rf[3]  !== 32'd8)
            $display("FAIL x3=%h exp 8", u_top.u_regfile.rf[3]);
        if (u_top.u_regfile.rf[9]  !== 32'd0)
            $display("FAIL x9=%h exp 0 (should be skipped)", u_top.u_regfile.rf[9]);
        if (u_top.u_regfile.rf[11] !== 32'd42)
            $display("FAIL x11=%h exp 42", u_top.u_regfile.rf[11]);
        if (u_top.u_dmem.mem[0]    !== 32'd8)
            $display("FAIL mem[0]=%h exp 8", u_top.u_dmem.mem[0]);

        $display(">>> DONE");
        $finish;
    end
endmodule
