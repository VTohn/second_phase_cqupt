`timescale 1ns / 1ps
import my_package::*;
`include "/data/program/second_phase_cqupt/ysqy_project/ysqy_project.srcs/sources_1/new/defines.vh"

module mem_data_tb ();
    dualwords   addr_i      [32];
    dualwords   wdata       [32];
    signal      mem_read_i;
    signal      mem_write_i;
    signal      sl_done;
    mem_lenth   mem_lenth_i;
    signal      load_signed;
    logic       clk;
    logic       rst;
    dualwords   data_o;
    signal      stall_o;
    data_trap_t traps_o;

    integer     i;

    assign sl_done = 1;

    mem_data #(
        .DEPTH(32)
    ) u_mem_data (
        .addr_i     (addr_i[i]),
        .wdata      (wdata[i]),
        .mem_read_i (mem_read_i),
        .mem_write_i(mem_write_i),
        .sl_done    (sl_done),
        .mem_lenth_i(mem_lenth_i),
        .load_signed(load_signed),
        .clk        (clk),
        .rst        (rst),
        .data_o     (data_o),
        .stall_o    (stall_o),
        .traps_o    (traps_o)
    );

    initial begin
        i = 0;
        #10;
        clk = 0;
        for (i = 1; i <= 100; i++) begin
            if (i == 1) rst = 1;
            rst = 0;
            clk = ~clk;
            #5;
        end
    end

    initial begin
        #10;
        for (integer j = 1; j <= 100; j++) begin
            //mem_read_i  = 1;
            mem_write_i = 0;
            #10;
            mem_write_i = 0;
            //mem_read_i  = 0;
            #30;
            //mem_read_i  = 0;
            mem_write_i = 1;
            #10;
            mem_write_i = 0;
            //mem_read_i  = 0;
            #20;
        end
    end

    initial begin
        while (1) begin
            mem_lenth_i = `LS_BYTE;
            #10;
            mem_lenth_i = `LS_WORD;
            #10;
            mem_lenth_i = `LS_DUALWORDS;
            #10;
        end
    end

    initial begin
        #10;
        load_signed = 1;
        while (1) begin
            load_signed = ~load_signed;
            #15;
        end
    end

    initial begin
        #2000;
        $display("%p", u_mem_data.mem);
        $finish;
    end
    initial begin
        #10;
        addr_i[0]  = 32'd0;
        addr_i[1]  = 32'd32;
        addr_i[2]  = 32'd64;
        addr_i[3]  = 32'd96;
        addr_i[4]  = 32'd128;
        addr_i[5]  = 32'd160;
        addr_i[6]  = 32'd192;
        addr_i[7]  = 32'd224;
        addr_i[8]  = 32'd256;
        addr_i[9]  = 32'd288;
        addr_i[10] = 32'd320;
        addr_i[11] = 32'd352;
        addr_i[12] = 32'd384;
        addr_i[13] = 32'd32;
        addr_i[14] = 32'd64;
        addr_i[15] = 32'd96;
        addr_i[16] = 32'd128;
        addr_i[17] = 32'd160;
        addr_i[18] = 32'd192;
        addr_i[19] = 32'd224;
        addr_i[20] = 32'd256;
        addr_i[21] = 32'd288;
        addr_i[22] = 32'd320;
        addr_i[23] = 32'd352;
        addr_i[24] = 32'd384;
        wdata[1]   = 32'd1804289383;
        wdata[2]   = 32'd846930886;
        wdata[3]   = 32'd1681692777;
        wdata[4]   = 32'd1714636915;
        wdata[5]   = 32'd1957747793;
        wdata[6]   = 32'd424238335;
        wdata[7]   = 32'd719885386;
        wdata[8]   = 32'd1649760492;
        wdata[9]   = 32'd596516649;
        wdata[10]  = 32'd1189641421;
        wdata[11]  = 32'd1025202362;
        wdata[12]  = 32'd1350490027;
        wdata[13]  = 32'd783368690;
        wdata[14]  = 32'd1102520059;
        wdata[15]  = 32'd2044897763;
        wdata[16]  = 32'd1967513926;
        wdata[17]  = 32'd1365180540;
        wdata[18]  = 32'd1540383426;
        wdata[19]  = 32'd304089172;
        wdata[20]  = 32'd1303455736;
        wdata[21]  = 32'd35005211;
        wdata[22]  = 32'd521595368;
        wdata[23]  = 32'd294702567;
        wdata[24]  = 32'd1726956429;
    end
endmodule
