`timescale 1ns / 1ps

module tb_top;
    logic clk;
    logic rst;

    wire [31:0] inst_addr_o;
    wire [31:0] inst_data_o;
    wire [31:0] write_back_o;

    top_module uut (
        .clk(clk),
        .rst(rst),
        .inst_addr_o(inst_addr_o),
        .inst_data_o(inst_data_o),
        .write_back_o(write_back_o)
        // 其他输出端口不连接也可以；不要试图在这里接 decode_signal_o 这个结构体
    );

    initial begin
        clk = 0;
        forever #10 clk = ~clk;
    end

    always @(negedge clk) begin
        $display("pc:%08h，inst:%08h，regfine:%p", inst_addr_o, inst_data_o,
                 uut.u_regfiles.registers);
    end


    initial begin
        rst = 1;
        repeat (2) @(posedge clk);
        @(negedge clk);
        rst = 0;
        #2000;
        $finish;
    end
endmodule
