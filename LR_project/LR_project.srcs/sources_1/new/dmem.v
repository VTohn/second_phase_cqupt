`timescale 1ns / 1ps

module dmem(                
        input clk, we,           
        input [31:0] addr,         
        input [31:0] wd,           //要写入的数据（write data）
        output [31:0] rd_data);    //读出的数据

    reg [31:0] mem [0:255];
    integer i;

  
    initial begin
        for (i = 0; i < 256; i = i + 1)
            mem[i] = 32'b0;
    end
        //256 个 32 位存储单元(数组）

    assign rd_data = mem[addr[9:2]];          // 按字读
                                   //组合读 ：给地址马上出数据，不需要时钟
    always @(posedge clk) begin    //时序写 ：时钟上升沿、we=1 时才写入
        if (we) mem[addr[9:2]] <= wd;         // 按字写
    end

endmodule

//MEM（访存）阶段 用来存取数据:lw,sw