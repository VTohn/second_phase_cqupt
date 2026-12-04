`timescale 1ns / 1ps

module tb_top();
    reg clk;
    reg rst_n;

    riscv_top u_top(.clk(clk), .rst_n(rst_n));

    // 10ns 时钟周期
    initial begin               //initial只执行1次
        clk = 0;
        forever #5 clk = ~clk;   //每5ns翻转一次，所以T=10ns
    end

    initial begin
        rst_n = 0;
        #20 rst_n = 1;
        #400;                 // 再跑400ns，停止；留出足够周期跑完测试程序
        $stop;
    end
endmodule
