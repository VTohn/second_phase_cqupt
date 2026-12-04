module data_memory(input clk , input [31:0] addr , input [31:0] data_in , input MemRead , input MemWrite , output reg [31:0] data_out);

    reg [31:0] memory [0:1023]; //定义一个32位宽，1024深度的内存
    always @(posedge clk) begin
        if (MemWrite == 1'b1) begin
            memory[addr[11:2]] <= data_in; //写入数据到内存
        end
        if (MemRead == 1'b1) begin
            data_out <= memory[addr[11:2]]; //从内存读取数据
        end
    end
endmodule
