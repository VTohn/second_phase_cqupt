module register (input clk, rst, reg_write, 
                input [4:0] rs1_addr , rs2_addr, rd_addr, 
                output reg [31:0] rs1_data, rs2_data,)

    reg [31:0] reg_file [0:31]; //定义32个32位的寄存器
    
    always @(posedge clk or negedge rst) begin
        if (!rst) begin//复位信号为0时，全部置为0
            rs1_data <= 32'b0;
            rs2_data <= 32'b0;
        end else if (reg_write) begin
            rs1_data <= reg_file[rs1_addr];
            rs2_data <= reg_file[rs2_addr];
            reg_file[rd_addr] <= rd_data;
        end
    end
endmodule