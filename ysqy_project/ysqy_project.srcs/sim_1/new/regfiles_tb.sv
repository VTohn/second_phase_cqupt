import my_package::*;
`timescale 1ns / 1ps

module regfiles_tb;

    logic     [4:0] addr1_i;
    logic     [4:0] addr2_i;
    dualwords       write_data_i;
    logic     [4:0] write_addr_i;
    signal          reg_write;
    signal          rs1rs_pc;
    signal          rs1_zero;
    dualwords       pc_data_i;
    signal          rst;
    signal          clk;
    dualwords       rs1_o;
    dualwords       rs2_o;


    regfiles u_regfiles (
        .addr1_i     (addr1_i),
        .addr2_i     (addr2_i),
        .write_data_i(write_data_i),
        .write_addr_i(write_addr_i),
        .reg_write   (reg_write),
        .rs1rs_pc    (rs1rs_pc),
        .rs1_zero    (rs1_zero),
        .pc_data_i   (pc_data_i),
        .rst         (rst),
        .clk         (clk),
        .rs1_o       (rs1_o),
        .rs2_o       (rs2_o)
    );

    /*initial begin
        integer i;
        clk = 0;
        rst = 0;
        #10;
        rst = 1;
        clk = 1;
        #5;
        rst = 0;
        regfiles_tb.u_regfiles.registers[1] = 5;
        regfiles_tb.u_regfiles.registers[2] = 10;
        for (i = 10; i > 0; i--) begin
            clk = ~clk;
            #5;
        end
        $finish();
    end*/


    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    initial begin
        rst          = 1'b1;
        addr1_i      = '0;
        addr2_i      = '0;
        write_data_i = '0;
        write_addr_i = '0;
        reg_write    = 1'b0;
        rs1rs_pc     = 1'b0;
        rs1_zero     = 1'b0;
        pc_data_i    = '0;

        repeat (2) @(posedge clk);
        @(negedge clk);
        rst = 1'b0;

        // 在时钟下降沿（非跳变沿）通过层次路径预置寄存器值，减少竞争
        u_regfiles.registers[1] = 32'd5;
        u_regfiles.registers[2] = 32'd10;

        @(negedge clk);
        addr1_i = 5'd1;
        addr2_i = 5'd2;

        repeat (4) @(posedge clk);
        $display("rs1_o = %0d, rs2_o = %0d", rs1_o, rs2_o);
        $finish;
    end
endmodule
