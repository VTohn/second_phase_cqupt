module register (
    input             clk,
    input             rst,
    input             reg_write,
    input      [4:0]  rs1_addr,
    input      [4:0]  rs2_addr,
    input      [4:0]  rd_addr,
    input      [31:0] rd_data,
    output     [31:0] rs1_data,
    output     [31:0] rs2_data
);

    reg [31:0] reg_file [0:31];
    integer i;
    assign rs1_data = (rs1_addr == 5'd0) ? 32'd0 : reg_file[rs1_addr];//zhe两行x0为0，其他寄存器为reg_file的值
    assign rs2_data = (rs2_addr == 5'd0) ? 32'd0 : reg_file[rs2_addr];
    always @(posedge clk or negedge rst) begin
        if (!rst) begin
            for (i = 0; i < 32; i = i + 1)
                reg_file[i] <= 32'd0;
        end else if (reg_write && rd_addr != 5'd0) begin
            reg_file[rd_addr] <= rd_data;
        end
    end

endmodule